import '../../core/constants/app_constants.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/otp_generator.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// إثبات الوصول: يُدخل الفني رمز Arrival OTP الذي يملكه العميل فقط.
///
/// عند التطابق تُحرَّر رسوم المعاينة من الضمان لمحفظة الفني (استحقها بالحضور)
/// ويصبح بإمكانه إرسال فاتورة التنفيذ.
class VerifyArrivalOtp {
  VerifyArrivalOtp({
    required this._orderRepo,
    required this._paymentRepo,
    this._clock = systemClock,
  });

  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;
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
    if (order.status != OrderStatus.accepted) {
      throw MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لا يمكن تأكيد الوصول في حالة الطلب الحالية (${order.status.labelAr})',
      );
    }
    if (order.arrivalOtpAttempts >= AppConstants.maxOtpAttempts) {
      throw const MusaedakException(
        MusaedakErrorCode.otpAttemptsExceeded,
        'تم تجاوز عدد المحاولات المسموح بها. تواصل مع الدعم',
      );
    }

    final code = enteredOtp.trim();
    if (!OtpGenerator.isValidFormat(code) || code != order.arrivalOtp) {
      final attempts = order.arrivalOtpAttempts + 1;
      await _orderRepo.updateOrder(order.copyWith(arrivalOtpAttempts: attempts));
      final remaining = AppConstants.maxOtpAttempts - attempts;
      throw MusaedakException(
        remaining <= 0
            ? MusaedakErrorCode.otpAttemptsExceeded
            : MusaedakErrorCode.invalidOtp,
        remaining <= 0
            ? 'رمز الوصول غير صحيح وتم قفل المحاولات'
            : 'رمز الوصول غير صحيح. المحاولات المتبقية: $remaining',
      );
    }

    final now = _clock();

    if (order.isWarrantyVisit) {
      // زيارة الضمان المجانية (0 ريال): إثبات الوصول يُغلق الزيارة مباشرة دون فاتورة.
      return _orderRepo.updateOrder(
        order.copyWith(
          status: OrderStatus.completed,
          arrivedAt: now,
          completedAt: now,
        ),
      );
    }

    await _paymentRepo.releaseInspectionFee(
      customerId: order.customerId,
      helperId: order.helperId,
      orderId: order.id,
      amount: order.inspectionFee,
    );

    return _orderRepo.updateOrder(
      order.copyWith(status: OrderStatus.arrived, arrivedAt: now),
    );
  }
}
