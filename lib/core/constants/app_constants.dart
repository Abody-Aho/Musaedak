/// الثوابت التجارية والتشغيلية لخدمة "مساعدك".
///
/// كل القيم المالية بالريال اليمني كأعداد صحيحة (int) لتجنب أخطاء الفاصلة العائمة.
abstract final class AppConstants {
  // ───────────────────────── الهوية ─────────────────────────
  static const String appName = 'مساعدك';
  static const String appNameEn = 'Musaedak';
  static const String teamName = 'AlphaOne';
  static const String hostWalletName = 'جيب';
  static const String hostWalletNameEn = 'Jaib';
  static const String tagline = 'خبيرك يوصلك، وتدفع من جيب';
  static const String demoBadgeText = 'نسخة عرض تجريبية - AlphaOne';
  static const String trustedBadgeText = 'مساعد موثوق';

  // ───────────────────────── العملة ─────────────────────────
  static const String currency = 'ريال يمني';
  static const String currencyShort = 'ر.ي';

  // ───────────────────────── العميل الافتراضي (للعرض) ─────────────────────────
  static const String demoCustomerId = 'cust-001';
  static const String demoCustomerName = 'عبدالولي';
  static const String demoCustomerPhone = '777123456';
  static const int initialCustomerBalance = 150000;

  // ───────────────────────── الضمان والدفع ─────────────────────────
  /// رسوم المعاينة الثابتة (المرحلة الأولى) تُحجز في الضمان.
  static const int inspectionFee = 2500;

  /// نسبة عمولة المنصة الإجمالية على **أجرة اليد فقط**.
  static const double platformCommissionRate = 0.10;

  /// نسبة صندوق الطوارئ وتسوية النزاعات (من أجرة اليد)،
  /// تُستقطع من داخل الـ 10% وليست إضافة عليها.
  static const double emergencyFundRate = 0.02;

  /// حصة جيب من صافي العمولة (بعد استقطاع صندوق الطوارئ).
  static const double jaibCommissionShare = 0.65;

  /// حصة AlphaOne من صافي العمولة (بعد استقطاع صندوق الطوارئ).
  static const double alphaOneCommissionShare = 0.35;

  /// قطع الغيار معفاة تماماً من العمولة.
  static const double sparePartsCommissionRate = 0.0;

  /// رسوم المعاينة تذهب كاملة للفني (بدون عمولة).
  static const double inspectionFeeCommissionRate = 0.0;

  // ───────────────────────── دورة حياة الطلب ─────────────────────────
  static const Duration warrantyDuration = Duration(days: 7);
  static const int warrantyDays = 7;
  static const Duration helperAcceptanceWindow = Duration(minutes: 5);
  static const int otpLength = 4;
  static const int maxOtpAttempts = 5;

  // ───────────────────────── الفنيون ─────────────────────────
  /// عدد الطلبات الأولى تحت المراقبة لأي فني جديد.
  static const int probationOrdersCount = 3;
  static const int minMatchedHelpers = 3;
  static const int maxMatchedHelpers = 5;

  /// المديريات/الأحياء المدعومة في صنعاء (المرحلة الأولى).
  static const List<String> sanaaDistricts = [
    'السبعين',
    'حدة',
    'التحرير',
    'الستين',
    'مذبح',
  ];

  /// مصادر التزكية المهنية المعتمدة في نموذج التسجيل.
  static const List<String> endorsementSources = [
    'تزكية مركز الطاقة الحديث',
    'نقابة الفنيين اليمنيين',
    'المعهد التقني الصناعي - صنعاء',
    'جمعية السباكين بأمانة العاصمة',
    'تزكية عاقل الحارة',
    'شهادة خبرة من مقاول معتمد',
  ];
}
