import '../../core/constants/trade_categories.dart';
import '../../domain/entities/helper_profile.dart';

/// نموذج JSON لملف الفني.
class HelperProfileModel extends HelperProfile {
  const HelperProfileModel({
    required super.id,
    required super.fullName,
    required super.trade,
    required super.district,
    required super.phoneNumber,
    required super.endorsement,
    required super.status,
    required super.rating,
    required super.ratingsCount,
    required super.acceptedOrders,
    required super.closedInAppOrders,
    required super.cancelledOrders,
    required super.leakageReports,
    required super.avgResponseMinutes,
    required super.yearsOfExperience,
    required super.joinedAt,
    super.nationalIdNumber,
    super.completedProbationOrders,
    super.portfolioImages,
    super.bio,
    super.isAvailable,
  });

  factory HelperProfileModel.fromJson(Map<String, dynamic> json) {
    final endorsement = json['endorsement'] as Map<String, dynamic>;
    return HelperProfileModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      trade: TradeCategory.fromCode(json['trade'] as String),
      district: json['district'] as String,
      phoneNumber: json['phone'] as String,
      nationalIdNumber: json['national_id'] as String?,
      endorsement: ProfessionalEndorsement(
        source: endorsement['source'] as String,
        endorserName: endorsement['endorser_name'] as String?,
        details: endorsement['details'] as String?,
      ),
      status: HelperVerificationStatus.values.byName(json['status'] as String),
      rating: (json['rating'] as num).toDouble(),
      ratingsCount: (json['ratings_count'] as num).toInt(),
      acceptedOrders: (json['accepted_orders'] as num).toInt(),
      closedInAppOrders: (json['closed_in_app_orders'] as num).toInt(),
      cancelledOrders: (json['cancelled_orders'] as num?)?.toInt() ?? 0,
      leakageReports: (json['leakage_reports'] as num?)?.toInt() ?? 0,
      avgResponseMinutes: (json['avg_response_minutes'] as num).toDouble(),
      yearsOfExperience: (json['years_of_experience'] as num).toInt(),
      joinedAt: DateTime.parse(json['joined_at'] as String),
      completedProbationOrders:
          (json['completed_probation_orders'] as num?)?.toInt() ?? 0,
      portfolioImages:
          (json['portfolio_images'] as List<dynamic>? ?? const []).cast<String>(),
      bio: json['bio'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }

  factory HelperProfileModel.fromEntity(HelperProfile e) => HelperProfileModel(
        id: e.id,
        fullName: e.fullName,
        trade: e.trade,
        district: e.district,
        phoneNumber: e.phoneNumber,
        nationalIdNumber: e.nationalIdNumber,
        endorsement: e.endorsement,
        status: e.status,
        rating: e.rating,
        ratingsCount: e.ratingsCount,
        acceptedOrders: e.acceptedOrders,
        closedInAppOrders: e.closedInAppOrders,
        cancelledOrders: e.cancelledOrders,
        leakageReports: e.leakageReports,
        avgResponseMinutes: e.avgResponseMinutes,
        yearsOfExperience: e.yearsOfExperience,
        joinedAt: e.joinedAt,
        completedProbationOrders: e.completedProbationOrders,
        portfolioImages: e.portfolioImages,
        bio: e.bio,
        isAvailable: e.isAvailable,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'trade': trade.code,
        'district': district,
        'phone': phoneNumber,
        'national_id': nationalIdNumber,
        'endorsement': {
          'source': endorsement.source,
          'endorser_name': endorsement.endorserName,
          'details': endorsement.details,
        },
        'status': status.name,
        'rating': rating,
        'ratings_count': ratingsCount,
        'accepted_orders': acceptedOrders,
        'closed_in_app_orders': closedInAppOrders,
        'cancelled_orders': cancelledOrders,
        'leakage_reports': leakageReports,
        'avg_response_minutes': avgResponseMinutes,
        'years_of_experience': yearsOfExperience,
        'joined_at': joinedAt.toIso8601String(),
        'completed_probation_orders': completedProbationOrders,
        'portfolio_images': portfolioImages,
        'bio': bio,
        'is_available': isAvailable,
      };
}
