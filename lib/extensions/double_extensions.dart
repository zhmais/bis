extension DoubleExtensions on double {
  double roundDecimal(int decimals) =>
      double.parse(this.toStringAsFixed(decimals));
}
