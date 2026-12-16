import 'package:get/get.dart';

import '../presentation/musaedak_customer/bindings/customer_binding.dart';
import '../presentation/musaedak_customer/views/active_order_tracking_view.dart';
import '../presentation/musaedak_customer/views/completion_warranty_view.dart';
import '../presentation/musaedak_customer/views/inspection_escrow_view.dart';
import '../presentation/musaedak_customer/views/matched_helpers_view.dart';
import '../presentation/musaedak_customer/views/trade_selection_view.dart';
import '../presentation/musaedak_helper/bindings/helper_binding.dart';
import '../presentation/musaedak_helper/views/helper_invoice_builder_view.dart';
import '../presentation/musaedak_helper/views/helper_onboarding_view.dart';
import '../presentation/musaedak_helper/views/helper_orders_view.dart';
import '../presentation/wallet_host/bindings/wallet_binding.dart';
import '../presentation/wallet_host/views/jaib_home_view.dart';

part 'app_routes.dart';

abstract final class AppPages {
  static const String initial = Routes.jaibHome;

  static const Transition _transition = Transition.cupertino;

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: Routes.jaibHome,
      page: () => const JaibHomeView(),
      binding: WalletBinding(),
    ),

    // ── رحلة العميل ──
    GetPage(
      name: Routes.tradeSelection,
      page: () => const TradeSelectionView(),
      binding: CustomerBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.matchedHelpers,
      page: () => const MatchedHelpersView(),
      binding: CustomerBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.inspectionEscrow,
      page: () => const InspectionEscrowView(),
      binding: CustomerBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.activeOrderTracking,
      page: () => const ActiveOrderTrackingView(),
      binding: CustomerBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.completionWarranty,
      page: () => const CompletionWarrantyView(),
      binding: CustomerBinding(),
      transition: _transition,
    ),

    // ── رحلة المساعد ──
    GetPage(
      name: Routes.helperOnboarding,
      page: () => const HelperOnboardingView(),
      binding: HelperBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.helperOrders,
      page: () => const HelperOrdersView(),
      binding: HelperBinding(),
      transition: _transition,
    ),
    GetPage(
      name: Routes.helperInvoiceBuilder,
      page: () => const HelperInvoiceBuilderView(),
      binding: HelperBinding(),
      transition: _transition,
    ),
  ];
}
