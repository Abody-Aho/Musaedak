import '../../core/constants/trade_categories.dart';
import '../entities/helper_profile.dart';

/// استرجاع الفنيين وترتيبهم واعتماد ملفاتهم.
abstract interface class HelperRepository {
  Future<List<HelperProfile>> getAllHelpers();

  Future<HelperProfile?> getHelperById(String helperId);

  /// الفنيون المتاحون في التخصص مرتبين بخوارزمية الترتيب (الأعلى أولاً).
  Future<List<RankedHelper>> getRankedHelpers({
    required TradeCategory trade,
    String? customerDistrict,
    int limit,
  });

  /// تسجيل فني جديد — يدخل مباشرة في فترة التجربة (أول 3 طلبات تحت المراقبة).
  Future<HelperProfile> submitApplication(HelperApplication application);

  /// تحديث الإحصاءات عند قبول طلب.
  Future<HelperProfile> recordAcceptedOrder(String helperId);

  /// تحديث الإحصاءات عند إغلاق طلب داخل التطبيق (يرفع نسبة الإغلاق والترتيب).
  /// يرقّي الفني إلى "مساعد موثوق" عند اجتياز فترة التجربة.
  Future<HelperProfile> recordClosedOrder(String helperId);

  /// إضافة تقييم العميل.
  Future<HelperProfile> addRating(String helperId, int stars);
}
