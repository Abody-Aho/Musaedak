/// نوع مالك الحساب داخل نظام المحاكاة.
enum WalletOwnerType { customer, helper, jaibPlatform, alphaOnePlatform, emergencyFund }

/// حساب محفظة "جيب": الرصيد المتاح + الرصيد المعلق في الضمان (Escrow).
class WalletAccount {
  const WalletAccount({
    required this.id,
    required this.ownerName,
    required this.ownerType,
    required this.availableBalance,
    required this.escrowBalance,
  });

  final String id;
  final String ownerName;
  final WalletOwnerType ownerType;

  /// الرصيد المتاح للصرف.
  final int availableBalance;

  /// الرصيد المحجوز في الضمان لصالح طلبات جارية.
  final int escrowBalance;

  int get totalBalance => availableBalance + escrowBalance;

  bool canAfford(int amount) => availableBalance >= amount;

  WalletAccount copyWith({int? availableBalance, int? escrowBalance}) =>
      WalletAccount(
        id: id,
        ownerName: ownerName,
        ownerType: ownerType,
        availableBalance: availableBalance ?? this.availableBalance,
        escrowBalance: escrowBalance ?? this.escrowBalance,
      );
}

/// أنواع الحركات المالية في المحاكاة.
enum TransactionType {
  inspectionEscrowHold('حجز رسوم المعاينة في الضمان'),
  inspectionFeeRelease('تحرير رسوم المعاينة للفني'),
  escrowRefund('استرجاع مبلغ من الضمان'),
  invoiceEscrowHold('حجز فاتورة التنفيذ في الضمان'),
  laborPayout('صافي أجرة اليد'),
  sparePartsPayout('قيمة قطع الغيار'),
  jaibCommission('عمولة جيب'),
  alphaOneCommission('عمولة AlphaOne'),
  emergencyFundContribution('صندوق الطوارئ وتسوية النزاعات');

  const TransactionType(this.labelAr);
  final String labelAr;
}

/// حركة مالية مسجّلة على حساب ما.
class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
    this.orderId,
  });

  final String id;
  final String accountId;
  final TransactionType type;

  /// موجب = إيداع، سالب = خصم.
  final int amount;
  final String description;
  final DateTime createdAt;
  final String? orderId;

  bool get isCredit => amount > 0;
}

/// لقطة لدفتر المنصة (لشاشة العرض: أين ذهبت كل ريال؟).
class PlatformLedger {
  const PlatformLedger({
    required this.jaibRevenue,
    required this.alphaOneRevenue,
    required this.emergencyFund,
    required this.totalEscrowHeld,
  });

  final int jaibRevenue;
  final int alphaOneRevenue;
  final int emergencyFund;
  final int totalEscrowHeld;
}
