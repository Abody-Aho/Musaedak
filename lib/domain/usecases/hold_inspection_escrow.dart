import '../../core/constants/app_constants.dart';
import '../../core/constants/trade_categories.dart';
import '../../core/utils/clock.dart';
import '../../core/utils/otp_generator.dart';
import '../entities/service_order.dart';
import '../entities/wallet_account.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/helper_repo.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// المرحلة الأولى: حجز رسوم المعاينة الثابتة (2,500 ريال) في الضمان.
///
/// النتيجة:
/// - خصم الرسوم من رصيد العميل المتاح ونقلها إلى الرصيد المعلّق.
/// - إنشاء الطلب بحالة "بانتظار القبول" مع مهلة 5 دقائق.
/// - توليد Arrival OTP (يظهر للعميل فقط).
/// - كشف رقم هاتف الفني للعميل (لأن الرسوم أصبحت محجوزة).
class HoldInspectionEscrow {
  HoldInspectionEscrow({
    required PaymentGatewayRepository paymentRepo,
    required OrderRepository orderRepo,
    required HelperRepository helperRepo,
    required OtpGenerator otpGenerator,
    Clock clock = systemClock,
  })  : _paymentRepo = paymentRepo,
        _orderRepo = orderRepo,
        _helperRepo = helperRepo,
        _otp = otpGenerator,
        _clock = clock;

  final PaymentGatewayRepository _paymentRepo;
  final OrderRepository _orderRepo;
  final HelperRepository _helperRepo;
  final OtpGenerator _otp;
  final Clock _clock;

  Future<ServiceOrder> call({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String helperId,
    required TradeCategory trade,
    required String issueDescription,
    required String district,
    String? addressDetails,
  }) async {
    if (issueDescription.trim().isEmpty) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'يرجى وصف العطل قبل المتابعة',
      );
    }

    final helper = await _helperRepo.getHelperById(helperId);
    if (helper == null) {
      throw const MusaedakException(
        MusaedakErrorCode.helperNotFound,
        'لم يتم العثور على المساعد المختار',
      );
    }
    if (!helper.isAvailable || helper.trade != trade) {
      throw const MusaedakException(
        MusaedakErrorCode.helperUnavailable,
        'المساعد غير متاح حالياً لهذا التخصص',
      );
    }

    const fee = AppConstants.inspectionFee;
    final wallet = await _paymentRepo.getCustomerWallet(customerId);
    if (!wallet.canAfford(fee)) {
      throw const MusaedakException(
        MusaedakErrorCode.insufficientBalance,
        'رصيدك في جيب غير كافٍ لدفع رسوم المعاينة',
      );
    }

    final now = _clock();
    final orderId = _orderRepo.nextOrderId();

    await _paymentRepo.holdInEscrow(
      customerId: customerId,
      orderId: orderId,
      amount: fee,
      type: TransactionType.inspectionEscrowHold,
      description: 'رسوم معاينة - ${trade.shortLabelAr} - ${helper.fullName}',
    );

    final order = ServiceOrder(
      id: orderId,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      helperId: helper.id,
      helperName: helper.fullName,
      helperPhone: helper.phoneNumber,
      trade: trade,
      issueDescription: issueDescription.trim(),
      district: district,
      addressDetails: addressDetails?.trim(),
      inspectionFee: fee,
      inspectionEscrowHeld: true,
      arrivalOtp: _otp.generateArrivalOtp(),
      status: OrderStatus.awaitingAcceptance,
      createdAt: now,
      acceptanceDeadline: now.add(AppConstants.helperAcceptanceWindow),
    );

    return _orderRepo.createOrder(order);
  }
}
