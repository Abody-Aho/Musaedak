part of 'app_pages.dart';

/// أسماء المسارات.
abstract final class Routes {
  // ── المحفظة الحاضنة ──
  static const String jaibHome = '/';

  // ── رحلة العميل ──
  static const String tradeSelection = '/musaedak/customer/trade';
  static const String matchedHelpers = '/musaedak/customer/helpers';
  static const String inspectionEscrow = '/musaedak/customer/inspection-escrow';
  static const String activeOrderTracking = '/musaedak/customer/order';
  static const String completionWarranty = '/musaedak/customer/completion';

  // ── رحلة المساعد ──
  static const String helperOnboarding = '/musaedak/helper/onboarding';
  static const String helperOrders = '/musaedak/helper/orders';
  static const String helperInvoiceBuilder = '/musaedak/helper/invoice';
}
