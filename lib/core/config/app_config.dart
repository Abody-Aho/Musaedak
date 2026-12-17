/// إعدادات التشغيل للتبديل بين وضع العرض التجريبي والربط الفعلي مع محفظة "جيب".
abstract final class AppConfig {
  /// عند `true` يُستخدم `PaymentGatewayImpl` فوق `MockJaibEscrowDataSource`.
  /// عند `false` يُستخدم `JaibApiPaymentImpl` للربط الحقيقي مع Jaib Mini-App API
  /// دون أي تعديل في طبقة الأعمال أو الواجهات.
  static const bool isDemoMode = true;

  /// عنوان بوابة جيب المستقبلي عند التفعيل الإنتاجي.
  static const String jaibApiBaseUrl = 'https://api.jaib.ye/miniapp/v1';
}
