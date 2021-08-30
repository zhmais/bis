import 'package:intl/intl.dart';

class Utils {
  static String currencyFormatTwoDigit(dynamic value,
      {bool showSymbol = true}) {
    return NumberFormat.currency(
            locale: 'pt_BR',
            name: '',
            symbol: showSymbol ? 'R\$' : '',
            decimalDigits: 2)
        .format(value);
  }

  static String currencyFormatFourDigit(dynamic value,
      {bool showSymbol = true}) {
    return NumberFormat.currency(
            locale: 'pt_BR',
            name: '',
            symbol: showSymbol ? 'R\$' : '',
            decimalDigits: 4)
        .format(value);
  }
}
