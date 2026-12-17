import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/trade_categories.dart';
import '../../../domain/entities/helper_profile.dart';
import '../../../domain/entities/service_order.dart';
import '../../../domain/entities/wallet_account.dart';
import '../../../domain/exceptions/musaedak_exception.dart';
import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';
import '../../../domain/usecases/approve_and_fund_invoice.dart';
import '../../../domain/usecases/cancel_service_order.dart';
import '../../../domain/usecases/get_matched_helpers.dart';
import '../../../domain/usecases/hold_inspection_escrow.dart';
import '../../../domain/usecases/open_warranty_ticket.dart';
import '../../../domain/usecases/rate_completed_order.dart';
import '../../../routes/app_pages.dart';

/// متحكم رحلة العميل الكاملة داخل خدمة "مساعدك".
class CustomerOrderController extends GetxController {
  CustomerOrderController({
    required this._getMatchedHelpers,
    required this._holdInspectionEscrow,
    required this._approveAndFundInvoice,
    required this._rejectInvoice,
    required this._closeAsInspectionOnly,
    required this._cancelOrder,
    required this._rateOrder,
    required this._openWarrantyTicket,
    required this._orderRepo,
    required this._paymentRepo,
  });

  final GetMatchedHelpers _getMatchedHelpers;
  final HoldInspectionEscrow _holdInspectionEscrow;
  final ApproveAndFundInvoice _approveAndFundInvoice;
  final RejectInvoice _rejectInvoice;
  final CloseAsInspectionOnly _closeAsInspectionOnly;
  final CancelServiceOrder _cancelOrder;
  final RateCompletedOrder _rateOrder;
  final OpenWarrantyTicket _openWarrantyTicket;
  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;

  // ── مسودة الطلب ──
  final Rx<TradeCategory> selectedTrade = TradeCategory.solarEnergy.obs;
  final RxString selectedDistrict = AppConstants.sanaaDistricts.first.obs;
  final issueTextController = TextEditingController();
  final addressTextController = TextEditingController();

  // ── الفنيون المرشحون ──
  final RxList<RankedHelper> matchedHelpers = <RankedHelper>[].obs;
  final Rxn<RankedHelper> selectedHelper = Rxn<RankedHelper>();
  final RxBool isLoadingHelpers = false.obs;

  // ── الطلبات والمحفظة الحية ──
  final RxList<ServiceOrder> customerOrders = <ServiceOrder>[].obs;
  final RxnString currentOrderId = RxnString();
  final Rxn<WalletAccount> customerWallet = Rxn<WalletAccount>();
  final RxBool isSubmitting = false.obs;

  // ── التقييم ──
  final RxInt selectedStars = 5.obs;
  final reviewTextController = TextEditingController();

  StreamSubscription<List<ServiceOrder>>? _ordersSub;
  StreamSubscription<void>? _ledgerSub;

  ServiceOrder? get currentOrder {
    final id = currentOrderId.value;
    if (id != null) {
      for (final o in customerOrders) {
        if (o.id == id) return o;
      }
    }
    return customerOrders.isNotEmpty ? customerOrders.first : null;
  }

  List<ServiceOrder> get activeOrders =>
      customerOrders.where((o) => o.status.isActive).toList();

  List<ServiceOrder> get completedOrders =>
      customerOrders.where((o) => o.status == OrderStatus.completed).toList();

  @override
  void onInit() {
    super.onInit();
    _refreshWallet();
    _ordersSub = _orderRepo.watchOrders().listen((orders) {
      customerOrders.assignAll(
        orders.where((o) => o.customerId == AppConstants.demoCustomerId),
      );
    });
    _ledgerSub = _paymentRepo.onLedgerChanged.listen((_) => _refreshWallet());
  }

  Future<void> _refreshWallet() async {
    customerWallet.value =
        await _paymentRepo.getCustomerWallet(AppConstants.demoCustomerId);
  }

  void selectTrade(TradeCategory trade) {
    selectedTrade.value = trade;
  }

  void selectDistrict(String district) {
    selectedDistrict.value = district;
  }

  void pickQuickIssue(String issue) {
    issueTextController.text = issue;
  }

  /// البحث عن أفضل 3-5 فنيين مرتبين بالخوارزمية.
  Future<void> searchHelpers() async {
    if (issueTextController.text.trim().isEmpty) {
      _showError('يرجى اختيار أو كتابة وصف العطل أولاً');
      return;
    }
    isLoadingHelpers.value = true;
    try {
      final list = await _getMatchedHelpers(
        trade: selectedTrade.value,
        customerDistrict: selectedDistrict.value,
      );
      matchedHelpers.assignAll(list);
      Get.toNamed(Routes.matchedHelpers);
    } finally {
      isLoadingHelpers.value = false;
    }
  }

  void chooseHelperForInspection(RankedHelper ranked) {
    selectedHelper.value = ranked;
    Get.toNamed(Routes.inspectionEscrow);
  }

  /// المرحلة الأولى: دفع وحجز رسوم المعاينة (2,500 ر.ي) في الضمان.
  Future<void> confirmAndPayInspectionFee() async {
    final helper = selectedHelper.value?.helper;
    if (helper == null) return;
    isSubmitting.value = true;
    try {
      final order = await _holdInspectionEscrow(
        customerId: AppConstants.demoCustomerId,
        customerName: AppConstants.demoCustomerName,
        customerPhone: AppConstants.demoCustomerPhone,
        helperId: helper.id,
        trade: selectedTrade.value,
        issueDescription: issueTextController.text.trim(),
        district: selectedDistrict.value,
        addressDetails: addressTextController.text.trim().isEmpty
            ? null
            : addressTextController.text.trim(),
      );
      currentOrderId.value = order.id;
      Get.snackbar(
        'تم حجز رسوم المعاينة في الضمان',
        'تم كشف رقم المساعد وتوليد رمز الوصول (Arrival OTP): ${order.arrivalOtp}',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offNamed(Routes.activeOrderTracking, arguments: order.id);
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  void openOrder(String orderId) {
    currentOrderId.value = orderId;
  }

  /// المرحلة الثانية: موافقة العميل على الفاتورة المفصلة وحجزها في الضمان.
  Future<void> approveInvoice(String orderId) async {
    isSubmitting.value = true;
    try {
      final updated = await _approveAndFundInvoice(orderId);
      currentOrderId.value = updated.id;
      Get.snackbar(
        'تم اعتماد الفاتورة وحجزها في الضمان',
        'رمز التسليم النهائي (Completion OTP): ${updated.completionOtp}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> rejectInvoice(String orderId, String reason) async {
    isSubmitting.value = true;
    try {
      await _rejectInvoice(orderId: orderId, reason: reason);
      Get.snackbar(
        'تم رفض الفاتورة',
        'أُعيدت الفاتورة للمساعد لتعديلها وإرسالها مجدداً',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  /// رفض الفاتورة والاكتفاء بالمعاينة (تُحتسب رسوم المعاينة 2,500 ر.ي للمساعد ويُغلق الطلب).
  Future<void> closeAsInspectionOnly(String orderId, {String? reason}) async {
    isSubmitting.value = true;
    try {
      await _closeAsInspectionOnly(orderId: orderId, reason: reason);
      Get.snackbar(
        'تم إغلاق الطلب — اكتفاء بالمعاينة',
        'احتُسبت رسوم المعاينة (2,500 ر.ي) للمساعد تعويضاً عن حضوره دون خصم قيمة الإصلاح.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> cancelOrder(String orderId) async {
    isSubmitting.value = true;
    try {
      await _cancelOrder(orderId);
      Get.snackbar(
        'تم إلغاء الطلب',
        'أُعيدت رسوم المعاينة (2,500 ر.ي) إلى رصيدك المتاح في جيب',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> submitRating(String orderId) async {
    isSubmitting.value = true;
    try {
      await _rateOrder(
        orderId: orderId,
        stars: selectedStars.value,
        review: reviewTextController.text.trim(),
      );
      reviewTextController.clear();
      Get.snackbar(
        'شكراً لتقييمك',
        'تم تحديث تقييم المساعد وترتيبه بنجاح',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> openWarrantyTicket(String orderId, String description) async {
    isSubmitting.value = true;
    try {
      await _openWarrantyTicket(orderId: orderId, description: description);
      Get.snackbar(
        'تم فتح تذكرة ضمان مجانية (0 ر.ي)',
        'أُرسل طلب "زيارة ضمان مجانية" مباشرة إلى لوحة المساعد المعني ضمن فترة الـ 7 أيام.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showError(String msg) {
    Get.snackbar(
      'تنبيه',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF3A1D21),
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    _ordersSub?.cancel();
    _ledgerSub?.cancel();
    issueTextController.dispose();
    addressTextController.dispose();
    reviewTextController.dispose();
    super.onClose();
  }
}
