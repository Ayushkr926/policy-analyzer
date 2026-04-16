import 'dart:io';
import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../../services/pdf_text_extractor.dart';
import '../../provider/economic_provider.dart';
import '../../provider/userprovider.dart';
import '../profile/profile_screen.dart';
import 'text_viewer_screen.dart';
import 'news_screen.dart';


// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — dark theme + orange accent
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  // Background layers
  static const bg = Color(0xFF0D0F14);
  static const surface = Color(0xFF161A23);
  static const surfaceHigh = Color(0xFF1E2330);
  static const cardBorder = Color(0xFF2A3045);

  // Orange accent scale
  static const white = Color(0xFFFFFFFF);
  static const orange = Color(0xFFFF6B1A);
  static const orangeLight = Color(0xFFFF8C4A);
  static const orangeDim = Color(0x33FF6B1A);
  static const orangeGlow = Color(0x1AFF6B1A);

  // Text
  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const textMuted = Color(0xFF4A5168);

  // Semantic
  static const success = Color(0xFF22C87A);
  static const successDim = Color(0x2022C87A);
  static const error = Color(0xFFFF4D4D);
  static const errorDim = Color(0x20FF4D4D);

  // Elevation shadows
  static List<BoxShadow> shadow(bool pressed) => [
    BoxShadow(
      color: Colors.black.withOpacity(pressed ? 0.35 : 0.55),
      blurRadius: pressed ? 8 : 18,
      offset: pressed ? const Offset(0, 3) : const Offset(0, 7),
    ),
  ];

  static List<BoxShadow> get orangeGlowShadow => [
    BoxShadow(
      color: orange.withOpacity(0.38),
      blurRadius: 22,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────
class PolicyHomeScreen extends StatefulWidget {
  const PolicyHomeScreen({super.key});

  @override
  State<PolicyHomeScreen> createState() => _PolicyHomeScreenState();
}

class _PolicyHomeScreenState extends State<PolicyHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _isSearchFocused = false;

  PlatformFile? _selectedFile;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    print("policy screen");
    _searchFocus.addListener(_onSearchFocusChange);
    Future.microtask(() {
      context.read<EconomicProvider>().loadIndiaEconomicSnapshot();
    });
  }

  void _onSearchFocusChange() {
    setState(() => _isSearchFocused = _searchFocus.hasFocus);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus
      ..removeListener(_onSearchFocusChange)
      ..dispose();
    super.dispose();
  }

  // ── File picker ────────────────────────────────────────────────────────────




  File? selectedPdf;
  String extractedText = "";
  bool isLoading = false;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: false,
      );
      if (!mounted) return;
      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.first;
        setState(() {
          _selectedFile = platformFile;
          _isUploading = true;
          _uploadProgress = 0.5; // Artificial progress
        });

        // Use the new advanced extractor
        final file = File(platformFile.path!);
        final extractedText = PdfTextExtractorService.extractAllText(file);

        setState(() {
          _isUploading = false;
          _uploadProgress = 1.0;
        });

        if (!mounted) return;
        
        // Navigate to the new screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TextViewerScreen(
              text: extractedText,
              fileName: platformFile.name,
            ),
          ),
        );

      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      _showSnack('Extraction failed: $e', isError: true);
    }
  }

  void _clearFile() => setState(() => _selectedFile = null);

  // ── Stress test ───────────────────────────────────────────────────────────

  Future<void> _runStressTest() async {
    if (_selectedFile == null || _isUploading) return;
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });
    try {
      for (int i = 1; i <= 100; i++) {
        await Future.delayed(const Duration(milliseconds: 28));
        if (!mounted) return;
        setState(() => _uploadProgress = i / 100);
      }
      if (!mounted) return;
      _showSnack('Stress test started successfully!', isError: false);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Processing failed: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
        });
      }
    }
  }

  // ── Snackbar helper ───────────────────────────────────────────────────────

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? _T.error : _T.success,
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const Scaffold(
            backgroundColor: _T.bg,
            body: Center(
              child: CircularProgressIndicator(color: _T.orange),
            ),
          );
        }

        final user = userProvider.user;
        final avatarUrl = user.photoUrl ??
            'https://ui-avatars.com/api/?name=${Uri.encodeComponent(user.name)}'
                '&background=FF6B1A&color=fff&size=128';

        return Scaffold(
          backgroundColor: _T.bg,
          appBar: _buildAppBar(user.name, avatarUrl),
          body: _buildBody(),

        );
      },
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(String name, String avatarUrl) {
    return AppBar(
      backgroundColor: _T.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _T.cardBorder),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [_T.orange, _T.orangeLight, _T.orange],
              ),
            ),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
              child: CircleAvatar(
                radius: 20,
                backgroundColor: _T.surfaceHigh,
                backgroundImage: NetworkImage(avatarUrl),
                onBackgroundImageError: (_, __) {},
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, $name',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _T.textPrimary,
                    letterSpacing: 0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Text(
                  'Fiscal Stress Engine',
                  style: TextStyle(
                    fontSize: 12,
                    color: _T.orange,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        _AppBarIconBtn(
          icon: Icons.notifications_none_rounded,
          onTap: () {},
          hasBadge: true,
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody() {
    return Stack(
      children: [
        // Ambient orange glow
        Positioned(
          top: -60,
          left: -40,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _T.orange.withOpacity(0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _AnimatedSection(delay: 0, child: _buildSearchBar()),
                const SizedBox(height: 28),
                _AnimatedSection(
                  delay: 80,
                  child: _DarkCard(child: _buildUploadContent()),
                ),
                const SizedBox(height: 28),
                _AnimatedSection(
                  delay: 120,
                  child: _buildNewsTeaser(),
                ),
                const SizedBox(height: 32),
                const _AnimatedSection(
                  delay: 160,
                  child: _SectionHeader(
                    icon: Icons.analytics_outlined,
                    title: 'Economic Assumptions',
                  ),
                ),
                const SizedBox(height: 12),
                Consumer<EconomicProvider>(
                  builder: (context, provider, _) {
                    if (provider.loading || provider.snapshot == null) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final s = provider.snapshot!;

                    return _AnimatedSection(
                      delay: 220,
                      child: _DarkCard(
                        child:Column(
                          children: [
                            // ── PUBLIC DEBT ─────────────────────────────
                            _AssumptionRow(
                              label: 'Total Public Debt',
                              value:
                              '\$${(s.publicDebtUsdBillion / 1000).toStringAsFixed(2)} T',
                              trend: 'Debt Stock',
                              up: true,
                            ),

                            _RowDivider(),

                            // ── GDP ─────────────────────────────────────
                            _AssumptionRow(
                              label: 'Gross Domestic Product (GDP)',
                              value:
                              '\$${(s.gdpUsdBillion / 1000).toStringAsFixed(2)} T',
                              trend: 'Economic Output',
                              up: true,
                            ),

                            _RowDivider(),

                            // ── DEBT TO GDP ─────────────────────────────
                            _AssumptionRow(
                              label: 'Debt to GDP Ratio',
                              value: '${s.debtToGdp.toStringAsFixed(1)}%',
                              trend: s.debtToGdp > 70
                                  ? 'High Leverage'
                                  : 'Sustainable',
                              up: s.debtToGdp > 70,
                            ),

                            _RowDivider(),

                            // ── FISCAL DEFICIT ──────────────────────────
                            _AssumptionRow(
                              label: 'Fiscal Deficit',
                              value: '${s.fiscalDeficit.toStringAsFixed(1)}% of GDP',
                              trend: s.fiscalDeficit > 6
                                  ? 'Above Target'
                                  : 'Within Target',
                              up: s.fiscalDeficit > 6,
                            ),

                            _RowDivider(),

                            // ── INFLATION ───────────────────────────────
                            _AssumptionRow(
                              label: 'Inflation Rate (CPI)',
                              value: '${s.inflation.toStringAsFixed(1)}%',
                              trend: s.inflation > 6
                                  ? 'Price Pressure'
                                  : 'Price Stable',
                              up: s.inflation > 6,
                            ),

                            // _RowDivider(),
                            //
                            // // ── MODEL YEAR / CONTEXT ────────────────────
                            // _AssumptionRow(
                            //   label: 'Baseline Year',
                            //   value: 'Latest Estimate',
                            //   trend: 'AI Structured',
                            //   up: true,
                            // ),
                          ],
                        )
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
                const _AnimatedSection(
                  delay: 300,
                  child: _SectionHeader(
                    icon: Icons.history_rounded,
                    title: 'Recent Uploads',
                  ),
                ),
                const SizedBox(height: 12),
                _AnimatedSection(
                  delay: 360,
                  child: Column(
                    children: const [
                      _RecentFileTile(
                        title: 'Fiscal_Policy_2025_Framework.pdf',
                        subtitle: '1 hour ago  •  3.2 MB',
                        icon: Icons.picture_as_pdf_rounded,
                        accentColor: Color(0xFFFF5252),
                        tag: 'PDF',
                      ),
                      SizedBox(height: 10),
                      _RecentFileTile(
                        title: 'Macro_Data_Q4_Export.csv',
                        subtitle: 'Yesterday  •  1.8 MB',
                        icon: Icons.table_chart_rounded,
                        accentColor: _T.success,
                        tag: 'CSV',
                      ),
                      SizedBox(height: 10),
                      _RecentFileTile(
                        title: 'Stress_Scenario_v3.json',
                        subtitle: '3 days ago  •  980 KB',
                        icon: Icons.data_object_rounded,
                        accentColor: _T.orange,
                        tag: 'JSON',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 110),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Search bar ────────────────────────────────────────────────────────────

  Widget _buildNewsTeaser() {
    return _DarkCard(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NewsScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _T.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.newspaper_rounded, color: _T.orange),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Latest Policy News',
                      style: TextStyle(
                        color: _T.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stay updated with Indian government policy changes',
                      style: TextStyle(
                        color: _T.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: _T.textMuted, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  // ── Search Bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
          _isSearchFocused ? _T.orange.withOpacity(0.6) : _T.cardBorder,
          width: 1.5,
        ),
        boxShadow: _isSearchFocused
            ? [
          BoxShadow(
            color: _T.orange.withOpacity(0.14),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ]
            : [],
        color: _T.surface,
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(
            Icons.search_rounded,
            color: _isSearchFocused ? _T.orange : _T.textMuted,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              style: const TextStyle(
                color: _T.textPrimary,
                fontSize: 15,
              ),
              decoration: const InputDecoration(
                hintText: 'Search policies, files, keywords...',
                hintStyle: TextStyle(color: _T.textMuted, fontSize: 15),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
              cursorColor: _T.orange,
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (_, value, __) => AnimatedOpacity(
              opacity: value.text.isNotEmpty ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 160),
              child: GestureDetector(
                onTap: _searchController.clear,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child:
                  Icon(Icons.close_rounded, color: _T.textMuted, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Upload card content ───────────────────────────────────────────────────

  Widget _buildUploadContent() {
    final hasFile = _selectedFile != null;
    final fileSizeMB = hasFile
        ? (_selectedFile!.size / 1024 / 1024).toStringAsFixed(1)
        : null;

    return Container(
      width: double.infinity,
      child: Column(
        children: [
          const _PulsingIcon(
            icon: Icons.cloud_upload_rounded,
            size: 54,
            color: _T.orange,
          ),
          const SizedBox(height: 14),
          const Text(
            'Upload Policy Document',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: _T.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasFile
                ? '${_selectedFile!.name}  •  $fileSizeMB MB'
                : 'Supports PDF, CSV, and JSON formats',
            style: TextStyle(
              color: hasFile ? _T.success : _T.textSecondary,
              fontSize: 13,
              fontWeight: hasFile ? FontWeight.w600 : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          if (_isUploading) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _uploadProgress,
                minHeight: 6,
                backgroundColor: _T.surfaceHigh,
                valueColor:
                const AlwaysStoppedAnimation<Color>(_T.orange),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Uploading…',
                    style:
                    TextStyle(color: _T.textSecondary, fontSize: 12)),
                Text(
                  '${(_uploadProgress * 100).toInt()}%',
                  style: const TextStyle(
                    color: _T.orange,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 22),

          // Browse button
          _PressableButton(
            onTap: _isUploading ? null : _pickFile,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 14),
              decoration: BoxDecoration(
                color: _isUploading ? _T.surfaceHigh : _T.orange,
                borderRadius: BorderRadius.circular(12),
                boxShadow: _isUploading ? [] : _T.orangeGlowShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isUploading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _T.orange,
                      ),
                    )
                  else
                    const Icon(Icons.folder_open_rounded,
                        size: 18, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(
                    _isUploading ? 'Uploading…' : 'Browse Files',
                    style: TextStyle(
                      color:
                      _isUploading ? _T.orange : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Selected file chip
          if (hasFile && !_isUploading) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _T.successDim,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: _T.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file_rounded,
                      color: _T.success, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedFile!.name,
                      style: const TextStyle(
                        color: _T.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: _clearFile,
                    child: const Icon(Icons.close_rounded,
                        color: _T.success, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

}

// ─────────────────────────────────────────────────────────────────────────────
// Section header
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _T.orangeDim,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: _T.orange, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: _T.textPrimary,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Row divider
// ─────────────────────────────────────────────────────────────────────────────

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 20, color: _T.cardBorder);
}

// ─────────────────────────────────────────────────────────────────────────────
// Assumption row with trend badge
// ─────────────────────────────────────────────────────────────────────────────

class _AssumptionRow extends StatelessWidget {
  final String label;
  final String value;
  final String trend;
  final bool up;

  const _AssumptionRow({
    required this.label,
    required this.value,
    required this.trend,
    required this.up,
  });

  @override
  Widget build(BuildContext context) {
    final trendColor = up ? _T.error : _T.success;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: _T.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: _T.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: trendColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                up
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: trendColor,
                size: 11,
              ),
              const SizedBox(width: 2),
              Text(
                trend,
                style: TextStyle(
                  color: trendColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dark card with press animation
// ─────────────────────────────────────────────────────────────────────────────

class _DarkCard extends StatefulWidget {
  final Widget child;

  const _DarkCard({required this.child});

  @override
  State<_DarkCard> createState() => _DarkCardState();
}

class _DarkCardState extends State<_DarkCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _T.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _T.cardBorder),
            boxShadow: _T.shadow(_pressed),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Recent file tile
// ─────────────────────────────────────────────────────────────────────────────

class _RecentFileTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String tag;

  const _RecentFileTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.tag,
  });

  @override
  State<_RecentFileTile> createState() => _RecentFileTileState();
}

class _RecentFileTileState extends State<_RecentFileTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {},
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _pressed ? _T.surfaceHigh : _T.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _pressed
                  ? widget.accentColor.withOpacity(0.3)
                  : _T.cardBorder,
            ),
            boxShadow: _T.shadow(_pressed),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon,
                    color: widget.accentColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _T.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: _T.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.tag,
                  style: TextStyle(
                    color: widget.accentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded,
                  color: _T.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AppBar icon button with optional badge
// ─────────────────────────────────────────────────────────────────────────────

class _AppBarIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool hasBadge;

  const _AppBarIconBtn({
    required this.icon,
    required this.onTap,
    this.hasBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _T.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _T.cardBorder),
            ),
            child: Icon(icon, color: _T.textSecondary, size: 20),
          ),
          if (hasBadge)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _T.orange,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated fade + slide section wrapper
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedSection extends StatelessWidget {
  final Widget child;
  final int delay;

  const _AnimatedSection({required this.child, this.delay = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Generic pressable wrapper (scale feedback + optional tap handler)
// ─────────────────────────────────────────────────────────────────────────────

class _PressableButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const _PressableButton({
    required this.child,
    this.onTap,
    this.scaleDown = 0.96,
  });

  @override
  State<_PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<_PressableButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      }
          : null,
      onTapCancel:
      enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: (_pressed && enabled) ? widget.scaleDown : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pulsing icon with glow ring (AnimationController loop — no jank)
// ─────────────────────────────────────────────────────────────────────────────

class _PulsingIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;

  const _PulsingIcon({
    required this.icon,
    required this.size,
    required this.color,
  });

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return SizedBox(
          width: widget.size + 32,
          height: widget.size + 32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glow ring
              // Opacity(
              //   opacity: (_opacity.value * 0.25).clamp(0.0, 1.0),
              //   child: Container(
              //     width: widget.size + 28,
              //     height: widget.size + 28,
              //     decoration: BoxDecoration(
              //       shape: BoxShape.circle,
              //       boxShadow: [
              //         BoxShadow(
              //           color: widget.color,
              //           blurRadius: 28,
              //           spreadRadius: 4,
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
              Transform.scale(
                scale: _scale.value,
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: widget.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}