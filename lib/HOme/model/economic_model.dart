class EconomicSnapshot {
  final double gdpUsdBillion;
  final double publicDebtUsdBillion;
  final double debtToGdp;
  final double inflation;
  final double fiscalDeficit;

  EconomicSnapshot({
    required this.gdpUsdBillion,
    required this.publicDebtUsdBillion,
    required this.debtToGdp,
    required this.inflation,
    required this.fiscalDeficit,
  });

  factory EconomicSnapshot.fromJson(Map<String, dynamic> json) {
    return EconomicSnapshot(
      gdpUsdBillion: (json['GDP'] as num).toDouble(),
      publicDebtUsdBillion: (json['public_debt'] as num).toDouble(),
      debtToGdp: (json['debt_to_gdp_ratio'] as num).toDouble(),
      inflation: (json['inflation_rate'] as num).toDouble(),
      fiscalDeficit: (json['fiscal_deficit'] as num).toDouble(),
    );
  }
}