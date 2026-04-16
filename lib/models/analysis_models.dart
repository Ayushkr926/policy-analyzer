class PolicyInsight {
  final String title;
  final String description;
  final String type; // pros, cons, risk, future

  PolicyInsight({
    required this.title,
    required this.description,
    required this.type,
  });

  factory PolicyInsight.fromJson(Map<String, dynamic> json) {
    return PolicyInsight(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'info',
    );
  }
}

class PolicyChartData {
  final String label;
  final double value;
  final String unit;

  PolicyChartData({
    required this.label,
    required this.value,
    required this.unit,
  });

  factory PolicyChartData.fromJson(Map<String, dynamic> json) {
    return PolicyChartData(
      label: json['label'] ?? '',
      value: (json['value'] ?? 0).toDouble(),
      unit: json['unit'] ?? '%',
    );
  }
}

class YearlyDataPoint {
  final int year;
  final double gdp;
  final double debt;

  YearlyDataPoint({
    required this.year,
    required this.gdp,
    required this.debt,
  });

  factory YearlyDataPoint.fromJson(Map<String, dynamic> json) {
    return YearlyDataPoint(
      year: json['year'] ?? 0,
      gdp: (json['gdp'] ?? 0).toDouble(),
      debt: (json['debt'] ?? 0).toDouble(),
    );
  }
}

class SectorImpact {
  final String sector;
  final double score; // -10 to 10
  final String outlook; // Positive, Neutral, Negative

  SectorImpact({
    required this.sector,
    required this.score,
    required this.outlook,
  });

  factory SectorImpact.fromJson(Map<String, dynamic> json) {
    return SectorImpact(
      sector: json['sector'] ?? '',
      score: (json['score'] ?? 0).toDouble(),
      outlook: json['outlook'] ?? 'Neutral',
    );
  }
}

class ProjectScenario {
  final String name; // Best, Base, Worst
  final double debtImpact; 
  final double gdpImpact;
  final double inflationImpact;
  final int riskScore;
  final List<YearlyDataPoint> timeline;

  ProjectScenario({
    required this.name,
    required this.debtImpact,
    required this.gdpImpact,
    required this.inflationImpact,
    required this.riskScore,
    required this.timeline,
  });

  factory ProjectScenario.fromJson(Map<String, dynamic> json) {
    return ProjectScenario(
      name: json['name'] ?? '',
      debtImpact: (json['debt_impact'] ?? 0).toDouble(),
      gdpImpact: (json['gdp_impact'] ?? 0).toDouble(),
      inflationImpact: (json['inflation_impact'] ?? 0).toDouble(),
      riskScore: json['risk_score'] ?? 0,
      timeline: (json['timeline'] as List? ?? [])
          .map((t) => YearlyDataPoint.fromJson(t))
          .toList(),
    );
  }
}

class PolicyAnalysis {
  final String summary;
  final String riskLevel;
  final List<PolicyInsight> insights;
  final List<ProjectScenario> scenarios;
  final List<SectorImpact> sectorImpacts;
  final List<PolicyChartData> baseImpact;

  PolicyAnalysis({
    required this.summary,
    required this.riskLevel,
    required this.insights,
    required this.scenarios,
    required this.sectorImpacts,
    required this.baseImpact,
  });

  factory PolicyAnalysis.fromJson(Map<String, dynamic> json) {
    return PolicyAnalysis(
      summary: json['summary'] ?? '',
      riskLevel: json['risk_level'] ?? 'Unknown',
      insights: (json['insights'] as List? ?? [])
          .map((i) => PolicyInsight.fromJson(i))
          .toList(),
      scenarios: (json['scenarios'] as List? ?? [])
          .map((s) => ProjectScenario.fromJson(s))
          .toList(),
      sectorImpacts: (json['sector_impacts'] as List? ?? [])
          .map((si) => SectorImpact.fromJson(si))
          .toList(),
      baseImpact: (json['economic_impact'] as List? ?? [])
          .map((c) => PolicyChartData.fromJson(c))
          .toList(),
    );
  }
}
