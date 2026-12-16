import '../../core/utils/clock.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/helper_repo.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// قبول الفني للطلب خلال نافذة الـ 5 دقائق.
///
/// إذا انتهت المهلة: يُعلَّم الطلب "منتهي" وتُعاد رسوم المعاينة للعميل تلقائياً.
class AcceptServiceOrder {
  AcceptServiceOrder({
    required OrderRepository orderRepo,
    required HelperRepository helperRepo,
    required PaymentGatewayRepository paymentRepo,
    Clock clock = systemClock,
  })  : _orderRepo = orderRepo,
        _helperRepo = helperRepo,
        _paymentRepo = paymentRepo,
        _clock = clock;

  final OrderRepository _orderRepo;
  final HelperRepository _helperRepo;
  final PaymentGatewayRepository _paymentRepo;
  final Clock _clock;

  Future<ServiceOrder> call({
    required String orderId,
    required String helperId,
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
    if (order.status != OrderStatus.awaitingAcceptance) {
      throw MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لا يمكن قبول الطلب في حالته الحالية (${order.status.labelAr})',
      );
    }

    final now = _clock();
    if (order.isAcceptanceExpired(now)) {
      await expire(order);
      throw const MusaedakException(
        MusaedakErrorCode.acceptanceWindowExpired,
        'انتهت مهلة القبول (5 دقائق) وتمت إعادة رسوم المعاينة للعميل',
      );
    }

    await _helperRepo.recordAcceptedOrder(helperId);
    return _orderRepo.updateOrder(
      order.copyWith(status: OrderStatus.accepted, acceptedAt: now),
    );
  }

  /// إنهاء طلب تجاوز المهلة مع استرجاع الرسوم (يُستدعى أيضاً من مؤقت الواجهة).
  Future<ServiceOrder> expire(ServiceOrder order) async {
    if (order.status != OrderStatus.awaitingAcceptance) return order;
    await _paymentRepo.refundEscrow(
      customerId: order.customerId,
      orderId: order.id,
      amount: order.inspectionFee,
      reason: 'انتهاء مهلة قبول المساعد',
    );
    return _orderRepo.updateOrder(
      order.copyWith(status: OrderStatus.expired, inspectionEscrowHeld: false),
    );
  }
}
