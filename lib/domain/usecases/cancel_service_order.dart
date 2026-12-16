import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// إلغاء الطلب من العميل قبل وصول الفني (استرجاع كامل لرسوم المعاينة).
///
/// بعد إدخال Arrival OTP لا يمكن الإلغاء لأن الفني استحق رسوم المعاينة.
class CancelServiceOrder {
  const CancelServiceOrder({
    required OrderRepository orderRepo,
    required PaymentGatewayRepository paymentRepo,
  })  : _orderRepo = orderRepo,
        _paymentRepo = paymentRepo;

  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;

  Future<ServiceOrder> call(String orderId) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    if (order.status != OrderStatus.awaitingAcceptance &&
        order.status != OrderStatus.accepted) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لا يمكن الإلغاء بعد وصول المساعد وإتمام المعاينة',
      );
    }
    await _paymentRepo.refundEscrow(
      customerId: order.customerId,
      orderId: order.id,
      amount: order.inspectionFee,
      reason: 'إلغاء الطلب قبل وصول المساعد',
    );
    return _orderRepo.updateOrder(
      order.copyWith(status: OrderStatus.cancelled, inspectionEscrowHeld: false),
    );
  }
}
