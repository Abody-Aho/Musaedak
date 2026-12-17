import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/datasources/mock_jaib_escrow_ds.dart';
import '../../data/datasources/mock_orders_ds.dart';
import '../../data/datasources/mock_sanaa_helpers_ds.dart';
import '../../domain/entities/helper_profile.dart';
import '../../domain/entities/service_order.dart';
import '../../domain/repositories/helper_repo.dart';
import '../../domain/repositories/order_repo.dart';
import '../../routes/app_pages.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

enum AppRole {
  customer('وضع العميل'),
  helper('وضع المساعد');

  const AppRole(this.labelAr);
  final String labelAr;
}

/// متحكم عالمي دائم للتبديل الفوري بين (وضع العميل) و(وضع المساعد/الفني)،
/// وإعادة ضبط بيانات العرض (Reset Demo)، وإرسال إشعارات تفاعلية عند الانتقال بين الأدوار.
class AppRoleController extends GetxController {
  AppRoleController({
    required this._helperRepo,
    required this._orderRepo,
    required this._escrowDs,
    required this._ordersDs,
    required this._helpersDs,
  });

  final HelperRepository _helperRepo;
  final OrderRepository _orderRepo;
  final MockJaibEscrowDataSource _escrowDs;
  final MockOrdersDataSource _ordersDs;
  final MockSanaaHelpersDataSource _helpersDs;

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

    // إشعار تفاعلي عند الانتقال لوضع العميل إذا كانت هناك فاتورة أو تحديث مهم.
    if (active.isNotEmpty) {
      final top = active.first;
      if (top.status == OrderStatus.invoiceSubmitted) {
        _notify(
          'وصلت فاتورة تنفيذ جديدة',
          'أرسل ${top.helperName} فاتورة مفصلة لطلب ${top.id} بانتظار اعتمادك.',
          accent: AppColors.jaibRed,
        );
      } else if (top.status == OrderStatus.accepted) {
        _notify(
          'المساعد في الطريق إليك',
          'قبل ${top.helperName} الطلب — جهّز رمز الوصول (${top.arrivalOtp}).',
          accent: AppColors.escrowAmber,
        );
      }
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

    // إشعار تفاعلي للعامل بالطلبات الواردة أو زيارات الضمان المجانية.
    final incoming = allOrders
        .where(
          (o) =>
              o.helperId == activeHelperId.value &&
              o.status == OrderStatus.awaitingAcceptance,
        )
        .toList();
    if (incoming.isNotEmpty) {
      final top = incoming.first;
      if (top.isWarrantyVisit) {
        _notify(
          'زيارة ضمان مجانية جديدة (0 ر.ي)',
          'تذكرة ضمان ضمن فترة الـ 7 أيام من ${top.customerName} (${top.district}).',
          accent: AppColors.escrowAmber,
        );
      } else {
        _notify(
          'طلب جديد — رسوم المعاينة محجوزة',
          'حجز ${top.customerName} مبلغ ${AppConstants.inspectionFee} ر.ي في الضمان.',
          accent: AppColors.helperModeAccent,
        );
      }
    }
  }

  void toggleRole() {
    if (isCustomerMode) {
      switchToHelper();
    } else {
      switchToCustomer(openActiveOrder: true);
    }
  }

  /// إعادة ضبط جميع بيانات العرض (الطلبات، رصيد 150,000 ر.ي، الفنيون) فوراً.
  Future<void> resetDemoData() async {
    _ordersDs.reset();
    _escrowDs.reset();
    _helpersDs.reset();
    await refreshHelpers();
    activeHelperId.value = 'hlp-001';
    currentRole.value = AppRole.customer;
    Get.offAllNamed(Routes.jaibHome);
    _notify(
      'تمت إعادة ضبط بيانات العرض',
      'تم تصفير الطلبات وإعادة رصيد العميل إلى 150,000 ريال يمني.',
      accent: AppColors.success,
    );
  }

  void _notify(String title, String message, {required Color accent}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.fromLTRB(12, 34, 12, 0),
      backgroundColor: AppColors.surfaceElevated,
      borderColor: accent.withValues(alpha: 0.7),
      borderWidth: 1,
      colorText: AppColors.textPrimary,
      duration: const Duration(seconds: 3),
    );
  }
}
