import '../../core/constants/trade_categories.dart';
import 'execution_invoice.dart';

/// نوع الطلب: طلب خدمة عادي أو زيارة ضمان مجانية (0 ريال) خلال 7 أيام.
enum OrderKind {
  standard('standard', 'طلب خدمة'),
  warrantyVisit('warranty_visit', 'زيارة ضمان مجانية');

  const OrderKind(this.code, this.labelAr);
  final String code;
  final String labelAr;

  static OrderKind fromCode(String? code) => OrderKind.values.firstWhere(
        (k) => k.code == code,
        orElse: () => OrderKind.standard,
      );
}

/// دورة حياة طلب الخدمة.
enum OrderStatus {
  /// تم حجز رسوم المعاينة في الضمان، بانتظار قبول الفني (5 دقائق).
  awaitingAcceptance('بانتظار قبول المساعد'),

  /// قبل الفني الطلب وهو في الطريق.
  accepted('المساعد في الطريق'),

  /// أدخل الفني Arrival OTP — استحق رسوم المعاينة.
  arrived('تمت المعاينة'),

  /// أرسل الفني فاتورة التنفيذ المفصلة وتنتظر موافقة العميل.
  invoiceSubmitted('بانتظار اعتماد الفاتورة'),

  /// اعتمد العميل الفاتورة وتم حجز قيمتها في الضمان — جاري التنفيذ.
  inProgress('جاري التنفيذ'),

  /// أُدخل Completion OTP وتم تحويل المستحقات وتفعيل الضمان.
  completed('مكتمل'),

  /// رفض العميل فاتورة التنفيذ واكتفى بالمعاينة (تُحتسب رسوم المعاينة للفني).
  inspectionOnlyClosed('مغلق — اكتفاء بالمعاينة'),

  /// انتهت نافذة القبول دون رد، واسترجع العميل رسوم المعاينة.
  expired('انتهت مهلة القبول'),

  /// ألغي الطلب قبل الوصول (مع الاسترجاع).
  cancelled('ملغي');

  const OrderStatus(this.labelAr);
  final String labelAr;

  bool get isActive =>
      this != completed &&
      this != inspectionOnlyClosed &&
      this != expired &&
      this != cancelled;

  /// هل حُجزت رسوم المعاينة (وبالتالي يُكشف رقم الفني)؟
  bool get revealsHelperPhone => this != expired && this != cancelled;
}

enum WarrantyTicketStatus {
  open('مفتوحة'),
  resolved('تم الحل');

  const WarrantyTicketStatus(this.labelAr);
  final String labelAr;
}

/// تذكرة ضمان صيانة (خلال 7 أيام من الإكمال).
class WarrantyTicket {
  const WarrantyTicket({
    required this.id,
    required this.orderId,
    required this.description,
    required this.openedAt,
    this.status = WarrantyTicketStatus.open,
  });

  final String id;
  final String orderId;
  final String description;
  final DateTime openedAt;
  final WarrantyTicketStatus status;
}

/// طلب الخدمة الكامل.
class ServiceOrder {
  const ServiceOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.helperId,
    required this.helperName,
    required this.helperPhone,
    required this.trade,
    required this.issueDescription,
    required this.district,
    required this.inspectionFee,
    required this.inspectionEscrowHeld,
    required this.arrivalOtp,
    required this.status,
    required this.createdAt,
    required this.acceptanceDeadline,
    this.addressDetails,
    this.completionOtp,
    this.acceptedAt,
    this.arrivedAt,
    this.invoiceFundedAt,
    this.completedAt,
    this.invoice,
    this.invoiceRejectionReason,
    this.warrantyExpiresAt,
    this.warrantyTickets = const [],
    this.arrivalOtpAttempts = 0,
    this.completionOtpAttempts = 0,
    this.customerRating,
    this.customerReview,
    this.helperRatingForCustomer,
    this.helperReviewForCustomer,
    this.orderKind = OrderKind.standard,
    this.parentOrderId,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String helperId;
  final String helperName;

  /// الرقم الحقيقي — استخدم [visibleHelperPhone] في الواجهات.
  final String helperPhone;

  final TradeCategory trade;
  final String issueDescription;
  final String district;
  final String? addressDetails;

  final int inspectionFee;
  final bool inspectionEscrowHeld;

  /// رمز الوصول — يظهر للعميل فقط ويُدخله الفني عند الوصول.
  final String arrivalOtp;

  /// رمز التسليم — يُولَّد بعد تمويل الفاتورة ويظهر للعميل فقط.
  final String? completionOtp;

  final OrderStatus status;
  final DateTime createdAt;
  final DateTime acceptanceDeadline;
  final DateTime? acceptedAt;
  final DateTime? arrivedAt;
  final DateTime? invoiceFundedAt;
  final DateTime? completedAt;

  final ExecutionInvoice? invoice;
  final String? invoiceRejectionReason;

  final DateTime? warrantyExpiresAt;
  final List<WarrantyTicket> warrantyTickets;

  final int arrivalOtpAttempts;
  final int completionOtpAttempts;

  final int? customerRating;
  final String? customerReview;
  final int? helperRatingForCustomer;
  final String? helperReviewForCustomer;
  final OrderKind orderKind;
  final String? parentOrderId;

  bool get isWarrantyVisit => orderKind == OrderKind.warrantyVisit;

  /// رقم الفني لا يظهر إلا بعد حجز رسوم المعاينة في الضمان (أو في زيارة الضمان).
  String get visibleHelperPhone =>
      (inspectionEscrowHeld || isWarrantyVisit) && status.revealsHelperPhone
          ? helperPhone
          : _mask(helperPhone);

  bool get isPhoneRevealed =>
      (inspectionEscrowHeld || isWarrantyVisit) && status.revealsHelperPhone;

  bool isAcceptanceExpired(DateTime now) =>
      status == OrderStatus.awaitingAcceptance && now.isAfter(acceptanceDeadline);

  bool isWarrantyActive(DateTime now) =>
      status == OrderStatus.completed &&
      warrantyExpiresAt != null &&
      now.isBefore(warrantyExpiresAt!);

  Duration warrantyRemaining(DateTime now) =>
      isWarrantyActive(now) ? warrantyExpiresAt!.difference(now) : Duration.zero;

  bool get hasOpenWarrantyTicket =>
      warrantyTickets.any((t) => t.status == WarrantyTicketStatus.open);

  /// إجمالي ما دفعه العميل (المعاينة + الفاتورة إن وجدت).
  int get customerGrandTotal =>
      inspectionFee +
      (status == OrderStatus.inProgress || status == OrderStatus.completed
          ? invoice?.customerTotal ?? 0
          : 0);

  static String _mask(String phone) => phone.length <= 2
      ? phone
      : phone.substring(0, 2) + '*' * (phone.length - 2);

  ServiceOrder copyWith({
    OrderStatus? status,
    bool? inspectionEscrowHeld,
    String? completionOtp,
    DateTime? acceptedAt,
    DateTime? arrivedAt,
    DateTime? invoiceFundedAt,
    DateTime? completedAt,
    ExecutionInvoice? invoice,
    bool clearInvoice = false,
    String? invoiceRejectionReason,
    bool clearRejectionReason = false,
    DateTime? warrantyExpiresAt,
    List<WarrantyTicket>? warrantyTickets,
    int? arrivalOtpAttempts,
    int? completionOtpAttempts,
    int? customerRating,
    String? customerReview,
    int? helperRatingForCustomer,
    String? helperReviewForCustomer,
  }) =>
      ServiceOrder(
        id: id,
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        helperId: helperId,
        helperName: helperName,
        helperPhone: helperPhone,
        trade: trade,
        issueDescription: issueDescription,
        district: district,
        addressDetails: addressDetails,
        inspectionFee: inspectionFee,
        inspectionEscrowHeld: inspectionEscrowHeld ?? this.inspectionEscrowHeld,
        arrivalOtp: arrivalOtp,
        completionOtp: completionOtp ?? this.completionOtp,
        status: status ?? this.status,
        createdAt: createdAt,
        acceptanceDeadline: acceptanceDeadline,
        acceptedAt: acceptedAt ?? this.acceptedAt,
        arrivedAt: arrivedAt ?? this.arrivedAt,
        invoiceFundedAt: invoiceFundedAt ?? this.invoiceFundedAt,
        completedAt: completedAt ?? this.completedAt,
        invoice: clearInvoice ? null : (invoice ?? this.invoice),
        invoiceRejectionReason: clearRejectionReason
            ? null
            : (invoiceRejectionReason ?? this.invoiceRejectionReason),
        warrantyExpiresAt: warrantyExpiresAt ?? this.warrantyExpiresAt,
        warrantyTickets: warrantyTickets ?? this.warrantyTickets,
        arrivalOtpAttempts: arrivalOtpAttempts ?? this.arrivalOtpAttempts,
        completionOtpAttempts:
            completionOtpAttempts ?? this.completionOtpAttempts,
        customerRating: customerRating ?? this.customerRating,
        customerReview: customerReview ?? this.customerReview,
        helperRatingForCustomer:
            helperRatingForCustomer ?? this.helperRatingForCustomer,
        helperReviewForCustomer:
            helperReviewForCustomer ?? this.helperReviewForCustomer,
        orderKind: orderKind,
        parentOrderId: parentOrderId,
      );
}
