import '../../core/utils/clock.dart';
import '../../core/utils/otp_generator.dart';
import '../entities/service_order.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';

/// فتح تذكرة ضمان صيانة مجانية خلال 7 أيام من إتمام الطلب.
///
/// ينشئ تلقائياً طلباً جديداً من نوع `warranty_visit` بقيمة `0 ريال`
/// ويُرسله مباشرة إلى لوحة العامل المعني ليظهر لديه كـ "زيارة ضمان مجانية".
class OpenWarrantyTicket {
  OpenWarrantyTicket({
    required this._orderRepo,
    OtpGenerator? otpGenerator,
    this._clock = systemClock,
  }) : _otp = otpGenerator ?? OtpGenerator();

  final OrderRepository _orderRepo;
  final OtpGenerator _otp;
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

    // إنشاء طلب زيارة ضمان مجانية (0 ريال) مباشرة في لوحة العامل المعني.
    final warrantyOrder = ServiceOrder(
      id: _orderRepo.nextReferenceId('WRV'),
      customerId: order.customerId,
      customerName: order.customerName,
      customerPhone: order.customerPhone,
      helperId: order.helperId,
      helperName: order.helperName,
      helperPhone: order.helperPhone,
      trade: order.trade,
      issueDescription: 'زيارة ضمان مجانية (طلب ${order.id}): ${description.trim()}',
      district: order.district,
      addressDetails: order.addressDetails,
      inspectionFee: 0,
      inspectionEscrowHeld: false,
      arrivalOtp: _otp.generateArrivalOtp(),
      status: OrderStatus.awaitingAcceptance,
      createdAt: now,
      acceptanceDeadline: now.add(const Duration(hours: 24)),
      orderKind: OrderKind.warrantyVisit,
      parentOrderId: order.id,
    );
    await _orderRepo.createOrder(warrantyOrder);

    return _orderRepo.updateOrder(
      order.copyWith(warrantyTickets: [...order.warrantyTickets, ticket]),
    );
  }
}
