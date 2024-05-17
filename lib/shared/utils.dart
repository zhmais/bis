import 'package:bis/shared/settings.dart';
import 'package:intl/intl.dart';

class Utils {
  static String currencyFormat(dynamic value, {bool showSymbol = true}) {
    return NumberFormat.currency(
      locale: 'pt_BR',
      name: '',
      symbol: showSymbol ? 'R\$' : '',
      decimalDigits: Settings.instance.currencyDecimals,
    ).format(value);
  }

  static String currencyFormatTwoDigit(dynamic value,
      {bool showSymbol = true}) {
    return NumberFormat.currency(
      locale: 'pt_BR',
      name: '',
      symbol: showSymbol ? 'R\$' : '',
      decimalDigits: 2,
    ).format(value);
  }

  static String currencyFormatFourDigit(dynamic value, {bool showSymbol = true, int decimalDigits = 4}) {
    return NumberFormat.currency(
      locale: 'pt_BR',
      name: '',
      symbol: showSymbol ? 'R\$' : '',
      decimalDigits: decimalDigits,
    ).format(value);
  }

  static String decimalFormat(dynamic value, {int decimals = 2}) {
    return NumberFormat.currency(
      locale: 'pt_BR',
      name: '',
      decimalDigits: decimals,
    ).format(value).trim();
  }

  static double parseDouble(String value) {
    value = value.replaceAll('.', '');
    value = value.replaceAll(',', '.');
    return double.parse(value);
  }
}
