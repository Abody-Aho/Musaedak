import 'dart:async';

import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/service_order.dart';
import '../../../domain/entities/wallet_account.dart';
import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';

/// متحكم الشاشة الرئيسية لمحفظة "جيب" الحاضنة.
///
/// يتصل مباشرة بمصدر الضمان والطلبات لتحديث الرصيد المتاح والرصيد المعلق
/// والحركات المالية لحظياً عبر `Obx`.
class WalletController extends GetxController {
  WalletController({
    required this._paymentRepo,
    required this._orderRepo,
  });

  final PaymentGatewayRepository _paymentRepo;
  final OrderRepository _orderRepo;

  final Rxn<WalletAccount> customerWallet = Rxn<WalletAccount>();
  final Rxn<PlatformLedger> platformLedger = Rxn<PlatformLedger>();
  final RxList<WalletTransaction> transactions = <WalletTransaction>[].obs;
  final RxList<ServiceOrder> customerOrders = <ServiceOrder>[].obs;

  final RxBool hideBalance = false.obs;
  final RxInt currentCardIndex = 0.obs;
  final RxInt currentNavIndex = 0.obs;
  final RxBool isRefreshing = false.obs;

  StreamSubscription<void>? _ledgerSub;
  StreamSubscription<List<ServiceOrder>>? _ordersSub;

  int get availableBalance =>
      customerWallet.value?.availableBalance ??
      AppConstants.initialCustomerBalance;

  int get escrowBalance => customerWallet.value?.escrowBalance ?? 0;

  ServiceOrder? get latestActiveOrder {
    for (final o in customerOrders) {
      if (o.status.isActive) return o;
    }
    return null;
  }

  List<ServiceOrder> get completedOrders =>
      customerOrders.where((o) => o.status == OrderStatus.completed).toList();

  @override
  void onInit() {
    super.onInit();
    refreshWallet();
    _ledgerSub = _paymentRepo.onLedgerChanged.listen((_) => refreshWallet());
    _ordersSub = _orderRepo.watchOrders().listen((orders) {
      customerOrders.assignAll(
        orders.where((o) => o.customerId == AppConstants.demoCustomerId),
      );
    });
  }

  Future<void> refreshWallet() async {
    isRefreshing.value = true;
    try {
      final wallet =
          await _paymentRepo.getCustomerWallet(AppConstants.demoCustomerId);
      final ledger = await _paymentRepo.getPlatformLedger();
      final txs =
          await _paymentRepo.getTransactions(AppConstants.demoCustomerId);
      customerWallet.value = wallet;
      platformLedger.value = ledger;
      transactions.assignAll(txs);
    } finally {
      isRefreshing.value = false;
    }
  }

  void toggleBalanceVisibility() => hideBalance.toggle();

  void setCardIndex(int index) => currentCardIndex.value = index;

  void setNavIndex(int index) => currentNavIndex.value = index;

  @override
  void onClose() {
    _ledgerSub?.cancel();
    _ordersSub?.cancel();
    super.onClose();
  }
}
