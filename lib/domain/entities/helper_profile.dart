import '../../core/constants/app_constants.dart';
import '../../core/constants/trade_categories.dart';
import '../../core/utils/ranking_calculator.dart';

/// حالة اعتماد الفني على المنصة.
enum HelperVerificationStatus {
  pendingReview('قيد المراجعة'),
  probation('فترة التجربة'),
  trusted('مساعد موثوق'),
  suspended('موقوف');

  const HelperVerificationStatus(this.labelAr);
  final String labelAr;
}

/// التزكية المهنية (مصدر الثقة خارج المنصة).
class ProfessionalEndorsement {
  const ProfessionalEndorsement({
    required this.source,
    this.endorserName,
    this.details,
  });

  /// مثال: "تزكية مركز الطاقة الحديث" / "نقابة الفنيين اليمنيين".
  final String source;
  final String? endorserName;
  final String? details;
}

/// ملف الفني (المساعد).
class HelperProfile {
  const HelperProfile({
    required this.id,
    required this.fullName,
    required this.trade,
    required this.district,
    required this.phoneNumber,
    required this.endorsement,
    required this.status,
    required this.rating,
    required this.ratingsCount,
    required this.acceptedOrders,
    required this.closedInAppOrders,
    required this.cancelledOrders,
    required this.leakageReports,
    required this.avgResponseMinutes,
    required this.yearsOfExperience,
    required this.joinedAt,
    this.nationalIdNumber,
    this.completedProbationOrders = 0,
    this.portfolioImages = const [],
    this.bio,
    this.isAvailable = true,
  });

  final String id;
  final String fullName;
  final TradeCategory trade;

  /// المديرية/الحي في صنعاء.
  final String district;

  /// رقم الهاتف الحقيقي — لا يُعرض للعميل إلا عبر [maskedPhone]
  /// حتى يتم حجز رسوم المعاينة في الضمان.
  final String phoneNumber;

  final String? nationalIdNumber;
  final ProfessionalEndorsement endorsement;
  final HelperVerificationStatus status;
  final double rating;
  final int ratingsCount;
  final int acceptedOrders;
  final int closedInAppOrders;
  final int cancelledOrders;
  final int leakageReports;
  final double avgResponseMinutes;
  final int yearsOfExperience;
  final DateTime joinedAt;
  final int completedProbationOrders;
  final List<String> portfolioImages;
  final String? bio;
  final bool isAvailable;

  bool get isTrusted => status == HelperVerificationStatus.trusted;
  bool get isOnProbation => status == HelperVerificationStatus.probation;

  int get remainingProbationOrders => isOnProbation
      ? (AppConstants.probationOrdersCount - completedProbationOrders)
          .clamp(0, AppConstants.probationOrdersCount)
      : 0;

  /// نسبة الإغلاق داخل التطبيق (0..1).
  double get inAppClosureRate =>
      acceptedOrders == 0 ? 0 : closedInAppOrders / acceptedOrders;

  /// 771234567 → "77*******"
  String get maskedPhone => phoneNumber.length <= 2
      ? phoneNumber
      : phoneNumber.substring(0, 2) + '*' * (phoneNumber.length - 2);

  RankingMetrics toRankingMetrics({String? customerDistrict}) => RankingMetrics(
        acceptedOrders: acceptedOrders,
        closedInAppOrders: closedInAppOrders,
        cancelledOrders: cancelledOrders,
        leakageReports: leakageReports,
        rating: rating,
        ratingsCount: ratingsCount,
        avgResponseMinutes: avgResponseMinutes,
        isTrusted: isTrusted,
        isOnProbation: isOnProbation,
        isSameDistrict: customerDistrict != null && customerDistrict == district,
      );

  HelperProfile copyWith({
    HelperVerificationStatus? status,
    double? rating,
    int? ratingsCount,
    int? acceptedOrders,
    int? closedInAppOrders,
    int? cancelledOrders,
    int? leakageReports,
    int? completedProbationOrders,
    bool? isAvailable,
  }) =>
      HelperProfile(
        id: id,
        fullName: fullName,
        trade: trade,
        district: district,
        phoneNumber: phoneNumber,
        nationalIdNumber: nationalIdNumber,
        endorsement: endorsement,
        status: status ?? this.status,
        rating: rating ?? this.rating,
        ratingsCount: ratingsCount ?? this.ratingsCount,
        acceptedOrders: acceptedOrders ?? this.acceptedOrders,
        closedInAppOrders: closedInAppOrders ?? this.closedInAppOrders,
        cancelledOrders: cancelledOrders ?? this.cancelledOrders,
        leakageReports: leakageReports ?? this.leakageReports,
        avgResponseMinutes: avgResponseMinutes,
        yearsOfExperience: yearsOfExperience,
        joinedAt: joinedAt,
        completedProbationOrders:
            completedProbationOrders ?? this.completedProbationOrders,
        portfolioImages: portfolioImages,
        bio: bio,
        isAvailable: isAvailable ?? this.isAvailable,
      );
}

/// فني مرتّب بالخوارزمية مع تفصيل الدرجة.
class RankedHelper {
  const RankedHelper({
    required this.helper,
    required this.rank,
    required this.breakdown,
  });

  final HelperProfile helper;
  final int rank;
  final RankingBreakdown breakdown;

  double get score => breakdown.total;
  bool get isBoosted => breakdown.isBoosted;
}

/// طلب انضمام فني جديد (Helper Onboarding).
class HelperApplication {
  const HelperApplication({
    required this.fullName,
    required this.trade,
    required this.district,
    required this.phoneNumber,
    required this.nationalIdNumber,
    required this.endorsementSource,
    required this.portfolioImagePaths,
    this.endorsementDetails,
    this.yearsOfExperience = 0,
    this.bio,
  });

  final String fullName;
  final TradeCategory trade;
  final String district;
  final String phoneNumber;
  final String nationalIdNumber;
  final String endorsementSource;
  final String? endorsementDetails;
  final List<String> portfolioImagePaths;
  final int yearsOfExperience;
  final String? bio;
}
