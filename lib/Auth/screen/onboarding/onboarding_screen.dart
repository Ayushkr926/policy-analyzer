import 'package:flutter/material.dart';
import '../../../HOme/screen/main_screen/main_navigation_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — matching the rest of the app's dark theme
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const surfaceHigh = Color(0xFF1E2330);
  static const cardBorder = Color(0xFF2A3045);

  static const orange = Color(0xFFFF6B1A);
  static const orangeLight = Color(0xFFFF8C4A);

  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const textMuted = Color(0xFF4A5168);
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingContent> _pages = [
    OnboardingContent(
      title: "Welcome to Policy Intelligence",
      subtitle: "Understand government policies before they impact the economy",
      icon: Icons.auto_awesome_rounded,
      gradient: [_T.orange, _T.orangeLight],
    ),
    OnboardingContent(
      title: "Upload & Analyze",
      subtitle: "Seamlessly upload policy PDFs for automatic text extraction and AI-powered intelligence.",
      icon: Icons.cloud_upload_rounded,
      gradient: [const Color(0xFF6B8EFF), const Color(0xFF3D5AFE)],
      features: [
        "PDF Document Support",
        "Instant Text Extraction",
        "AI Semantic Search",
      ],
    ),
    OnboardingContent(
      title: "Risk & Insights",
      subtitle: "Detect hidden fiscal risks and track key economic impact indicators early.",
      icon: Icons.analytics_rounded,
      gradient: [const Color(0xFF81C784), const Color(0xFF4CAF50)],
      showRiskBadge: true,
    ),
    OnboardingContent(
      title: "How to Use",
      subtitle: "Get started with your first analysis in three simple steps.",
      icon: Icons.help_outline_rounded,
      gradient: [const Color(0xFFBA68C8), const Color(0xFF9C27B0)],
      steps: [
        "Upload a policy PDF",
        "Review extracted insights",
        "Explore risk scenarios",
      ],
    ),
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainNavigationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _navigateToHome,
                    child: const Text(
                      "Skip",
                      style: TextStyle(
                        color: _T.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Page View
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return OnboardingPageWidget(content: _pages[index]);
                },
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 6,
                        width: _currentPage == index ? 24 : 6,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? _T.orange
                              : _T.cardBorder,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),

                  // Action Button
                  GestureDetector(
                    onTap: _onNext,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      decoration: BoxDecoration(
                        color: _T.orange,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: _T.orange.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? "Start Analyzing"
                            : "Next",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingContent {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final List<String>? features;
  final List<String>? steps;
  final bool showRiskBadge;

  OnboardingContent({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.features,
    this.steps,
    this.showRiskBadge = false,
  });
}

class OnboardingPageWidget extends StatelessWidget {
  final OnboardingContent content;

  const OnboardingPageWidget({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Visual Element
          Container(
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  content.gradient.first.withOpacity(0.8),
                  content.gradient.last,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: content.gradient.first.withOpacity(0.2),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              content.icon,
              size: 72,
              color: Colors.white,
            ),
          ),
          
          if (content.showRiskBadge) ...[
            const SizedBox(height: 24),
            _buildRiskBadge(),
          ],

          const SizedBox(height: 50),

          // Title
          Text(
            content.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: _T.textPrimary,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            content.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: _T.textSecondary,
              height: 1.6,
            ),
          ),

          // Extra details (Features or Steps)
          if (content.features != null || content.steps != null) ...[
            const SizedBox(height: 32),
            _buildListItems(content.features ?? content.steps!, 
              isFeatures: content.features != null),
          ],
        ],
      ),
    );
  }

  Widget _buildRiskBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFF4D4D).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF4D4D).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFFF4D4D), size: 16),
          SizedBox(width: 8),
          Text(
            "High Fiscal Risk Detected",
            style: TextStyle(
              color: Color(0xFFFF4D4D),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItems(List<String> items, {required bool isFeatures}) {
    return Column(
      children: items.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isFeatures ? Colors.blue.withOpacity(0.15) : _T.surface,
                shape: BoxShape.circle,
                border: isFeatures ? null : Border.all(color: _T.cardBorder),
              ),
              child: Icon(
                isFeatures ? Icons.check_rounded : Icons.arrow_forward_ios_rounded,
                size: 12,
                color: isFeatures ? Colors.blueAccent : _T.textMuted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _T.textSecondary,
                ),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }
}
