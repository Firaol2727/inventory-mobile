/// What a tax is a percentage of.
enum TaxBase {
  /// A share of everything sold, whatever it cost (a turnover tax).
  sales,

  /// A share of what is left after costs. A loss means no tax.
  profit,
}

/// A shop's optional tax setting: whether the owner wants an estimate of a tax
/// that is a share of their sales or of their profit, and that share. It only
/// adds a line to the business summary; it does not change selling, prices or
/// receipts.
class TaxSettings {
  const TaxSettings({
    required this.enabled,
    required this.rate,
    this.base = TaxBase.sales,
  });

  static const none = TaxSettings(enabled: false, rate: 0);

  /// Highest rate accepted.
  static const maxRate = 100.0;

  final bool enabled;

  /// A percentage such as 2 or 2.5. Kept when the setting is switched off, so
  /// turning it on again remembers it.
  final double rate;

  /// What the rate applies to.
  final TaxBase base;

  /// The tax for a period with these [sales] and [profit], or 0 when the
  /// setting is off. A loss has no tax.
  double on({required double sales, required double profit}) {
    if (!enabled) return 0;
    final amount = base == TaxBase.profit ? (profit > 0 ? profit : 0) : sales;
    return amount * rate / 100;
  }

  /// Whether [value] is a rate a person may enter: above 0, up to 100.
  static bool validRate(double? value) =>
      value != null && value > 0 && value <= maxRate;

  /// Reads what a person typed, accepting a comma as the decimal mark.
  static double? parseRate(String text) {
    final cleaned = text.trim().replaceAll(',', '.');
    final value = double.tryParse(cleaned);
    return validRate(value) ? value : null;
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'rate': rate,
    'base': base.name,
  };

  factory TaxSettings.fromJson(Map<String, dynamic> json) {
    final rate = (json['rate'] as num?)?.toDouble() ?? 0;
    return TaxSettings(
      enabled: json['enabled'] == true && validRate(rate),
      rate: validRate(rate) ? rate : 0,
      // Settings saved before the choice existed were all "of sales".
      base: json['base'] == 'profit' ? TaxBase.profit : TaxBase.sales,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TaxSettings &&
      other.enabled == enabled &&
      other.rate == rate &&
      other.base == base;

  @override
  int get hashCode => Object.hash(enabled, rate, base);
}

/// A rate for display without needless zeros: 2 -> "2", 2.5 -> "2.5".
String formatRate(double rate) {
  final fixed = rate.toStringAsFixed(2);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}
