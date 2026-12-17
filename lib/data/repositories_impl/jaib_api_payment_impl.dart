import '../../core/config/app_config.dart';
import '../../domain/entities/execution_invoice.dart';
import '../../domain/entities/wallet_account.dart';
import '../../domain/repositories/payment_gateway_repo.dart';

/// بوابة الدفع الإنتاجية للربط المستقبلي مع Jaib Mini-App API.
///
/// تُفعَّل تلقائياً من `AppDependencies` عند ضبط `AppConfig.isDemoMode = false`
/// دون أي تعديل على حالات الاستخدام أو الشاشات.
class JaibApiPaymentImpl implements PaymentGatewayRepository {
  const JaibApiPaymentImpl({this.baseUrl = AppConfig.jaibApiBaseUrl});

  final String baseUrl;

  Never _notConfigured() => throw UnimplementedError(
        'JaibApiPaymentImpl requires production Jaib Mini-App credentials ($baseUrl). '
        'Set AppConfig.isDemoMode = true for the live prototype.',
      );

  @override
  Stream<void> get onLedgerChanged => const Stream<void>.empty();

  @override
  Future<WalletAccount> getCustomerWallet(String customerId) => _notConfigured();

  @override
  Future<WalletAccount> getHelperWallet(String helperId) => _notConfigured();

  @override
  Future<PlatformLedger> getPlatformLedger() => _notConfigured();

  @override
  Future<List<WalletTransaction>> getTransactions(String accountId) =>
      _notConfigured();

  @override
  Future<int> getEscrowForOrder(String orderId) => _notConfigured();

  @override
  Future<void> holdInEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required TransactionType type,
    required String description,
  }) =>
      _notConfigured();

  @override
  Future<void> releaseInspectionFee({
    required String customerId,
    required String helperId,
    required String orderId,
    required int amount,
  }) =>
      _notConfigured();

  @override
  Future<void> refundEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required String reason,
  }) =>
      _notConfigured();

  @override
  Future<void> settleInvoice({
    required String customerId,
    required String helperId,
    required String orderId,
    required ExecutionInvoice invoice,
  }) =>
      _notConfigured();
}
