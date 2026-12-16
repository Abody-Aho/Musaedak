/// استثناء موحّد لطبقة الأعمال برسالة عربية جاهزة للعرض.
class MusaedakException implements Exception {
  const MusaedakException(this.code, this.messageAr);

  final MusaedakErrorCode code;
  final String messageAr;

  @override
  String toString() => 'MusaedakException(${code.name}): $messageAr';
}

enum MusaedakErrorCode {
  insufficientBalance,
  invalidOtp,
  otpAttemptsExceeded,
  invalidOrderState,
  orderNotFound,
  helperNotFound,
  helperUnavailable,
  acceptanceWindowExpired,
  invalidInvoice,
  warrantyExpired,
  validation,
  escrowMismatch,
}
