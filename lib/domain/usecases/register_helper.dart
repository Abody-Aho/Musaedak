import '../../core/constants/app_constants.dart';
import '../entities/helper_profile.dart';
import '../exceptions/musaedak_exception.dart';
import '../repositories/helper_repo.dart';

/// تسجيل وانضمام فني جديد.
///
/// يدخل الفني "فترة التجربة": أول 3 طلبات تحت المراقبة، وبعد إغلاقها
/// داخل التطبيق بنجاح يُرقّى تلقائياً إلى "مساعد موثوق".
class RegisterHelper {
  const RegisterHelper(this._helperRepo);

  final HelperRepository _helperRepo;

  static final RegExp _yemeniMobile = RegExp(r'^7[0137]\d{7}$');
  static final RegExp _nationalId = RegExp(r'^\d{8,12}$');

  Future<HelperProfile> call(HelperApplication app) async {
    final errors = validate(app);
    if (errors.isNotEmpty) {
      throw MusaedakException(MusaedakErrorCode.validation, errors.first);
    }
    return _helperRepo.submitApplication(app);
  }

  /// تحقق قابل للاستخدام من الواجهة لعرض الأخطاء قبل الإرسال.
  static List<String> validate(HelperApplication app) {
    final errors = <String>[];
    if (app.fullName.trim().split(RegExp(r'\s+')).length < 3) {
      errors.add('يرجى إدخال الاسم الثلاثي على الأقل');
    }
    if (!AppConstants.sanaaDistricts.contains(app.district)) {
      errors.add('يرجى اختيار المديرية في صنعاء');
    }
    if (!_yemeniMobile.hasMatch(app.phoneNumber.trim())) {
      errors.add('رقم الجوال غير صحيح (مثال: 77XXXXXXX)');
    }
    if (!_nationalId.hasMatch(app.nationalIdNumber.trim())) {
      errors.add('رقم البطاقة الشخصية غير صحيح');
    }
    if (app.endorsementSource.trim().isEmpty) {
      errors.add('التزكية المهنية مطلوبة');
    }
    if (app.portfolioImagePaths.isEmpty) {
      errors.add('يرجى رفع صورة واحدة على الأقل من أعمالك السابقة');
    }
    return errors;
  }
}
