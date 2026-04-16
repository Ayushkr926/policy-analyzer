String extractPureJson(String raw) {
  // Remove ```json and ``` fences
  raw = raw.trim();

  if (raw.startsWith("```")) {
    raw = raw.replaceAll(RegExp(r"```json"), "");
    raw = raw.replaceAll(RegExp(r"```"), "");
  }

  return raw.trim();
}