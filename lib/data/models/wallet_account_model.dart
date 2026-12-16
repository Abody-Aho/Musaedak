import '../../domain/entities/wallet_account.dart';

/// نموذج JSON لحساب المحفظة (للربط الفعلي مع Jaib API لاحقاً).
class WalletAccountModel extends WalletAccount {
  const WalletAccountModel({
    required super.id,
    required super.ownerName,
    required super.ownerType,
    required super.availableBalance,
    required super.escrowBalance,
  });

  factory WalletAccountModel.fromJson(Map<String, dynamic> json) =>
      WalletAccountModel(
        id: json['id'] as String,
        ownerName: json['owner_name'] as String,
        ownerType: WalletOwnerType.values.byName(json['owner_type'] as String),
        availableBalance: (json['available_balance'] as num).toInt(),
        escrowBalance: (json['escrow_balance'] as num).toInt(),
      );

  factory WalletAccountModel.fromEntity(WalletAccount e) => WalletAccountModel(
        id: e.id,
        ownerName: e.ownerName,
        ownerType: e.ownerType,
        availableBalance: e.availableBalance,
        escrowBalance: e.escrowBalance,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner_name': ownerName,
        'owner_type': ownerType.name,
        'available_balance': availableBalance,
        'escrow_balance': escrowBalance,
      };

  @override
  WalletAccountModel copyWith({int? availableBalance, int? escrowBalance}) =>
      WalletAccountModel(
        id: id,
        ownerName: ownerName,
        ownerType: ownerType,
        availableBalance: availableBalance ?? this.availableBalance,
        escrowBalance: escrowBalance ?? this.escrowBalance,
      );
}

class WalletTransactionModel extends WalletTransaction {
  const WalletTransactionModel({
    required super.id,
    required super.accountId,
    required super.type,
    required super.amount,
    required super.description,
    required super.createdAt,
    super.orderId,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) =>
      WalletTransactionModel(
        id: json['id'] as String,
        accountId: json['account_id'] as String,
        type: TransactionType.values.byName(json['type'] as String),
        amount: (json['amount'] as num).toInt(),
        description: json['description'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        orderId: json['order_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'account_id': accountId,
        'type': type.name,
        'amount': amount,
        'description': description,
        'created_at': createdAt.toIso8601String(),
        'order_id': orderId,
      };
}
