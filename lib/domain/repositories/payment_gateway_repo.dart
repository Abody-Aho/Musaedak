import '../entities/execution_invoice.dart';
import '../entities/wallet_account.dart';

/// واجهة مجردة لبوابة الدفع والضمان.
///
/// التطبيق الحالي: `PaymentGatewayImpl` فوق `MockJaibEscrowDataSource`.
/// مستقبلاً: تطبيق بديل يتصل بـ Jaib Mini-App API دون تغيير أي use case.
abstract interface class PaymentGatewayRepository {
  /// يُطلق حدثاً عند أي تغيّر في الأرصدة (لتحديث الواجهات لحظياً).
  Stream<void> get onLedgerChanged;

  Future<WalletAccount> getCustomerWallet(String customerId);

  Future<WalletAccount> getHelperWallet(String helperId);

  Future<PlatformLedger> getPlatformLedger();

  Future<List<WalletTransaction>> getTransactions(String accountId);

  /// خصم [amount] من رصيد العميل المتاح وحجزه في الضمان باسم الطلب.
  Future<void> holdInEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required TransactionType type,
    required String description,
  });

  /// تحرير رسوم المعاينة من الضمان لمحفظة الفني (بعد Arrival OTP).
  Future<void> releaseInspectionFee({
    required String customerId,
    required String helperId,
    required String orderId,
    required int amount,
  });

  /// إعادة مبلغ محجوز في الضمان إلى رصيد العميل المتاح.
  Future<void> refundEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required String reason,
  });

  /// تسوية الفاتورة النهائية (بعد Completion OTP):
  /// صافي أجرة اليد + قطع الغيار → الفني، والعمولة → جيب / AlphaOne / صندوق الطوارئ.
  Future<void> settleInvoice({
    required String customerId,
    required String helperId,
    required String orderId,
    required ExecutionInvoice invoice,
  });

  /// المبلغ المحجوز حالياً في الضمان لطلب معيّن.
  Future<int> getEscrowForOrder(String orderId);
}
