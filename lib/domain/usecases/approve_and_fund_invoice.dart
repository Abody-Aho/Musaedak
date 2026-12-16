import '../../core/utils/clock.dart';
import '../../core/utils/otp_generator.dart';
import '../entities/service_order.dart';
import '../entities/wallet_account.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/order_repo.dart';
import '../repositories/payment_gateway_repo.dart';

/// موافقة العميل على الفاتورة وتمويلها في الضمان.
///
/// يُحجز (أجرة اليد + قطع الغيار) في الضمان، ويُولَّد Completion OTP
/// الذي يسلّمه العميل للفني فقط عند رضاه عن العمل.
class ApproveAndFundInvoice {
  ApproveAndFundInvoice({
    required this._orderRepo,
    required this._paymentRepo,
    required OtpGenerator otpGenerator,
    this._clock = systemClock,
  }) : _otp = otpGenerator;

  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;
  final OtpGenerator _otp;
  final Clock _clock;

  Future<ServiceOrder> call(String orderId) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    final invoice = order.invoice;
    if (order.status != OrderStatus.invoiceSubmitted || invoice == null) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لا توجد فاتورة بانتظار الاعتماد',
      );
    }

    final wallet = await _paymentRepo.getCustomerWallet(order.customerId);
    if (!wallet.canAfford(invoice.customerTotal)) {
      throw const MusaedakException(
        MusaedakErrorCode.insufficientBalance,
        'رصيدك في جيب غير كافٍ لاعتماد الفاتورة',
      );
    }

    await _paymentRepo.holdInEscrow(
      customerId: order.customerId,
      orderId: order.id,
      amount: invoice.customerTotal,
      type: TransactionType.invoiceEscrowHold,
      description: 'فاتورة تنفيذ ${invoice.id} - ${order.helperName}',
    );

    return _orderRepo.updateOrder(
      order.copyWith(
        status: OrderStatus.inProgress,
        invoiceFundedAt: _clock(),
        completionOtp: _otp.generateCompletionOtp(arrivalOtp: order.arrivalOtp),
      ),
    );
  }
}

/// رفض العميل للفاتورة مع ذكر السبب — تعود للفني لتعديلها وإعادة إرسالها.
class RejectInvoice {
  const RejectInvoice(this._orderRepo);

  final OrderRepository _orderRepo;

  Future<ServiceOrder> call({
    required String orderId,
    required String reason,
  }) async {
    final order = await _orderRepo.getOrderById(orderId);
    if (order == null) {
      throw const MusaedakException(
        MusaedakErrorCode.orderNotFound,
        'الطلب غير موجود',
      );
    }
    if (order.status != OrderStatus.invoiceSubmitted) {
      throw const MusaedakException(
        MusaedakErrorCode.invalidOrderState,
        'لا توجد فاتورة بانتظار الاعتماد',
      );
    }
    if (reason.trim().isEmpty) {
      throw const MusaedakException(
        MusaedakErrorCode.validation,
        'يرجى توضيح سبب رفض الفاتورة',
      );
    }
    return _orderRepo.updateOrder(
      order.copyWith(
        status: OrderStatus.arrived,
        clearInvoice: true,
        invoiceRejectionReason: reason.trim(),
      ),
    );
  }
}
