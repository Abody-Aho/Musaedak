import 'dart:math';

/// مدخلات خوارزمية الترتيب (مستقلة عن الكيانات لتبقى قابلة لإعادة الاستخدام والاختبار).
class RankingMetrics {
  const RankingMetrics({
    required this.acceptedOrders,
    required this.closedInAppOrders,
    required this.cancelledOrders,
    required this.leakageReports,
    required this.rating,
    required this.ratingsCount,
    required this.avgResponseMinutes,
    required this.isTrusted,
    required this.isOnProbation,
    this.isSameDistrict = false,
  });

  /// الطلبات التي قبلها الفني.
  final int acceptedOrders;

  /// الطلبات التي أُغلقت بالكامل داخل التطبيق (Completion OTP + دفع عبر الضمان).
  final int closedInAppOrders;

  final int cancelledOrders;

  /// بلاغات "تسرب" (دفع رسوم المعاينة ثم اختفاء الفاتورة = اتفاق خارج المنصة محتمل).
  final int leakageReports;

  final double rating;
  final int ratingsCount;
  final double avgResponseMinutes;
  final bool isTrusted;
  final bool isOnProbation;
  final bool isSameDistrict;
}

/// تفصيل الدرجة (يُعرض في واجهة العرض لشرح سبب الترتيب).
class RankingBreakdown {
  const RankingBreakdown({
    required this.closureScore,
    required this.ratingScore,
    required this.experienceScore,
    required this.responsivenessScore,
    required this.trustScore,
    required this.proximityBonus,
    required this.boostBonus,
    required this.penalty,
    required this.total,
    required this.closureRate,
    required this.isBoosted,
  });

  final double closureScore;
  final double ratingScore;
  final double experienceScore;
  final double responsivenessScore;
  final double trustScore;
  final double proximityBonus;
  final double boostBonus;
  final double penalty;

  /// الدرجة النهائية من 0 إلى 100.
  final double total;

  /// نسبة الإغلاق داخل التطبيق (0..1).
  final double closureRate;

  /// هل حصل الفني على "دفعة ترتيب" بسبب نسبة إغلاق عالية؟
  final bool isBoosted;
}

/// خوارزمية ترتيب الفنيين (Ranking Boost) لمنع التسرب خارج المنصة.
///
/// الفكرة: الفني الذي يُكمل طلباته **داخل التطبيق** يحصل على ظهور أعلى،
/// فيصبح إغلاق الطلب عبر "مساعدك" أربح له من الاتفاق الجانبي مع العميل.
///
/// الأوزان:
/// | العامل                         | الوزن |
/// |-------------------------------|------|
/// | نسبة الإغلاق داخل التطبيق       | 45%  |
/// | التقييم (متوسط بايزي)           | 25%  |
/// | الخبرة (عدد الطلبات المغلقة)     | 10%  |
/// | سرعة الاستجابة                  | 10%  |
/// | الموثوقية (شارة مساعد موثوق)     | 10%  |
///
/// + مكافأة إغلاق عالية (≥ 90%) و مكافأة القرب الجغرافي.
/// − عقوبات: بلاغات التسرب، الإلغاءات.
class RankingCalculator {
  const RankingCalculator();

  static const double wClosure = 0.45;
  static const double wRating = 0.25;
  static const double wExperience = 0.10;
  static const double wResponsiveness = 0.10;
  static const double wTrust = 0.10;

  /// عتبة "دفعة الترتيب".
  static const double boostThreshold = 0.90;
  static const double boostBonusValue = 0.06;
  static const double proximityBonusValue = 0.05;

  /// المتوسط المسبق للتقييم والثقة فيه (Bayesian average).
  static const double priorRating = 4.0;
  static const int priorWeight = 10;

  /// عدد الطلبات الذي يعتبر عنده الفني "خبيراً كاملاً".
  static const int experienceSaturation = 200;

  /// زمن الاستجابة الأقصى المقبول (نافذة قبول الطلب).
  static const double maxResponseMinutes = 5;

  static const double leakagePenaltyPerReport = 0.08;
  static const double maxLeakagePenalty = 0.40;
  static const double cancellationPenaltyWeight = 0.15;

  /// نسبة الإغلاق للفني الجديد (بدون سجل) – محايدة كي لا يُدفن الجدد.
  static const double newcomerClosureRate = 0.75;

  RankingBreakdown calculate(RankingMetrics m) {
    final closureRate = m.acceptedOrders == 0
        ? newcomerClosureRate
        : (m.closedInAppOrders / m.acceptedOrders).clamp(0.0, 1.0);

    final bayesianRating =
        (priorRating * priorWeight + m.rating * m.ratingsCount) /
            (priorWeight + m.ratingsCount);
    final ratingNorm = ((bayesianRating - 1) / 4).clamp(0.0, 1.0);

    final experienceNorm =
        (log(1 + m.closedInAppOrders) / log(1 + experienceSaturation))
            .clamp(0.0, 1.0);

    final responsivenessNorm =
        (1 - (m.avgResponseMinutes / maxResponseMinutes)).clamp(0.0, 1.0);

    final trustNorm = m.isTrusted ? 1.0 : (m.isOnProbation ? 0.4 : 0.6);

    final closureScore = closureRate * wClosure;
    final ratingScore = ratingNorm * wRating;
    final experienceScore = experienceNorm * wExperience;
    final responsivenessScore = responsivenessNorm * wResponsiveness;
    final trustScore = trustNorm * wTrust;

    final isBoosted = m.acceptedOrders >= 5 && closureRate >= boostThreshold;
    final boostBonus = isBoosted ? boostBonusValue : 0.0;
    final proximityBonus = m.isSameDistrict ? proximityBonusValue : 0.0;

    final cancellationRate = m.acceptedOrders == 0
        ? 0.0
        : (m.cancelledOrders / m.acceptedOrders).clamp(0.0, 1.0);
    final leakagePenalty =
        min(m.leakageReports * leakagePenaltyPerReport, maxLeakagePenalty);
    final penalty = leakagePenalty + cancellationRate * cancellationPenaltyWeight;

    final raw = closureScore +
        ratingScore +
        experienceScore +
        responsivenessScore +
        trustScore +
        boostBonus +
        proximityBonus -
        penalty;

    return RankingBreakdown(
      closureScore: closureScore,
      ratingScore: ratingScore,
      experienceScore: experienceScore,
      responsivenessScore: responsivenessScore,
      trustScore: trustScore,
      proximityBonus: proximityBonus,
      boostBonus: boostBonus,
      penalty: penalty,
      total: (raw * 100).clamp(0.0, 100.0),
      closureRate: closureRate,
      isBoosted: isBoosted,
    );
  }
}
