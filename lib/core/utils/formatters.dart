import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// تنسيقات العرض الموحدة (المبالغ، التواريخ، الأرقام المخفية).
abstract final class Formatters {
  static final NumberFormat _amount = NumberFormat('#,##0', 'en_US');

  /// 150000 → "150,000"
  static String amount(int value) => _amount.format(value);

  /// 150000 → "150,000 ريال يمني"
  static String currency(int value, {bool short = false}) =>
      '${_amount.format(value)} ${short ? AppConstants.currencyShort : AppConstants.currency}';

  /// إخفاء رقم الهاتف: 771234567 → "77*******"
  static String maskPhone(String phone, {int visibleDigits = 2}) {
    if (phone.length <= visibleDigits) return phone;
    return phone.substring(0, visibleDigits) +
        '*' * (phone.length - visibleDigits);
  }

  /// "15:53 15/12/2026" بصيغة جيب.
  static String dateTime(DateTime dt) =>
      '(${DateFormat('HH:mm').format(dt)}) ${DateFormat('dd/MM/yyyy').format(dt)}';

  static String date(DateTime dt) => DateFormat('dd/MM/yyyy').format(dt);

  static String percent(double ratio, {int decimals = 0}) =>
      '${(ratio * 100).toStringAsFixed(decimals)}%';
}
