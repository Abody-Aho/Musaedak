import 'package:flutter/material.dart';

/// لوحة الألوان المستخرجة من لقطات شاشة محفظة "جيب" (الوضع الداكن)
/// مع ألوان دلالية إضافية خاصة بخدمة "مساعدك".
///
/// ملاحظات التحليل:
/// - الخلفية: رمادي فحمي شبه أسود (#1C1C1E) وليست سوداء نقية.
/// - البطاقات/مربعات الخدمات: رمادي أفتح بدرجة واحدة (#2A2A2D) بدون حدود وبدون ظلال تقريباً.
/// - الأحمر هو اللون الوحيد المشبع: بطاقة الحساب، زر "استمرار"، الأيقونات، شارة "جديد" والزر العائم.
/// - حقول الإدخال: حدود بيضاء رفيعة (1px) بزوايا ~10، والتسمية تطفو فوق الحد.
abstract final class AppColors {
  // ───────────────────────── ألوان جيب الأساسية ─────────────────────────
  /// أحمر جيب الأساسي (زر "استمرار"، البطاقة الرئيسية، الأيقونات).
  static const Color jaibRed = Color(0xFFE5132B);

  /// درجة أغمق للضغط والتدرجات.
  static const Color jaibRedDark = Color(0xFFB00E21);

  /// درجة أفتح للزخارف ونصوص التمييز.
  static const Color jaibRedLight = Color(0xFFFF4A5C);

  /// خلفية شفافة حمراء خفيفة (حاويات الأيقونات).
  static const Color jaibRedSoft = Color(0x26E5132B);

  // ───────────────────────── الأسطح ─────────────────────────
  static const Color background = Color(0xFF1C1C1E);
  static const Color surface = Color(0xFF2A2A2D);
  static const Color surfaceElevated = Color(0xFF323236);
  static const Color surfaceHigh = Color(0xFF3A3A3F);
  static const Color bottomNav = Color(0xFF242427);
  static const Color divider = Color(0xFF3A3A3E);

  /// حدود حقول الإدخال والأزرار المربعة (بيضاء رفيعة كما في شاشة التحويل).
  static const Color outline = Color(0xFFE6E6E6);
  static const Color outlineMuted = Color(0xFF55555B);

  // ───────────────────────── النصوص ─────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8B8BD);
  static const Color textMuted = Color(0xFF85858B);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ───────────────────────── ألوان مساعدك الدلالية ─────────────────────────
  /// الضمان (Escrow) والمبالغ المعلّقة.
  static const Color escrowAmber = Color(0xFFF5A524);
  static const Color escrowAmberSoft = Color(0x26F5A524);

  /// النجاح، الدفعات المحرّرة، شارة "مساعد موثوق".
  static const Color success = Color(0xFF2ECC71);
  static const Color successSoft = Color(0x262ECC71);
  static const Color trustedGold = Color(0xFFE8C468);

  /// فترة التجربة والمعلومات.
  static const Color info = Color(0xFF4DA3FF);
  static const Color infoSoft = Color(0x264DA3FF);
  static const Color warning = Color(0xFFFFB020);
  static const Color error = Color(0xFFFF5A5F);

  /// وضع المساعد (الفني) لتمييزه بصرياً عن وضع العميل أثناء العرض الحي.
  static const Color helperModeAccent = Color(0xFF14B8A6);
  static const Color helperModeSoft = Color(0x2614B8A6);

  // ───────────────────────── تدرجات ─────────────────────────
  static const LinearGradient walletCardGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFEA2A3E), jaibRed, Color(0xFFC80F24)],
  );

  static const LinearGradient promoBannerGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [Color(0xFF2A0A0E), Color(0xFF1C1C1E)],
  );
}
