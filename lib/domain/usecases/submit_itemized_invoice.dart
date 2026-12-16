import '../../core/constants/app_constants.dart';
import '../../core/utils/clock.dart';
import '../entities/execution_invoice.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';

/// المرحلة الثانية: إرسال فاتورة التنفيذ المفصّلة.
///
/// - أجرة اليد (إجبارية > 0) خاضعة لعمولة 10%
///   (2% صندوق طوارئ + 8% صافي: 65% جيب / 35% AlphaOne).
/// - قطع الغيار معفاة تماماً (0%).
class SubmitItemizedInvoice {
  SubmitItemizedInvoice({
    required this._orderRepo,
    this._clock = systemClock,
  });

  final OrderRepository _orderRepo;
  final Clock _clock;

  /// حساب العمولة على أجرة اليد فقط (متاح للواجهة للمعاينة الحية قبل الإرسال).
  static CommissionBreakdown previewCommission(int laborAmount) =>
      CommissionBreakdown.calculate(
        laborAmount: laborAmount,
        commissionRate: AppConstants.platformCommissionRate,
        emergencyFundRate: AppConstants.emergencyFundRate,
        jaibShareOfNet: AppConstants.jaibCommissionShare,
      );

  Future<ServiceOrder> call({
    required String orderId,
    required String helperId,
    required String laborDescription,
    required int laborAmount,
    required List<SparePartItem> spareParts,
    String? notes,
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
    if (order.status != OrderStatus.arrived) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'يجب تأكيد الوصول (Arrival OTP) قبل إرسال الفاتورة',
      );
    }

    if (laborDescription.trim().isEmpty) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidInvoice,
        'يرجى كتابة وصف أعمال المصنعية',
      );
    }
    if (laborAmount <= 0) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidInvoice,
        'أجرة اليد (المصنعية) إجبارية ويجب أن تكون أكبر من صفر',
      );
    }
    for (final part in spareParts) {
      if (part.name.trim().isEmpty || part.unitPrice <= 0 || part.quantity <= 0) {
        throw const MusaedakException(
          MusaedakErrorCode.invalidInvoice,
          'كل قطعة غيار يجب أن تحتوي على اسم وسعر وكمية صحيحة',
        );
      }
    }

    final invoice = ExecutionInvoice(
      id: _orderRepo.nextReferenceId('INV'),
      orderId: order.id,
      laborDescription: laborDescription.trim(),
      laborAmount: laborAmount,
      spareParts: List.unmodifiable(spareParts),
      commission: previewCommission(laborAmount),
      createdAt: _clock(),
      notes: notes?.trim().isEmpty ?? true ? null : notes!.trim(),
    );

    return _orderRepo.updateOrder(
      order.copyWith(
        status: OrderStatus.invoiceSubmitted,
        invoice: invoice,
        clearRejectionReason: true,
      ),
    );
  }
}
