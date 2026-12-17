import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/wallet_account.dart';
import '../models/wallet_account_model.dart';

/// محاكاة حيّة لمحفظة "جيب": أرصدة العميل والفنيين، الضمان لكل طلب،
/// حسابات إيرادات جيب و AlphaOne، وصندوق الطوارئ (2%).
///
/// كل العمليات ذرّية وتتحقق من عدم وجود أرصدة سالبة؛ وتبث حدثاً عند كل تغيير.
class MockJaibEscrowDataSource {
  MockJaibEscrowDataSource({
    this.latency = const Duration(milliseconds: 350),
    this._initialCustomerBalance = AppConstants.initialCustomerBalance,
  }) {
    _seedInitialAccounts();
  }

  final int _initialCustomerBalance;

  void _seedInitialAccounts() {
    _accounts[AppConstants.demoCustomerId] = WalletAccountModel(
      id: AppConstants.demoCustomerId,
      ownerName: AppConstants.demoCustomerName,
      ownerType: WalletOwnerType.customer,
      availableBalance: _initialCustomerBalance,
      escrowBalance: 0,
    );
    _accounts[jaibAccountId] = const WalletAccountModel(
      id: jaibAccountId,
      ownerName: 'جيب',
      ownerType: WalletOwnerType.jaibPlatform,
      availableBalance: 0,
      escrowBalance: 0,
    );
    _accounts[alphaOneAccountId] = const WalletAccountModel(
      id: alphaOneAccountId,
      ownerName: 'AlphaOne',
      ownerType: WalletOwnerType.alphaOnePlatform,
      availableBalance: 0,
      escrowBalance: 0,
    );
    _accounts[emergencyFundAccountId] = const WalletAccountModel(
      id: emergencyFundAccountId,
      ownerName: 'صندوق الطوارئ وتسوية النزاعات',
      ownerType: WalletOwnerType.emergencyFund,
      availableBalance: 0,
      escrowBalance: 0,
    );
  }

  /// إعادة ضبط جميع الأرصدة والضمان والحركات لبداية عرض حي جديد.
  void reset() {
    _accounts.clear();
    _escrowByOrder.clear();
    _transactions.clear();
    _txCounter = 0;
    _seedInitialAccounts();
    _notify();
  }

  static const String jaibAccountId = 'platform:jaib';
  static const String alphaOneAccountId = 'platform:alphaone';
  static const String emergencyFundAccountId = 'platform:emergency_fund';

  static String helperAccountId(String helperId) => 'helper:$helperId';

  final Duration latency;
  final Map<String, WalletAccountModel> _accounts = {};
  final Map<String, int> _escrowByOrder = {};
  final List<WalletTransactionModel> _transactions = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _txCounter = 0;

  Stream<void> get changes => _changes.stream;

  Future<void> _simulateNetwork() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  // ───────────────────────── القراءة ─────────────────────────

  Future<WalletAccountModel> getAccount(String accountId) async {
    final account = _accounts[accountId];
    if (account == null) {
      throw StateError('Wallet account not found: $accountId');
    }
    return account;
  }

  Future<WalletAccountModel> getOrCreateHelperAccount(
    String helperId, {
    String ownerName = 'مساعد',
  }) async {
    final id = helperAccountId(helperId);
    return _accounts.putIfAbsent(
      id,
      () => WalletAccountModel(
        id: id,
        ownerName: ownerName,
        ownerType: WalletOwnerType.helper,
        availableBalance: 0,
        escrowBalance: 0,
      ),
    );
  }

  Future<int> escrowForOrder(String orderId) async =>
      _escrowByOrder[orderId] ?? 0;

  Future<int> totalEscrowHeld() async =>
      _escrowByOrder.values.fold<int>(0, (a, b) => a + b);

  Future<List<WalletTransactionModel>> transactionsFor(String accountId) async =>
      _transactions.where((t) => t.accountId == accountId).toList().reversed.toList();

  // ───────────────────────── الكتابة ─────────────────────────

  /// العميل → الضمان.
  Future<void> holdInEscrow({
    required String customerId,
    required String orderId,
    required int amount,
    required TransactionType type,
    required String description,
  }) async {
    await _simulateNetwork();
    _requirePositive(amount);
    final customer = await getAccount(customerId);
    if (customer.availableBalance < amount) {
      throw StateError('Insufficient balance');
    }
    _accounts[customerId] = customer.copyWith(
      availableBalance: customer.availableBalance - amount,
      escrowBalance: customer.escrowBalance + amount,
    );
    _escrowByOrder[orderId] = (_escrowByOrder[orderId] ?? 0) + amount;
    _record(customerId, type, -amount, description, orderId);
    _notify();
  }

  /// الضمان → محفظة الفني.
  Future<void> releaseToHelper({
    required String customerId,
    required String helperId,
    required String orderId,
    required int amount,
    required TransactionType type,
    required String description,
  }) async {
    await _simulateNetwork();
    _debitEscrow(customerId, orderId, amount);
    final helper = await getOrCreateHelperAccount(helperId);
    _accounts[helper.id] =
        helper.copyWith(availableBalance: helper.availableBalance + amount);
    _record(helper.id, type, amount, description, orderId);
    _notify();
  }

  /// الضمان → العميل (استرجاع).
  Future<void> refundToCustomer({
    required String customerId,
    required String orderId,
    required int amount,
    required String reason,
  }) async {
    await _simulateNetwork();
    _debitEscrow(customerId, orderId, amount);
    final customer = await getAccount(customerId);
    _accounts[customerId] =
        customer.copyWith(availableBalance: customer.availableBalance + amount);
    _record(customerId, TransactionType.escrowRefund, amount, reason, orderId);
    _notify();
  }

  /// تسوية ذرّية للفاتورة: الضمان → (الفني، جيب، AlphaOne، صندوق الطوارئ).
  Future<void> settle({
    required String customerId,
    required String helperId,
    required String orderId,
    required int helperNetLabor,
    required int sparePartsTotal,
    required int jaibShare,
    required int alphaOneShare,
    required int emergencyFund,
  }) async {
    await _simulateNetwork();
    final total =
        helperNetLabor + sparePartsTotal + jaibShare + alphaOneShare + emergencyFund;
    _debitEscrow(customerId, orderId, total);

    final helper = await getOrCreateHelperAccount(helperId);
    _accounts[helper.id] = helper.copyWith(
      availableBalance:
          helper.availableBalance + helperNetLabor + sparePartsTotal,
    );
    _record(helper.id, TransactionType.laborPayout, helperNetLabor,
        'صافي أجرة اليد بعد العمولة', orderId);
    if (sparePartsTotal > 0) {
      _record(helper.id, TransactionType.sparePartsPayout, sparePartsTotal,
          'قيمة قطع الغيار (معفاة من العمولة)', orderId);
    }

    _creditPlatform(jaibAccountId, TransactionType.jaibCommission, jaibShare, orderId);
    _creditPlatform(alphaOneAccountId, TransactionType.alphaOneCommission,
        alphaOneShare, orderId);
    _creditPlatform(emergencyFundAccountId,
        TransactionType.emergencyFundContribution, emergencyFund, orderId);
    _notify();
  }

  // ───────────────────────── داخلي ─────────────────────────

  void _debitEscrow(String customerId, String orderId, int amount) {
    _requirePositive(amount, allowZero: true);
    final held = _escrowByOrder[orderId] ?? 0;
    if (held < amount) {
      throw StateError('Escrow for $orderId ($held) is less than $amount');
    }
    final customer = _accounts[customerId]!;
    _accounts[customerId] =
        customer.copyWith(escrowBalance: customer.escrowBalance - amount);
    final remaining = held - amount;
    if (remaining == 0) {
      _escrowByOrder.remove(orderId);
    } else {
      _escrowByOrder[orderId] = remaining;
    }
  }

  void _creditPlatform(
    String accountId,
    TransactionType type,
    int amount,
    String orderId,
  ) {
    if (amount <= 0) return;
    final acc = _accounts[accountId]!;
    _accounts[accountId] =
        acc.copyWith(availableBalance: acc.availableBalance + amount);
    _record(accountId, type, amount, type.labelAr, orderId);
  }

  void _record(
    String accountId,
    TransactionType type,
    int amount,
    String description,
    String? orderId,
  ) {
    _transactions.add(
      WalletTransactionModel(
        id: 'TX-${++_txCounter}',
        accountId: accountId,
        type: type,
        amount: amount,
        description: description,
        createdAt: DateTime.now(),
        orderId: orderId,
      ),
    );
  }

  void _requirePositive(int amount, {bool allowZero = false}) {
    if (amount < 0 || (!allowZero && amount == 0)) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
