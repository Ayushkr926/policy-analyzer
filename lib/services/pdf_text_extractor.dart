import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfTextExtractorService {
  static String extractAllText(File pdfFile) {
    final PdfDocument document =
    PdfDocument(inputBytes: pdfFile.readAsBytesSync());

    final PdfTextExtractor extractor = PdfTextExtractor(document);
    final String rawText = extractor.extractText();

    document.dispose();
    return _cleanToParagraphs(rawText);
  }

  /// Advanced logic to clean raw PDF text and format it into paragraphs.
  static String _cleanToParagraphs(String text) {
    if (text.isEmpty) return "";

    // Step 1: Normalize line endings
    String cleaned = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    // Step 2: Identify actual paragraph breaks (double newlines or more)
    // We temporary replace them with a unique marker
    const String pMarker = "###P_BREAK###";
    cleaned = cleaned.replaceAllMapped(RegExp(r'\n\s*\n+'), (match) => pMarker);

    // Step 3: Join single line breaks (typically PDF hard breaks) into spaces
    // But be careful not to join lines that look like list items or headers
    final lines = cleaned.split('\n');
    final List<String> joinedLines = [];
    
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trim();
      if (line.isEmpty) continue;

      if (joinedLines.isNotEmpty) {
        String prevLine = joinedLines.last;
        
        // Use heuristics to decide if we should join:
        // 1. If prev line ends with a hyphen, join and remove hyphen
        // 2. If prev line doesn't end with sentence terminal (.!?:), probably should join
        if (prevLine.endsWith('-')) {
          joinedLines[joinedLines.length - 1] = prevLine.substring(0, prevLine.length - 1) + line;
        } else if (!RegExp(r'[.!?:"]$').hasMatch(prevLine)) {
          joinedLines[joinedLines.length - 1] = '$prevLine $line';
        } else {
          joinedLines.add(line);
        }
      } else {
        joinedLines.add(line);
      }
    }

    // Step 4: Restore paragraph breaks
    String finalResult = joinedLines.join('\n').replaceAll(pMarker, '\n\n');
    
    // Step 5: Final cleanup of extra spaces
    return finalResult.split('\n').map((l) => l.trim().replaceAll(RegExp(r' +'), ' ')).join('\n').trim();
  }
}