import 'dart:math';

extension DoubleExtensions on double {
  double roundDecimal(int decimals) {
    final mod = pow(10.0, decimals);
    return ((this * mod).round().toDouble() / mod);
  }
}
