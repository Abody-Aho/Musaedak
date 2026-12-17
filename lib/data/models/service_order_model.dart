import '../../core/constants/trade_categories.dart';
import '../../domain/entities/service_order.dart';
import 'execution_invoice_model.dart';

/// نموذج JSON لطلب الخدمة.
class ServiceOrderModel {
  const ServiceOrderModel._();

  static ServiceOrder fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) =>
        json[key] == null ? null : DateTime.parse(json[key] as String);

    return ServiceOrder(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      customerName: json['customer_name'] as String,
      customerPhone: json['customer_phone'] as String,
      helperId: json['helper_id'] as String,
      helperName: json['helper_name'] as String,
      helperPhone: json['helper_phone'] as String,
      trade: TradeCategory.fromCode(json['trade'] as String),
      issueDescription: json['issue_description'] as String,
      district: json['district'] as String,
      addressDetails: json['address_details'] as String?,
      inspectionFee: (json['inspection_fee'] as num).toInt(),
      inspectionEscrowHeld: json['inspection_escrow_held'] as bool,
      arrivalOtp: json['arrival_otp'] as String,
      completionOtp: json['completion_otp'] as String?,
      status: OrderStatus.values.byName(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      acceptanceDeadline: DateTime.parse(json['acceptance_deadline'] as String),
      acceptedAt: date('accepted_at'),
      arrivedAt: date('arrived_at'),
      invoiceFundedAt: date('invoice_funded_at'),
      completedAt: date('completed_at'),
      invoice: json['invoice'] == null
          ? null
          : ExecutionInvoiceModel.fromJson(
              json['invoice'] as Map<String, dynamic>,
            ),
      invoiceRejectionReason: json['invoice_rejection_reason'] as String?,
      warrantyExpiresAt: date('warranty_expires_at'),
      warrantyTickets: (json['warranty_tickets'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(
            (t) => WarrantyTicket(
              id: t['id'] as String,
              orderId: t['order_id'] as String,
              description: t['description'] as String,
              openedAt: DateTime.parse(t['opened_at'] as String),
              status: WarrantyTicketStatus.values.byName(t['status'] as String),
            ),
          )
          .toList(),
      arrivalOtpAttempts: (json['arrival_otp_attempts'] as num?)?.toInt() ?? 0,
      completionOtpAttempts:
          (json['completion_otp_attempts'] as num?)?.toInt() ?? 0,
      customerRating: (json['customer_rating'] as num?)?.toInt(),
      customerReview: json['customer_review'] as String?,
      helperRatingForCustomer:
          (json['helper_rating_for_customer'] as num?)?.toInt(),
      helperReviewForCustomer: json['helper_review_for_customer'] as String?,
      orderKind: OrderKind.fromCode(json['order_kind'] as String?),
      parentOrderId: json['parent_order_id'] as String?,
    );
  }

  static Map<String, dynamic> toJson(ServiceOrder o) => {
        'id': o.id,
        'customer_id': o.customerId,
        'customer_name': o.customerName,
        'customer_phone': o.customerPhone,
        'helper_id': o.helperId,
        'helper_name': o.helperName,
        'helper_phone': o.helperPhone,
        'trade': o.trade.code,
        'issue_description': o.issueDescription,
        'district': o.district,
        'address_details': o.addressDetails,
        'inspection_fee': o.inspectionFee,
        'inspection_escrow_held': o.inspectionEscrowHeld,
        'arrival_otp': o.arrivalOtp,
        'completion_otp': o.completionOtp,
        'status': o.status.name,
        'created_at': o.createdAt.toIso8601String(),
        'acceptance_deadline': o.acceptanceDeadline.toIso8601String(),
        'accepted_at': o.acceptedAt?.toIso8601String(),
        'arrived_at': o.arrivedAt?.toIso8601String(),
        'invoice_funded_at': o.invoiceFundedAt?.toIso8601String(),
        'completed_at': o.completedAt?.toIso8601String(),
        'invoice': o.invoice == null
            ? null
            : ExecutionInvoiceModel.fromEntity(o.invoice!).toJson(),
        'invoice_rejection_reason': o.invoiceRejectionReason,
        'warranty_expires_at': o.warrantyExpiresAt?.toIso8601String(),
        'warranty_tickets': o.warrantyTickets
            .map((t) => {
                  'id': t.id,
                  'order_id': t.orderId,
                  'description': t.description,
                  'opened_at': t.openedAt.toIso8601String(),
                  'status': t.status.name,
                })
            .toList(),
        'arrival_otp_attempts': o.arrivalOtpAttempts,
        'completion_otp_attempts': o.completionOtpAttempts,
        'customer_rating': o.customerRating,
        'customer_review': o.customerReview,
        'helper_rating_for_customer': o.helperRatingForCustomer,
        'helper_review_for_customer': o.helperReviewForCustomer,
        'order_kind': o.orderKind.code,
        'parent_order_id': o.parentOrderId,
      };
}
