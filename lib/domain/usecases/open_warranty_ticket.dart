import '../../core/utils/clock.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';

/// فتح تذكرة ضمان صيانة مجانية خلال 7 أيام من إتمام الطلب.
class OpenWarrantyTicket {
  OpenWarrantyTicket({
    required this._orderRepo,
    this._clock = systemClock,
  });

  final OrderRepository _orderRepo;
  final Clock _clock;

  Future<ServiceOrder> call({
    required String orderId,
    required String description,
  }) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    final now = _clock();
    if (!order.isWarrantyActive(now)) {
      throw const MusaedakException(
        MusaedakErrorCode.warrantyExpired,
        'انتهت فترة ضمان الصيانة المجانية (7 أيام)',
      );
    }
    if (order.hasOpenWarrantyTicket) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'توجد تذكرة ضمان مفتوحة لهذا الطلب بالفعل',
      );
    }
    if (description.trim().isEmpty) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'يرجى وصف المشكلة التي ظهرت بعد الإصلاح',
      );
    }

    final ticket = WarrantyTicket(
      id: _orderRepo.nextReferenceId('WRT'),
      orderId: order.id,
      description: description.trim(),
      openedAt: now,
    );
    return _orderRepo.updateOrder(
      order.copyWith(warrantyTickets: [...order.warrantyTickets, ticket]),
    );
  }
}
