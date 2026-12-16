import 'package:get/get.dart';

import '../../domain/entities/helper_profile.dart';
import '../../domain/entities/service_order.dart';
import '../../domain/repositories/helper_repo.dart';
import '../../domain/repositories/order_repo.dart';
import '../../routes/app_pages.dart';

enum AppRole {
  customer('وضع العميل'),
  helper('وضع المساعد');

  const AppRole(this.labelAr);
  final String labelAr;
}

/// متحكم عالمي دائم للتبديل الفوري بين (وضع العميل) و(وضع المساعد/الفني)
/// أثناء العرض الحي دون إعادة تشغيل التطبيق.
class AppRoleController extends GetxController {
  AppRoleController({
    required this._helperRepo,
    required this._orderRepo,
  });

  final HelperRepository _helperRepo;
  final OrderRepository _orderRepo;

  final Rx<AppRole> currentRole = AppRole.customer.obs;
  final RxString activeHelperId = 'hlp-001'.obs;
  final RxList<HelperProfile> helpers = <HelperProfile>[].obs;
  final RxList<ServiceOrder> allOrders = <ServiceOrder>[].obs;

  bool get isHelperMode => currentRole.value == AppRole.helper;
  bool get isCustomerMode => currentRole.value == AppRole.customer;

  HelperProfile? get activeHelper {
    for (final h in helpers) {
      if (h.id == activeHelperId.value) return h;
    }
    return helpers.isNotEmpty ? helpers.first : null;
  }

  /// عدد الطلبات التي تنتظر إجراءً من المساعد حالياً.
  int get pendingHelperActionsCount => allOrders
      .where(
        (o) =>
            o.status == OrderStatus.awaitingAcceptance ||
            o.status == OrderStatus.accepted ||
            o.status == OrderStatus.arrived ||
            o.status == OrderStatus.inProgress,
      )
      .length;

  @override
  void onInit() {
    super.onInit();
    refreshHelpers();
    _orderRepo.watchOrders().listen((orders) {
      allOrders.assignAll(orders);
      // إذا كان هناك طلب نشط حديث، اجعل المساعد المعيّن له هو النشط افتراضياً لتسهيل العرض الحي.
      final active = orders.where((o) => o.status.isActive).toList();
      if (active.isNotEmpty && currentRole.value == AppRole.customer) {
        activeHelperId.value = active.first.helperId;
      }
    });
  }

  Future<void> refreshHelpers() async {
    final list = await _helperRepo.getAllHelpers();
    helpers.assignAll(list);
    if (helpers.isNotEmpty &&
        !helpers.any((h) => h.id == activeHelperId.value)) {
      activeHelperId.value = helpers.first.id;
    }
  }

  void selectHelper(String helperId) {
    activeHelperId.value = helperId;
  }

  void switchToCustomer({bool openActiveOrder = false}) {
    currentRole.value = AppRole.customer;
    final active = allOrders.where((o) => o.status.isActive).toList();
    if (openActiveOrder && active.isNotEmpty) {
      Get.offAllNamed(Routes.jaibHome);
      Get.toNamed(Routes.activeOrderTracking, arguments: active.first.id);
    } else {
      Get.offAllNamed(Routes.jaibHome);
    }
  }

  void switchToHelper({String? helperId}) {
    if (helperId != null) {
      activeHelperId.value = helperId;
    } else {
      final active = allOrders.where((o) => o.status.isActive).toList();
      if (active.isNotEmpty) {
        activeHelperId.value = active.first.helperId;
      }
    }
    currentRole.value = AppRole.helper;
    Get.offAllNamed(Routes.helperOrders);
  }

  void toggleRole() {
    if (isCustomerMode) {
      switchToHelper();
    } else {
      switchToCustomer(openActiveOrder: true);
    }
  }
}
