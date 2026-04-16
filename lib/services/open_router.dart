import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:policy/services/utils/json_sanitizer.dart';

class OpenRouterService {
  static const String _apiKey = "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";

  static Future<Map<String, dynamic>> fetchIndiaEconomicAssets() async {
    debugPrint("📡 OpenRouter API Call Started");

    final response = await http.post(
      Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
      headers: {
        "Authorization": "Bearer $_apiKey",
        "Content-Type": "application/json",
        "HTTP-Referer": "https://yourapp.com",
        "X-Title": "Policy Collapse Analyzer",
      },
      body: jsonEncode({
        "model": "arcee-ai/trinity-large-preview:free",
        "messages": [
          {
            "role": "user",
            "content": _prompt,
          }
        ],
        "temperature": 0.1,
      }),
    );

    debugPrint("⬅️ Response Status Code: ${response.statusCode}");

    final decoded = jsonDecode(response.body);
    final rawContent =
    decoded["choices"][0]["message"]["content"] as String;

    debugPrint("📦 AI Content (RAW):");
    debugPrint(rawContent);

    // 🔥 THIS IS THE FIX
    final cleanJsonString = extractPureJson(rawContent);

    debugPrint("🧹 Clean JSON String:");
    debugPrint(cleanJsonString);

    final parsed = jsonDecode(cleanJsonString);

    debugPrint("✅ Parsed JSON Object:");
    debugPrint(parsed.toString());

    return parsed;
  }

  static Future<Map<String, dynamic>> analyzePolicy(String policyText) async {
    debugPrint("📡 OpenRouter Policy Analysis Started");

    final response = await http.post(
      Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
      headers: {
        "Authorization": "Bearer $_apiKey",
        "Content-Type": "application/json",
        "X-Title": "Policy Risk Analyzer",
      },
      body: jsonEncode({
        "model": "google/gemini-2.0-flash-001", // Using a stable model for analysis
        "messages": [
          {
            "role": "system",
            "content": _analysisSystemPrompt
          },
          {
            "role": "user",
            "content": "Analyze the following policy text: \n\n$policyText"
          }
        ],
        "response_format": { "type": "json_object" },
        "temperature": 0.3,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to analyze policy: ${response.statusCode}");
    }

    final decoded = jsonDecode(response.body);
    final rawContent = decoded["choices"][0]["message"]["content"] as String;
    return jsonDecode(extractPureJson(rawContent));
  }

  static const String _analysisSystemPrompt = """
You are a senior government policy analyst and economist.
Analyze the provided government policy text and return a deep structured analysis in JSON format, including a 5-year projection timeline and sector-by-sector impact breakdown.

JSON Structure:
{
  "summary": "Brief 2-3 sentence overview of the policy",
  "risk_level": "High", // Low, Medium, High, Critical
  "economic_impact": [
    { "label": "Debt-to-GDP Impact", "value": 2.5, "unit": "% Increase" },
    { "label": "Growth Forecast", "value": 0.8, "unit": "% Addition" }
  ],
  "scenarios": [
    { 
      "name": "Best Case", 
      "debt_impact": 1.2, "gdp_impact": 1.5, "inflation_impact": 4.5, "risk_score": 30,
      "timeline": [
        { "year": 2025, "gdp": 6.8, "debt": 82.5 },
        { "year": 2026, "gdp": 7.2, "debt": 81.8 },
        { "year": 2027, "gdp": 7.5, "debt": 80.5 },
        { "year": 2028, "gdp": 7.8, "debt": 79.2 },
        { "year": 2029, "gdp": 8.0, "debt": 78.0 }
      ]
    },
    { 
      "name": "Base Case", 
      "debt_impact": 2.5, "gdp_impact": 0.8, "inflation_impact": 5.2, "risk_score": 55,
      "timeline": [
        { "year": 2025, "gdp": 6.5, "debt": 83.2 },
        { "year": 2026, "gdp": 6.7, "debt": 83.5 },
        { "year": 2027, "gdp": 6.8, "debt": 83.8 },
        { "year": 2028, "gdp": 7.0, "debt": 84.0 },
        { "year": 2029, "gdp": 7.1, "debt": 84.2 }
      ]
    },
    { 
      "name": "Worst Case", 
      "debt_impact": 4.8, "gdp_impact": -0.5, "inflation_impact": 7.5, "risk_score": 85,
      "timeline": [
        { "year": 2025, "gdp": 5.5, "debt": 85.2 },
        { "year": 2026, "gdp": 5.2, "debt": 87.5 },
        { "year": 2027, "gdp": 4.8, "debt": 89.8 },
        { "year": 2028, "gdp": 4.5, "debt": 92.0 },
        { "year": 2029, "gdp": 4.0, "debt": 94.5 }
      ]
    }
  ],
  "sector_impacts": [
    { "sector": "Agriculture", "score": 8.5, "outlook": "Positive" },
    { "sector": "Manufacturing", "score": -4.2, "outlook": "Negative" },
    { "sector": "Banking", "score": 2.1, "outlook": "Neutral" },
    { "sector": "Healthcare", "score": 6.7, "outlook": "Positive" }
  ],
  "insights": [
    { "title": "Fiscal Burden", "description": "Details about long term debt", "type": "risk" },
    { "title": "Infrastructure Boost", "description": "Long term benefits", "type": "pros" },
    { "title": "Inflationary Pressure", "description": "Short term downside", "type": "cons" },
    { "title": "2030 Outlook", "description": "Future impact prediction", "type": "future" }
  ]
}

Rules:
- Be objective and data-driven.
- The "timeline" must provide 5 yearly data points starting from the current year.
- Timeline "gdp" values are annual percentage growth rates.
- Timeline "debt" values are year-end Debt-to-GDP percentages.
- "sector_impacts" score is from -10 to +10.
- Return ONLY the JSON object.
""";

  static const String _prompt = """
You are a macroeconomic data assistant.

Task:
Provide the latest approximate macroeconomic indicators for India.

Rules:
- Use recent publicly known estimates (IMF, World Bank, RBI style).
- If exact numbers are unavailable, give realistic approximate values.
- Do NOT explain anything.
- Do NOT add commentary.
- Output ONLY valid JSON.
- All numbers must be numeric.

Return TWO JSON objects:
1) "economic_snapshot"
2) "chart_data"

Required fields:
- GDP (USD billion)
- Public debt (USD billion)
- Debt to GDP ratio (percent)
- Inflation rate (percent)
- Fiscal deficit (percent of GDP)

Country: India
Year: Latest available
""";
}