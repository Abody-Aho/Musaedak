/// بند قطعة غيار (معفى من العمولة).
class SparePartItem {
  const SparePartItem({
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
  });

  final String name;
  final int unitPrice;
  final int quantity;

  int get total => unitPrice * quantity;
}

/// تفصيل عمولة المنصة على أجرة اليد.
///
/// المعادلة (بالقيم الافتراضية):
/// - العمولة الإجمالية = 10% × أجرة اليد
/// - صندوق الطوارئ = 2% × أجرة اليد (تُستقطع من داخل الـ 10%)
/// - صافي العمولة (8%) يُقسّم: 65% جيب، 35% AlphaOne
/// - صافي الفني من أجرة اليد = أجرة اليد − العمولة الإجمالية
///
/// يتم التقريب لأقرب ريال مع ضمان أن مجموع الأجزاء = الكل دائماً.
class CommissionBreakdown {
  const CommissionBreakdown({
    required this.laborAmount,
    required this.totalCommission,
    required this.emergencyFund,
    required this.jaibShare,
    required this.alphaOneShare,
    required this.helperNetLabor,
    required this.commissionRate,
  });

  factory CommissionBreakdown.calculate({
    required int laborAmount,
    required double commissionRate,
    required double emergencyFundRate,
    required double jaibShareOfNet,
  }) {
    assert(emergencyFundRate <= commissionRate);
    final total = (laborAmount * commissionRate).round();
    final emergency = (laborAmount * emergencyFundRate).round().clamp(0, total);
    final net = total - emergency;
    final jaib = (net * jaibShareOfNet).round();
    final alpha = net - jaib;
    return CommissionBreakdown(
      laborAmount: laborAmount,
      totalCommission: total,
      emergencyFund: emergency,
      jaibShare: jaib,
      alphaOneShare: alpha,
      helperNetLabor: laborAmount - total,
      commissionRate: commissionRate,
    );
  }

  final int laborAmount;
  final int totalCommission;
  final int emergencyFund;
  final int jaibShare;
  final int alphaOneShare;
  final int helperNetLabor;
  final double commissionRate;

  bool get isBalanced =>
      emergencyFund + jaibShare + alphaOneShare == totalCommission &&
      helperNetLabor + totalCommission == laborAmount;
}

/// فاتورة التنفيذ المفصّلة (المرحلة الثانية من الضمان).
///
/// مقسّمة إجبارياً إلى:
/// 1) أجرة اليد (المصنعية) — خاضعة للعمولة.
/// 2) قطع الغيار — معفاة من العمولة (0%).
class ExecutionInvoice {
  const ExecutionInvoice({
    required this.id,
    required this.orderId,
    required this.laborDescription,
    required this.laborAmount,
    required this.spareParts,
    required this.commission,
    required this.createdAt,
    this.notes,
  });

  final String id;
  final String orderId;
  final String laborDescription;
  final int laborAmount;
  final List<SparePartItem> spareParts;
  final CommissionBreakdown commission;
  final DateTime createdAt;
  final String? notes;

  int get sparePartsTotal =>
      spareParts.fold(0, (sum, item) => sum + item.total);

  /// ما يدفعه العميل للضمان في المرحلة الثانية.
  int get customerTotal => laborAmount + sparePartsTotal;

  /// ما يصل لمحفظة الفني عند إدخال Completion OTP.
  int get helperPayout => commission.helperNetLabor + sparePartsTotal;
}
