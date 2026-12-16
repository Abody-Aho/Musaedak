/// التخصصات المدعومة في المرحلة الأولى (3 تخصصات متجانسة).
///
/// ملف Dart خالص (بدون Flutter) ليُستخدم داخل طبقة domain.
/// ربط الأيقونات يتم في طبقة العرض.
enum TradeCategory {
  solarEnergy(
    code: 'solar',
    labelAr: 'صيانة الطاقة الشمسية',
    shortLabelAr: 'طاقة شمسية',
    descriptionAr: 'ألواح، بطاريات، منظمات شحن وانفرترات',
    commonIssues: [
      'البطاريات لا تشحن',
      'الانفرتر يفصل باستمرار',
      'تنظيف وصيانة الألواح',
      'ضعف إنتاج الألواح',
      'تركيب منظم شحن جديد',
      'عطل آخر',
    ],
  ),
  electrical(
    code: 'electrical',
    labelAr: 'الكهرباء المنزلية',
    shortLabelAr: 'كهرباء',
    descriptionAr: 'تمديدات، قواطع، إنارة ومفاتيح',
    commonIssues: [
      'انقطاع الكهرباء عن غرفة',
      'القاطع يفصل باستمرار',
      'تركيب إنارة أو مراوح',
      'رائحة احتراق في الأفياش',
      'تمديد خط جديد',
      'عطل آخر',
    ],
  ),
  plumbing(
    code: 'plumbing',
    labelAr: 'السباكة',
    shortLabelAr: 'سباكة',
    descriptionAr: 'تسريبات، خزانات، مضخات وصرف صحي',
    commonIssues: [
      'تسريب مياه',
      'انسداد مجاري',
      'عطل في مضخة الماء (الدينمو)',
      'تركيب خلاط أو سخان',
      'تنظيف الخزان العلوي',
      'عطل آخر',
    ],
  );

  const TradeCategory({
    required this.code,
    required this.labelAr,
    required this.shortLabelAr,
    required this.descriptionAr,
    required this.commonIssues,
  });

  final String code;
  final String labelAr;
  final String shortLabelAr;
  final String descriptionAr;
  final List<String> commonIssues;

  static TradeCategory fromCode(String code) => TradeCategory.values.firstWhere(
        (t) => t.code == code,
        orElse: () => throw ArgumentError('Unknown trade code: $code'),
      );
}
