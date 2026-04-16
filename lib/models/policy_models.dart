class PolicySection {
  final String title;
  final String content;
  final int pageNumber;

  PolicySection({
    required this.title,
    required this.content,
    required this.pageNumber,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'content': content,
    'pageNumber': pageNumber,
  };

  @override
  String toString() => 'Section: $title (Page $pageNumber)';
}

class PolicyDocument {
  final String? title;
  final String? authority;
  final String? date;
  final List<PolicySection> sections;
  final String rawText;

  PolicyDocument({
    this.title,
    this.authority,
    this.date,
    required this.sections,
    required this.rawText,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'authority': authority,
    'date': date,
    'sections': sections.map((s) => s.toJson()).toList(),
    'rawText': rawText.length > 500 ? '${rawText.substring(0, 500)}...' : rawText,
  };

  @override
  String toString() => 'Policy: ${title ?? "Unknown"} (${sections.length} sections)';
}
