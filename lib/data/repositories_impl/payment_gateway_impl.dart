import '../../domain/entities/execution_invoice.dart';
import '../../domain/entities/wallet_account.dart';
import '../../domain/exceptions/musaedak_exception.dart';
import '../../domain/repositories/payment_gateway_repo.dart';
import '../datasources/mock_jaib_escrow_ds.dart';

/// تطبيق بوابة الدفع فوق محاكي "جيب".
///
/// للربط الفعلي: أنشئ `JaibApiPaymentGateway implements PaymentGatewayRepository`
/// وبدّل التسجيل في `AppDependencies` فقط.
class PaymentGatewayImpl implements PaymentGatewayRepository {
  PaymentGatewayImpl(this._ds);

  final MockJaibEscrowDataSource _ds;

  @override
  Stream<void> get onLedgerChanged => _ds.changes;

  @override
  Future<WalletAccount> getCustomerWallet(String customerId) =>
      _ds.getAccount(customerId);

  @override
  Future<WalletAccount> getHelperWallet(String helperId) =>
      _ds.getOrCreateHelperAccount(helperId);

  @override
  Future<PlatformLedger> getPlatformLedger() async {
    final jaib = await _ds.getAccount(MockJaibEscrowDataSource.jaibAccountId);
    final alpha =
        await _ds.getAccount(MockJaibEscrowDataSource.alphaOneAccountId);
    final fund =
        await _ds.getAccount(MockJaibEscrowDataSource.emergencyFundAccountId);
    return PlatformLedger(
      jaibRevenue: jaib.availableBalance,
      alphaOneRevenue: alpha.availableBalance,
      emergencyFund: fund.availableBalance,
      totalEscrowHeld: await _ds.totalEscrowHeld(),
    );
  }

  @override
  Future<List<WalletTransaction>> getTransactions(String accountId) =>
      _ds.transactionsFor(accountId);

  @override
  Future<int> getEscrowForOrder(String orderId) => _ds.escrowForOrder(orderId);

  @override
  Future<void> holdInEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required TransactionType type,
    required String description,
  }) =>
      _guard(
        () => _ds.holdInEscrow(
          customerId: customerId,
          orderId: orderId,
          amount: amount,
          type: type,
          description: description,
        ),
      );

  @override
  Future<void> releaseInspectionFee({
    required String customerId,
    required String helperId,
    required String orderId,
    required int amount,
  }) =>
      _guard(
        () => _ds.releaseToHelper(
          customerId: customerId,
          helperId: helperId,
          orderId: orderId,
          amount: amount,
          type: TransactionType.inspectionFeeRelease,
          description: 'رسوم معاينة الطلب $orderId',
        ),
      );

  @override
  Future<void> refundEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required String reason,
  }) =>
      _guard(
        () => _ds.refundToCustomer(
          customerId: customerId,
          orderId: orderId,
          amount: amount,
          reason: reason,
        ),
      );

  @override
  Future<void> settleInvoice({
    required String customerId,
    required String helperId,
    required String orderId,
    required ExecutionInvoice invoice,
  }) {
    final c = invoice.commission;
    if (!c.isBalanced) {
      throw const MusaedakException(
        MusaedakErrorCode.escrowMismatch,
        'خطأ في توازن توزيع العمولة',
      );
    }
    return _guard(
      () => _ds.settle(
        customerId: customerId,
        helperId: helperId,
        orderId: orderId,
        helperNetLabor: c.helperNetLabor,
        sparePartsTotal: invoice.sparePartsTotal,
        jaibShare: c.jaibShare,
        alphaOneShare: c.alphaOneShare,
        emergencyFund: c.emergencyFund,
      ),
    );
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on StateError catch (e) {
      final insufficient = e.message.contains('Insufficient');
      throw MusaedakException(
        insufficient
            ? MusaedakErrorCode.insufficientBalance
            : MusaedakErrorCode.escrowMismatch,
        insufficient
            ? 'الرصيد غير كافٍ لإتمام العملية'
            : 'تعذّر إتمام عملية الضمان، يرجى المحاولة مجدداً',
      );
    }
  }
}
