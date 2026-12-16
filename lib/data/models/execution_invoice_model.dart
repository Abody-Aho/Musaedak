import '../../domain/entities/execution_invoice.dart';

/// نموذج JSON لفاتورة التنفيذ.
class ExecutionInvoiceModel extends ExecutionInvoice {
  const ExecutionInvoiceModel({
    required super.id,
    required super.orderId,
    required super.laborDescription,
    required super.laborAmount,
    required super.spareParts,
    required super.commission,
    required super.createdAt,
    super.notes,
  });

  factory ExecutionInvoiceModel.fromJson(Map<String, dynamic> json) {
    final c = json['commission'] as Map<String, dynamic>;
    return ExecutionInvoiceModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      laborDescription: json['labor_description'] as String,
      laborAmount: (json['labor_amount'] as num).toInt(),
      spareParts: (json['spare_parts'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(
            (p) => SparePartItem(
              name: p['name'] as String,
              unitPrice: (p['unit_price'] as num).toInt(),
              quantity: (p['quantity'] as num).toInt(),
            ),
          )
          .toList(),
      commission: CommissionBreakdown(
        laborAmount: (c['labor_amount'] as num).toInt(),
        totalCommission: (c['total_commission'] as num).toInt(),
        emergencyFund: (c['emergency_fund'] as num).toInt(),
        jaibShare: (c['jaib_share'] as num).toInt(),
        alphaOneShare: (c['alphaone_share'] as num).toInt(),
        helperNetLabor: (c['helper_net_labor'] as num).toInt(),
        commissionRate: (c['commission_rate'] as num).toDouble(),
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      notes: json['notes'] as String?,
    );
  }

  factory ExecutionInvoiceModel.fromEntity(ExecutionInvoice e) =>
      ExecutionInvoiceModel(
        id: e.id,
        orderId: e.orderId,
        laborDescription: e.laborDescription,
        laborAmount: e.laborAmount,
        spareParts: e.spareParts,
        commission: e.commission,
        createdAt: e.createdAt,
        notes: e.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_id': orderId,
        'labor_description': laborDescription,
        'labor_amount': laborAmount,
        'spare_parts': spareParts
            .map((p) => {
                  'name': p.name,
                  'unit_price': p.unitPrice,
                  'quantity': p.quantity,
                })
            .toList(),
        'commission': {
          'labor_amount': commission.laborAmount,
          'total_commission': commission.totalCommission,
          'emergency_fund': commission.emergencyFund,
          'jaib_share': commission.jaibShare,
          'alphaone_share': commission.alphaOneShare,
          'helper_net_labor': commission.helperNetLabor,
          'commission_rate': commission.commissionRate,
        },
        'created_at': createdAt.toIso8601String(),
        'notes': notes,
      };
}
