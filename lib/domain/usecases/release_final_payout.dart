import '../../core/constants/app_constants.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/otp_generator.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/helper_repo.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// التسليم النهائي: يُدخل الفني Completion OTP الذي يزوّده به العميل.
///
/// عند التطابق:
/// 1) يُحوَّل صافي أجرة اليد + قيمة قطع الغيار لمحفظة الفني.
/// 2) تُوزّع العمولة: جيب 65% / AlphaOne 35% من الصافي + 2% لصندوق الطوارئ.
/// 3) يُفعَّل ضمان صيانة مجاني لمدة 7 أيام.
/// 4) تُحدَّث نسبة الإغلاق داخل التطبيق للفني (ترفع ترتيبه).
class ReleaseFinalPayout {
  ReleaseFinalPayout({
    required this._orderRepo,
    required this._paymentRepo,
    required this._helperRepo,
    this._clock = systemClock,
  });

  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;
  final HelperRepository _helperRepo;
  final Clock _clock;

  Future<ServiceOrder> call({
    required String orderId,
    required String helperId,
    required String enteredOtp,
  }) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    if (order.helperId != helperId) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'هذا الطلب غير موجّه لك',
      );
    }
    final invoice = order.invoice;
    if (order.status != OrderStatus.inProgress ||
        invoice == null ||
        order.completionOtp == null) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لم يتم اعتماد وتمويل الفاتورة من العميل بعد',
      );
    }
    if (order.completionOtpAttempts >= AppConstants.maxOtpAttempts) {
      throw const MusaedakException(
        MusaedakErrorCode.otpAttemptsExceeded,
        'تم تجاوز عدد المحاولات المسموح بها. تواصل مع الدعم',
      );
    }

    final code = enteredOtp.trim();
    if (!OtpGenerator.isValidFormat(code) || code != order.completionOtp) {
      final attempts = order.completionOtpAttempts + 1;
      await _orderRepo
          .updateOrder(order.copyWith(completionOtpAttempts: attempts));
      final remaining = AppConstants.maxOtpAttempts - attempts;
      throw MusaedakException(
        remaining <= 0
            ? MusaedakErrorCode.otpAttemptsExceeded
            : MusaedakErrorCode.invalidOtp,
        remaining <= 0
            ? 'رمز التسليم غير صحيح وتم قفل المحاولات'
            : 'رمز التسليم غير صحيح. المحاولات المتبقية: $remaining',
      );
    }

    final escrow = await _paymentRepo.getEscrowForOrder(order.id);
    if (escrow < invoice.customerTotal) {
      throw const MusaedakException(
        MusaedakErrorCode.escrowMismatch,
        'المبلغ المحجوز في الضمان لا يطابق قيمة الفاتورة',
      );
    }

    await _paymentRepo.settleInvoice(
      customerId: order.customerId,
      helperId: order.helperId,
      orderId: order.id,
      invoice: invoice,
    );
    await _helperRepo.recordClosedOrder(order.helperId);

    final now = _clock();
    return _orderRepo.updateOrder(
      order.copyWith(
        status: OrderStatus.completed,
        completedAt: now,
        warrantyExpiresAt: now.add(AppConstants.warrantyDuration),
      ),
    );
  }
}
