import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/trade_categories.dart';
import '../../../core/controllers/app_role_controller.dart';
import '../../../domain/entities/execution_invoice.dart';
import '../../../domain/entities/helper_profile.dart';
import '../../../domain/entities/service_order.dart';
import '../../../domain/entities/wallet_account.dart';
import '../../../domain/exceptions/musaedak_exception.dart';
import '../../../domain/repositories/helper_repo.dart';
import '../../../domain/repositories/order_repo.dart';
import '../../../domain/repositories/payment_gateway_repo.dart';
import '../../../domain/usecases/accept_service_order.dart';
import '../../../domain/usecases/rate_completed_order.dart';
import '../../../domain/usecases/register_helper.dart';
import '../../../domain/usecases/release_final_payout.dart';
import '../../../domain/usecases/submit_itemized_invoice.dart';
import '../../../domain/usecases/verify_arrival_otp.dart';
import '../../../routes/app_pages.dart';

/// متحكم لوحة المساعد (الفني): استقبال الطلبات، إثبات الوصول،
/// بناء الفاتورة المفصلة (أجرة يد + قطع غيار)، تحرير الدفع، وتسجيل فني جديد.
class HelperDashboardController extends GetxController {
  HelperDashboardController({
    required this._acceptOrder,
    required this._verifyArrivalOtp,
    required this._submitInvoice,
    required this._releaseFinalPayout,
    required this._rateCustomer,
    required this._registerHelper,
    required this._helperRepo,
    required this._orderRepo,
    required this._paymentRepo,
    required this._roleController,
  });

  final AcceptServiceOrder _acceptOrder;
  final VerifyArrivalOtp _verifyArrivalOtp;
  final SubmitItemizedInvoice _submitInvoice;
  final ReleaseFinalPayout _releaseFinalPayout;
  final RateCustomerByHelper _rateCustomer;
  final RegisterHelper _registerHelper;
  final HelperRepository _helperRepo;
  final OrderRepository _orderRepo;
  final PaymentGatewayRepository _paymentRepo;
  final AppRoleController _roleController;

  // ── حالة المساعد والطلبات ──
  final Rxn<HelperProfile> currentHelper = Rxn<HelperProfile>();
  final Rxn<WalletAccount> helperWallet = Rxn<WalletAccount>();
  final RxList<ServiceOrder> helperOrders = <ServiceOrder>[].obs;
  final RxnString selectedOrderId = RxnString();
  final RxBool isSubmitting = false.obs;

  // ── حقول OTP والفاتورة ──
  final arrivalOtpController = TextEditingController();
  final completionOtpController = TextEditingController();
  final laborDescController = TextEditingController();
  final laborAmountController = TextEditingController();
  final invoiceNotesController = TextEditingController();
  final RxInt liveLaborAmount = 0.obs;
  final RxList<SparePartItem> spareParts = <SparePartItem>[].obs;

  // ── تقييم العامل للعميل (التقييم المتبادل) ──
  final RxInt selectedCustomerStars = 5.obs;
  final customerReviewController = TextEditingController();

  // ── حقول تسجيل عامل جديد (Helper Onboarding) ──
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final nationalIdController = TextEditingController();
  final endorsementDetailsController = TextEditingController();
  final yearsExpController = TextEditingController(text: '4');
  final bioController = TextEditingController();
  final Rx<TradeCategory> regTrade = TradeCategory.solarEnergy.obs;
  final RxString regDistrict = AppConstants.sanaaDistricts.first.obs;
  final RxString regEndorsementSource =
      AppConstants.endorsementSources.first.obs;
  final RxBool hasNationalIdPhoto = false.obs;
  final RxList<String> portfolioPhotos = <String>[].obs;

  StreamSubscription<List<ServiceOrder>>? _ordersSub;
  StreamSubscription<void>? _ledgerSub;
  Worker? _helperIdWorker;
  List<ServiceOrder> _allOrdersCache = const [];

  ServiceOrder? get selectedOrder {
    final id = selectedOrderId.value;
    if (id == null) return null;
    for (final o in _allOrdersCache) {
      if (o.id == id) return o;
    }
    return null;
  }

  List<ServiceOrder> get incomingOrders => helperOrders
      .where((o) => o.status == OrderStatus.awaitingAcceptance)
      .toList();

  List<ServiceOrder> get activeOrders => helperOrders
      .where(
        (o) =>
            o.status == OrderStatus.accepted ||
            o.status == OrderStatus.arrived ||
            o.status == OrderStatus.invoiceSubmitted ||
            o.status == OrderStatus.inProgress,
      )
      .toList();

  List<ServiceOrder> get completedOrders =>
      helperOrders.where((o) => o.status == OrderStatus.completed).toList();

  int get sparePartsTotal =>
      spareParts.fold<int>(0, (sum, p) => sum + p.total);

  CommissionBreakdown get liveCommission =>
      SubmitItemizedInvoice.previewCommission(liveLaborAmount.value);

  @override
  void onInit() {
    super.onInit();
    laborAmountController.addListener(() {
      liveLaborAmount.value =
          int.tryParse(laborAmountController.text.replaceAll(',', '').trim()) ??
              0;
    });

    _loadActiveHelper();
    _helperIdWorker = ever(_roleController.activeHelperId, (_) {
      _loadActiveHelper();
    });
    _ordersSub = _orderRepo.watchOrders().listen((orders) {
      _allOrdersCache = orders;
      _filterOrders();
    });
    _ledgerSub = _paymentRepo.onLedgerChanged.listen((_) => _loadActiveHelper());
  }

  Future<void> _loadActiveHelper() async {
    final helperId = _roleController.activeHelperId.value;
    currentHelper.value = await _helperRepo.getHelperById(helperId);
    helperWallet.value = await _paymentRepo.getHelperWallet(helperId);
    _filterOrders();
  }

  void _filterOrders() {
    final helperId = _roleController.activeHelperId.value;
    helperOrders.assignAll(
      _allOrdersCache.where((o) => o.helperId == helperId),
    );
  }

  void switchActiveHelper(String helperId) {
    _roleController.selectHelper(helperId);
  }

  void openOrderWorkspace(String orderId) {
    selectedOrderId.value = orderId;
    arrivalOtpController.clear();
    completionOtpController.clear();
    Get.toNamed(Routes.helperInvoiceBuilder, arguments: orderId);
  }

  /// قبول الطلب خلال نافذة 5 دقائق.
  Future<void> acceptOrder(String orderId) async {
    isSubmitting.value = true;
    try {
      await _acceptOrder(
        orderId: orderId,
        helperId: _roleController.activeHelperId.value,
      );
      await _loadActiveHelper();
      Get.snackbar(
        'تم قبول الطلب',
        'توجّه لموقع العميل واطلب منه رمز الوصول (Arrival OTP) عند حضورك.',
        snackPosition: SnackPosition.BOTTOM,
      );
      openOrderWorkspace(orderId);
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  /// إثبات الوصول عبر Arrival OTP وتحرير رسوم المعاينة (2,500 ر.ي) لمحفظة الفني.
  Future<void> verifyArrival(String orderId) async {
    isSubmitting.value = true;
    try {
      final updated = await _verifyArrivalOtp(
        orderId: orderId,
        helperId: _roleController.activeHelperId.value,
        enteredOtp: arrivalOtpController.text.trim(),
      );
      arrivalOtpController.clear();
      await _loadActiveHelper();
      Get.snackbar(
        updated.isWarrantyVisit
            ? 'تم تأكيد حضور زيارة الضمان المجانية'
            : 'تم إثبات الوصول بنجاح',
        updated.isWarrantyVisit
            ? 'تم إغلاق زيارة الضمان المجانية (0 ر.ي) بنجاح.'
            : 'تم تحويل رسوم المعاينة (2,500 ر.ي) إلى محفظتك. يمكنك الآن إرسال فاتورة التنفيذ.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  void addSparePart(String name, int unitPrice, int qty) {
    if (name.trim().isEmpty || unitPrice <= 0 || qty <= 0) {
      _showError('يرجى إدخال اسم القطعة وسعر وكمية صحيحة');
      return;
    }
    spareParts.add(
      SparePartItem(name: name.trim(), unitPrice: unitPrice, quantity: qty),
    );
  }

  void removeSparePartAt(int index) {
    if (index >= 0 && index < spareParts.length) {
      spareParts.removeAt(index);
    }
  }

  /// إرسال فاتورة التنفيذ المفصلة (أجرة يد + قطع غيار معفاة).
  Future<void> submitInvoice(String orderId) async {
    isSubmitting.value = true;
    try {
      await _submitInvoice(
        orderId: orderId,
        helperId: _roleController.activeHelperId.value,
        laborDescription: laborDescController.text.trim(),
        laborAmount: liveLaborAmount.value,
        spareParts: spareParts.toList(),
        notes: invoiceNotesController.text.trim(),
      );
      laborDescController.clear();
      laborAmountController.clear();
      invoiceNotesController.clear();
      spareParts.clear();
      Get.snackbar(
        'تم إرسال الفاتورة للعميل',
        'بانتظار موافقة العميل وحجز قيمة الفاتورة في الضمان.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  /// إثبات التسليم النهائي عبر Completion OTP وتحرير المستحقات تلقائياً.
  Future<void> completeOrderWithOtp(String orderId) async {
    isSubmitting.value = true;
    try {
      await _releaseFinalPayout(
        orderId: orderId,
        helperId: _roleController.activeHelperId.value,
        enteredOtp: completionOtpController.text.trim(),
      );
      completionOtpController.clear();
      await _loadActiveHelper();
      await _roleController.refreshHelpers();
      Get.snackbar(
        'تم تحرير المستحقات لمحفظتك!',
        'أُضيف صافي أجرة اليد + قيمة قطع الغيار لمحفظتك وتم تفعيل ضمان 7 أيام.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  /// تقييم العامل للعميل (1-5 نجوم) بعد إتمام الطلب.
  Future<void> submitCustomerRating(String orderId) async {
    isSubmitting.value = true;
    try {
      await _rateCustomer(
        orderId: orderId,
        helperId: _roleController.activeHelperId.value,
        stars: selectedCustomerStars.value,
        review: customerReviewController.text.trim(),
      );
      customerReviewController.clear();
      Get.snackbar(
        'شكراً لتقييمك',
        'تم حفظ تقييمك للعميل بنجاح.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on MusaedakException catch (e) {
      _showError(e.messageAr);
    } finally {
      isSubmitting.value = false;
    }
  }

  // ───────────────────────── تسجيل فني جديد ─────────────────────────

  void toggleNationalIdPhoto() => hasNationalIdPhoto.toggle();

  void addMockPortfolioPhoto() {
    final idx = portfolioPhotos.length + 1;
    portfolioPhotos.add('work_sample_${regTrade.value.code}_0$idx.jpg');
  }

  void removePortfolioPhoto(int index) {
    if (index >= 0 && index < portfolioPhotos.length) {
      portfolioPhotos.removeAt(index);
    }
  }

  Future<void> submitHelperRegistration() async {
    if (!hasNationalIdPhoto.value) {
      _showError('يرجى إرفاق صورة البطاقة الشخصية للتحقق الأمني');
      return;
    }
    isSubmitting.value = true;
    try {
      final app = HelperApplication(
        fullName: fullNameController.text.trim(),
        trade: regTrade.value,
        district: regDistrict.value,
        phoneNumber: phoneController.text.trim(),
        nationalIdNumber: nationalIdController.text.trim(),
        endorsementSource: regEndorsementSource.value,
        endorsementDetails: endorsementDetailsController.text.trim().isEmpty
            ? null
            : endorsementDetailsController.text.trim(),
        portfolioImagePaths: portfolioPhotos.toList(),
        yearsOfExperience: int.tryParse(yearsExpController.text.trim()) ?? 1,
        bio: bioController.text.trim().isEmpty
            ? null
            : bioController.text.trim(),
      );
      final created = await _registerHelper(app);
      await _roleController.refreshHelpers();
      fullNameController.clear();
      phoneController.clear();
      nationalIdController.clear();
      endorsementDetailsController.clear();
      bioController.clear();
      hasNationalIdPhoto.value = false;
      portfolioPhotos.clear();

      Get.snackbar(
        'مرحباً بك في مساعدك!',
        'تم تفعيل حسابك (${created.fullName}) ضمن فترة التجربة (أول 3 طلبات تحت المراقبة).',
        snackPosition: SnackPosition.BOTTOM,
      );
      _roleController.switchToHelper(helperId: created.id);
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
    _helperIdWorker?.dispose();
    arrivalOtpController.dispose();
    completionOtpController.dispose();
    laborDescController.dispose();
    laborAmountController.dispose();
    invoiceNotesController.dispose();
    customerReviewController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    nationalIdController.dispose();
    endorsementDetailsController.dispose();
    yearsExpController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
