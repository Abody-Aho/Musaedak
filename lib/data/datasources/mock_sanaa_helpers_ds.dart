import '../models/helper_profile_model.dart';

/// بيانات واقعية لـ 15 فنياً في صنعاء (5 لكل تخصص، موزعين على:
/// السبعين، حدة، التحرير، الستين، مذبح) مع تزكياتهم المهنية وتقييماتهم.
///
/// البيانات مخزّنة بصيغة JSON لمحاكاة استجابة API حقيقية.
/// الأسماء والأرقام وهمية لأغراض العرض فقط.
class MockSanaaHelpersDataSource {
  MockSanaaHelpersDataSource({
    this.latency = const Duration(milliseconds: 400),
  }) {
    for (final json in _seed) {
      _store[json['id'] as String] = Map<String, dynamic>.from(json);
    }
  }

  final Duration latency;
  final Map<String, Map<String, dynamic>> _store = {};
  int _newHelperCounter = 100;

  Future<void> _simulateNetwork() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  Future<List<HelperProfileModel>> fetchAll() async {
    await _simulateNetwork();
    return _store.values.map(HelperProfileModel.fromJson).toList();
  }

  Future<HelperProfileModel?> fetchById(String id) async {
    final json = _store[id];
    return json == null ? null : HelperProfileModel.fromJson(json);
  }

  Future<HelperProfileModel> upsert(HelperProfileModel model) async {
    _store[model.id] = model.toJson();
    return model;
  }

  String nextHelperId() => 'hlp-${++_newHelperCounter}';

  /// إعادة بيانات الفنيين لحالتها الأولية.
  void reset() {
    _store.clear();
    _newHelperCounter = 100;
    for (final json in _seed) {
      _store[json['id'] as String] = Map<String, dynamic>.from(json);
    }
  }

  static const List<Map<String, dynamic>> _seed = [
    // ═══════════════════ صيانة الطاقة الشمسية ═══════════════════
    {
      'id': 'hlp-001',
      'full_name': 'م. فهد عبدالله الحمادي',
      'trade': 'solar',
      'district': 'السبعين',
      'phone': '771234501',
      'national_id': '01010234567',
      'endorsement': {
        'source': 'تزكية مركز الطاقة الحديث',
        'endorser_name': 'م. خالد الصبري - مدير الصيانة',
        'details': 'فني معتمد لتركيب وصيانة أنظمة 5-10 كيلو وات',
      },
      'status': 'trusted',
      'rating': 4.9,
      'ratings_count': 212,
      'accepted_orders': 196,
      'closed_in_app_orders': 188,
      'cancelled_orders': 2,
      'leakage_reports': 0,
      'avg_response_minutes': 1.4,
      'years_of_experience': 9,
      'joined_at': '2025-02-11T09:00:00.000',
      'portfolio_images': ['solar_roof_01', 'inverter_setup_02'],
      'bio': 'متخصص في الانفرترات الهجينة وبطاريات الليثيوم.',
    },
    {
      'id': 'hlp-002',
      'full_name': 'صادق محمد الأهدل',
      'trade': 'solar',
      'district': 'حدة',
      'phone': '733456702',
      'national_id': '01010998812',
      'endorsement': {
        'source': 'نقابة الفنيين اليمنيين',
        'endorser_name': 'فرع أمانة العاصمة',
      },
      'status': 'trusted',
      'rating': 4.7,
      'ratings_count': 138,
      'accepted_orders': 150,
      'closed_in_app_orders': 129,
      'cancelled_orders': 6,
      'leakage_reports': 1,
      'avg_response_minutes': 2.6,
      'years_of_experience': 7,
      'joined_at': '2025-04-03T09:00:00.000',
      'portfolio_images': ['panels_cleaning_01'],
      'bio': 'صيانة منظمات الشحن وتنظيف الألواح.',
    },
    {
      'id': 'hlp-003',
      'full_name': 'عبدالرحمن علي الوصابي',
      'trade': 'solar',
      'district': 'التحرير',
      'phone': '774561203',
      'national_id': '01010554321',
      'endorsement': {
        'source': 'تزكية مركز الطاقة الحديث',
        'endorser_name': 'قسم الدعم الفني',
      },
      'status': 'trusted',
      'rating': 4.8,
      'ratings_count': 97,
      'accepted_orders': 104,
      'closed_in_app_orders': 99,
      'cancelled_orders': 1,
      'leakage_reports': 0,
      'avg_response_minutes': 2.0,
      'years_of_experience': 6,
      'joined_at': '2025-06-20T09:00:00.000',
      'portfolio_images': ['battery_bank_01', 'solar_roof_03'],
      'bio': 'فحص البطاريات وتوزيع الأحمال.',
    },
    {
      'id': 'hlp-004',
      'full_name': 'ماجد يحيى العنسي',
      'trade': 'solar',
      'district': 'الستين',
      'phone': '711239804',
      'national_id': '01011122334',
      'endorsement': {
        'source': 'المعهد التقني الصناعي - صنعاء',
        'details': 'دبلوم الطاقة المتجددة',
      },
      'status': 'trusted',
      'rating': 4.6,
      'ratings_count': 74,
      'accepted_orders': 92,
      'closed_in_app_orders': 70,
      'cancelled_orders': 5,
      'leakage_reports': 3,
      'avg_response_minutes': 3.1,
      'years_of_experience': 5,
      'joined_at': '2025-07-14T09:00:00.000',
      'portfolio_images': ['inverter_repair_04'],
    },
    {
      'id': 'hlp-005',
      'full_name': 'بشير أحمد المطري',
      'trade': 'solar',
      'district': 'مذبح',
      'phone': '770984105',
      'national_id': '01012233445',
      'endorsement': {
        'source': 'تزكية مركز الطاقة الحديث',
        'details': 'متدرب سابق - برنامج الفنيين الجدد 2026',
      },
      'status': 'probation',
      'rating': 4.6,
      'ratings_count': 2,
      'accepted_orders': 2,
      'closed_in_app_orders': 2,
      'cancelled_orders': 0,
      'leakage_reports': 0,
      'avg_response_minutes': 1.8,
      'years_of_experience': 2,
      'joined_at': '2026-11-28T09:00:00.000',
      'completed_probation_orders': 2,
      'portfolio_images': ['solar_small_01'],
      'bio': 'فني جديد تحت المراقبة - تبقّى طلب واحد لإنهاء فترة التجربة.',
    },

    // ═══════════════════ الكهرباء المنزلية ═══════════════════
    {
      'id': 'hlp-006',
      'full_name': 'هشام صالح الريمي',
      'trade': 'electrical',
      'district': 'حدة',
      'phone': '772345606',
      'national_id': '01013344556',
      'endorsement': {
        'source': 'نقابة الفنيين اليمنيين',
        'endorser_name': 'فرع أمانة العاصمة',
        'details': 'كهربائي درجة أولى',
      },
      'status': 'trusted',
      'rating': 4.9,
      'ratings_count': 241,
      'accepted_orders': 230,
      'closed_in_app_orders': 221,
      'cancelled_orders': 3,
      'leakage_reports': 0,
      'avg_response_minutes': 1.2,
      'years_of_experience': 12,
      'joined_at': '2025-01-08T09:00:00.000',
      'portfolio_images': ['panel_board_01', 'wiring_02'],
      'bio': 'لوحات توزيع، قواطع، وتأسيس شقق كاملة.',
    },
    {
      'id': 'hlp-007',
      'full_name': 'نبيل عبده الشرعبي',
      'trade': 'electrical',
      'district': 'السبعين',
      'phone': '735678907',
      'national_id': '01014455667',
      'endorsement': {
        'source': 'المعهد التقني الصناعي - صنعاء',
        'details': 'دبلوم كهرباء عامة',
      },
      'status': 'trusted',
      'rating': 4.6,
      'ratings_count': 119,
      'accepted_orders': 128,
      'closed_in_app_orders': 112,
      'cancelled_orders': 4,
      'leakage_reports': 1,
      'avg_response_minutes': 2.4,
      'years_of_experience': 8,
      'joined_at': '2025-03-17T09:00:00.000',
      'portfolio_images': ['lighting_01'],
    },
    {
      'id': 'hlp-008',
      'full_name': 'وليد قاسم الذماري',
      'trade': 'electrical',
      'district': 'التحرير',
      'phone': '777890108',
      'national_id': '01015566778',
      'endorsement': {
        'source': 'شهادة خبرة من مقاول معتمد',
        'endorser_name': 'مؤسسة البناء الحديث للمقاولات',
      },
      'status': 'trusted',
      'rating': 4.7,
      'ratings_count': 88,
      'accepted_orders': 110,
      'closed_in_app_orders': 74,
      'cancelled_orders': 9,
      'leakage_reports': 4,
      'avg_response_minutes': 2.9,
      'years_of_experience': 10,
      'joined_at': '2025-05-02T09:00:00.000',
      'portfolio_images': ['wiring_03'],
      'bio': 'تقييم مرتفع لكن نسبة إغلاق منخفضة داخل التطبيق.',
    },
    {
      'id': 'hlp-009',
      'full_name': 'أكرم ناجي السنحاني',
      'trade': 'electrical',
      'district': 'الستين',
      'phone': '713456209',
      'national_id': '01016677889',
      'endorsement': {
        'source': 'نقابة الفنيين اليمنيين',
        'endorser_name': 'فرع أمانة العاصمة',
      },
      'status': 'trusted',
      'rating': 4.8,
      'ratings_count': 156,
      'accepted_orders': 160,
      'closed_in_app_orders': 151,
      'cancelled_orders': 2,
      'leakage_reports': 0,
      'avg_response_minutes': 1.7,
      'years_of_experience': 9,
      'joined_at': '2025-02-25T09:00:00.000',
      'portfolio_images': ['fans_install_01', 'panel_board_02'],
    },
    {
      'id': 'hlp-010',
      'full_name': 'عمر فيصل الحداء',
      'trade': 'electrical',
      'district': 'مذبح',
      'phone': '771122310',
      'national_id': '01017788990',
      'endorsement': {
        'source': 'تزكية عاقل الحارة',
        'endorser_name': 'الشيخ عبدالسلام المؤيد - حارة مذبح',
      },
      'status': 'probation',
      'rating': 0,
      'ratings_count': 0,
      'accepted_orders': 0,
      'closed_in_app_orders': 0,
      'cancelled_orders': 0,
      'leakage_reports': 0,
      'avg_response_minutes': 2.0,
      'years_of_experience': 4,
      'joined_at': '2026-12-10T09:00:00.000',
      'completed_probation_orders': 0,
      'portfolio_images': ['wiring_04'],
      'bio': 'انضم حديثاً - أول 3 طلبات تحت المراقبة.',
    },

    // ═══════════════════ السباكة ═══════════════════
    {
      'id': 'hlp-011',
      'full_name': 'جمال حسن الآنسي',
      'trade': 'plumbing',
      'district': 'السبعين',
      'phone': '774455611',
      'national_id': '01018899001',
      'endorsement': {
        'source': 'جمعية السباكين بأمانة العاصمة',
        'details': 'عضو منذ 2018',
      },
      'status': 'trusted',
      'rating': 4.8,
      'ratings_count': 176,
      'accepted_orders': 182,
      'closed_in_app_orders': 170,
      'cancelled_orders': 3,
      'leakage_reports': 0,
      'avg_response_minutes': 1.9,
      'years_of_experience': 11,
      'joined_at': '2025-01-21T09:00:00.000',
      'portfolio_images': ['pump_install_01', 'bathroom_02'],
      'bio': 'مضخات المياه (الدينمو) وتمديدات الحمامات.',
    },
    {
      'id': 'hlp-012',
      'full_name': 'مراد سعيد الخولاني',
      'trade': 'plumbing',
      'district': 'حدة',
      'phone': '736677812',
      'national_id': '01019900112',
      'endorsement': {
        'source': 'نقابة الفنيين اليمنيين',
        'endorser_name': 'فرع أمانة العاصمة',
      },
      'status': 'trusted',
      'rating': 4.9,
      'ratings_count': 203,
      'accepted_orders': 205,
      'closed_in_app_orders': 197,
      'cancelled_orders': 1,
      'leakage_reports': 0,
      'avg_response_minutes': 1.3,
      'years_of_experience': 13,
      'joined_at': '2025-01-05T09:00:00.000',
      'portfolio_images': ['leak_fix_01', 'heater_02'],
      'bio': 'كشف التسريبات وتركيب السخانات والخلاطات.',
    },
    {
      'id': 'hlp-013',
      'full_name': 'ياسر عبدالكريم البعداني',
      'trade': 'plumbing',
      'district': 'التحرير',
      'phone': '778899013',
      'national_id': '01020011223',
      'endorsement': {
        'source': 'شهادة خبرة من مقاول معتمد',
        'endorser_name': 'شركة الإعمار للمقاولات',
      },
      'status': 'trusted',
      'rating': 4.3,
      'ratings_count': 64,
      'accepted_orders': 80,
      'closed_in_app_orders': 61,
      'cancelled_orders': 7,
      'leakage_reports': 2,
      'avg_response_minutes': 3.6,
      'years_of_experience': 6,
      'joined_at': '2025-08-09T09:00:00.000',
      'portfolio_images': ['drain_01'],
    },
    {
      'id': 'hlp-014',
      'full_name': 'رشاد محمد الحيمي',
      'trade': 'plumbing',
      'district': 'الستين',
      'phone': '712233414',
      'national_id': '01021122334',
      'endorsement': {
        'source': 'جمعية السباكين بأمانة العاصمة',
      },
      'status': 'trusted',
      'rating': 4.6,
      'ratings_count': 91,
      'accepted_orders': 98,
      'closed_in_app_orders': 90,
      'cancelled_orders': 2,
      'leakage_reports': 0,
      'avg_response_minutes': 2.2,
      'years_of_experience': 7,
      'joined_at': '2025-06-01T09:00:00.000',
      'portfolio_images': ['tank_cleaning_01'],
      'bio': 'تنظيف وعزل الخزانات العلوية.',
    },
    {
      'id': 'hlp-015',
      'full_name': 'طه إبراهيم الشامي',
      'trade': 'plumbing',
      'district': 'مذبح',
      'phone': '770011215',
      'national_id': '01022233445',
      'endorsement': {
        'source': 'تزكية عاقل الحارة',
        'endorser_name': 'الأستاذ محمد الكبسي - حارة مذبح',
      },
      'status': 'probation',
      'rating': 4.5,
      'ratings_count': 1,
      'accepted_orders': 1,
      'closed_in_app_orders': 1,
      'cancelled_orders': 0,
      'leakage_reports': 0,
      'avg_response_minutes': 2.5,
      'years_of_experience': 3,
      'joined_at': '2026-12-01T09:00:00.000',
      'completed_probation_orders': 1,
      'portfolio_images': ['leak_fix_03'],
      'bio': 'فني جديد تحت المراقبة.',
    },
  ];
}
