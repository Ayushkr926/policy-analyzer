import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/analysis_models.dart';
import '../../../services/open_router.dart';
import 'analysis_result_screen.dart';

// Copying theme tokens for consistency (ideally these should be in a global theme file)
class _T {
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const surfaceHigh = Color(0xFF1E2330);
  static const orange = Color(0xFFFF6B1A);
  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const success = Color(0xFF22C87A);
  static const cardBorder = Color(0xFF2A3045);
}

class TextViewerScreen extends StatefulWidget {
  final String text;
  final String fileName;

  const TextViewerScreen({
    super.key,
    required this.text,
    required this.fileName,
  });

  @override
  State<TextViewerScreen> createState() => _TextViewerScreenState();
}

class _TextViewerScreenState extends State<TextViewerScreen> {
  bool _isLoading = false;

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: widget.text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Text copied to clipboard!'),
        backgroundColor: _T.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: _T.surface,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Extracted Content',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _T.textPrimary,
              ),
            ),
            Text(
              widget.fileName,
              style: const TextStyle(
                fontSize: 12,
                color: _T.orange,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded, color: _T.orange),
            onPressed: () => _copyToClipboard(context),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _T.cardBorder),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    height: MediaQuery.sizeOf(context).height * 0.5,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _T.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _T.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(right: 12),
                        child: SelectableText(
                          widget.text.isEmpty ? 'No text extracted from this document.' : widget.text,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(
                            color: _T.textPrimary,
                            fontSize: 15,
                            height: 1.7,
                            letterSpacing: 0.2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // ── AI Analysis Button ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 110), // Increased bottom padding for FAB logic if needed
                child: _AnalysisButton(
                  isLoading: _isLoading,
                  onPressed: _startAIAnalysis,
                ),
              ),
            ],
          ),
          
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: _T.orange),
                    const SizedBox(height: 20),
                    const Text('Analyzing policy details...',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Checking risks, impact, and future outlook', 
                        style: TextStyle(color: _T.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _startAIAnalysis() async {
    setState(() => _isLoading = true);
    try {
      final json = await OpenRouterService.analyzePolicy(widget.text);
      final analysis = PolicyAnalysis.fromJson(json);
      
      if (!mounted) return;
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisResultScreen(analysis: analysis),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analysis failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _AnalysisButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _AnalysisButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_T.orange, Color(0xFFFF8C4A)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _T.orange.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.upload, color: Colors.white, size: 22),
              SizedBox(width: 12),
              Text(
                'Policy Analysis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
