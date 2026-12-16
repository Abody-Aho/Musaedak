import 'dart:math';

import '../constants/app_constants.dart';

/// مولّد رموز OTP ذات 4 أرقام (Arrival OTP و Completion OTP).
///
/// - يستخدم [Random.secure] افتراضياً.
/// - يتجنب الرموز السهلة التخمين (مثل 0000، 1111، 1234، 4321).
/// - يضمن اختلاف رمز التسليم عن رمز الوصول لنفس الطلب.
class OtpGenerator {
  OtpGenerator({Random? random, this.length = AppConstants.otpLength})
      : _random = random ?? Random.secure();

  final Random _random;
  final int length;

  /// يولّد رمزاً جديداً لا يساوي أياً من [exclude].
  String generate({Iterable<String> exclude = const []}) {
    final excluded = exclude.toSet();
    while (true) {
      final code = List.generate(length, (_) => _random.nextInt(10)).join();
      if (!isWeak(code) && !excluded.contains(code)) return code;
    }
  }

  String generateArrivalOtp() => generate();

  String generateCompletionOtp({required String arrivalOtp}) =>
      generate(exclude: [arrivalOtp]);

  /// رمز ضعيف = كل الأرقام متطابقة، أو متسلسلة تصاعدياً/تنازلياً.
  static bool isWeak(String code) {
    if (code.isEmpty) return true;
    final digits = code.codeUnits.map((c) => c - 48).toList();
    final allSame = digits.every((d) => d == digits.first);
    var ascending = true;
    var descending = true;
    for (var i = 1; i < digits.length; i++) {
      if (digits[i] != digits[i - 1] + 1) ascending = false;
      if (digits[i] != digits[i - 1] - 1) descending = false;
    }
    return allSame || ascending || descending;
  }

  /// تحقق صارم من صيغة الرمز المدخل.
  static bool isValidFormat(String input, {int length = AppConstants.otpLength}) =>
      RegExp('^\\d{$length}\$').hasMatch(input);
}
