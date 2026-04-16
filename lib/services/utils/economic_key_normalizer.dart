Map<String, dynamic> normalizeEconomicSnapshot(Map<String, dynamic> raw) {
  return {
    "GDP": raw["GDP"],
    "public_debt": raw["Public debt"],
    "debt_to_gdp_ratio": raw["Debt to GDP ratio"],
    "inflation_rate": raw["Inflation rate"],
    "fiscal_deficit": raw["Fiscal deficit"],
  };
}