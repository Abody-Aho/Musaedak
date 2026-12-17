import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/helper_repo.dart';
import '../repositories/order_repo.dart';

/// تقييم العميل للطلب المكتمل (1-5 نجوم) — يدخل في خوارزمية الترتيب.
class RateCompletedOrder {
  const RateCompletedOrder({
    required this._orderRepo,
    required this._helperRepo,
  });

  final OrderRepository _orderRepo;
  final HelperRepository _helperRepo;

  Future<ServiceOrder> call({
    required String orderId,
    required int stars,
    String? review,
  }) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    if (order.status != OrderStatus.completed) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'يمكن التقييم بعد إتمام الطلب فقط',
      );
    }
    if (order.customerRating != null) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'تم تقييم هذا الطلب مسبقاً',
      );
    }
    if (stars < 1 || stars > 5) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'التقييم يجب أن يكون من 1 إلى 5',
      );
    }
    await _helperRepo.addRating(order.helperId, stars);
    return _orderRepo.updateOrder(
      order.copyWith(customerRating: stars, customerReview: review?.trim()),
    );
  }
}

/// تقييم المساعد للعميل (التقييم المتبادل 1-5 نجوم بعد إتمام الطلب).
class RateCustomerByHelper {
  const RateCustomerByHelper(this._orderRepo);

  final OrderRepository _orderRepo;

  Future<ServiceOrder> call({
    required String orderId,
    required String helperId,
    required int stars,
    String? review,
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
    if (order.status != OrderStatus.completed) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'يمكن تقييم العميل بعد إتمام الطلب فقط',
      );
    }
    if (order.helperRatingForCustomer != null) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'تم تقييم العميل مسبقاً لهذا الطلب',
      );
    }
    if (stars < 1 || stars > 5) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'التقييم يجب أن يكون من 1 إلى 5',
      );
    }
    return _orderRepo.updateOrder(
      order.copyWith(
        helperRatingForCustomer: stars,
        helperReviewForCustomer: review?.trim(),
      ),
    );
  }
}
