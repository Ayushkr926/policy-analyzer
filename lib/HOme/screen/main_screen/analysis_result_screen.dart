import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/analysis_models.dart';

class _T {
  static const bg = Color(0xFF06090F);
  static const surface = Color(0xFF10141D);
  static const surfaceHigh = Color(0xFF1C222D);
  static const orange = Color(0xFFFF6B1A);
  static const orangeLight = Color(0xFFFF8C4A);
  static const blue = Color(0xFF3498DB);
  static const textPrimary = Color(0xFFF0F2F8);
  static const textSecondary = Color(0xFF8A92A8);
  static const cardBorder = Color(0xFF2A3045);
  static const success = Color(0xFF22C87A);
  static const error = Color(0xFFFF4D4D);
  static const warning = Color(0xFFFFC107);
}

class AnalysisResultScreen extends StatefulWidget {
  final PolicyAnalysis analysis;

  const AnalysisResultScreen({super.key, required this.analysis});

  @override
  State<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends State<AnalysisResultScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedScenarioIndex = 1; // Default to Base Case

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
    _tabController.addListener(() {
      setState(() {
        _selectedScenarioIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentScenario = widget.analysis.scenarios[_selectedScenarioIndex];

    return Scaffold(
      backgroundColor: _T.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Advanced Policy Intel', style: TextStyle(color: _T.textPrimary, fontWeight: FontWeight.w900, fontSize: 20)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickSummary(),
            const SizedBox(height: 24),
            _buildScenarioSelector(),
            const SizedBox(height: 24),
            _buildMainMetrics(currentScenario),
            const SizedBox(height: 24),
            const Text('Debt vs GDP Trend (5Y)', style: TextStyle(color: _T.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildLineChart(currentScenario),
            const SizedBox(height: 24),
            const Text('Sector-wise Impact', style: TextStyle(color: _T.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSectorChart(),
            const SizedBox(height: 24),
            const Text('Comparative Scenario Impact', style: TextStyle(color: _T.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildBarChart(),
            const SizedBox(height: 24),
            const Text('Strategic Insights', style: TextStyle(color: _T.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...widget.analysis.insights.map((i) => _InsightCard(insight: i)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _T.cardBorder),
        gradient: LinearGradient(
          colors: [_T.surfaceHigh, _T.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getRiskColor(widget.analysis.riskLevel).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _getRiskColor(widget.analysis.riskLevel).withOpacity(0.3)),
                ),
                child: Text(
                  widget.analysis.riskLevel.toUpperCase(),
                  style: TextStyle(color: _getRiskColor(widget.analysis.riskLevel), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(widget.analysis.summary, style: const TextStyle(color: _T.textPrimary, fontSize: 15, height: 1.6, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildScenarioSelector() {
    return Container(
      height: 45,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: _T.surfaceHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _T.orange.withOpacity(0.3)),
        ),
        labelColor: _T.orange,
        unselectedLabelColor: _T.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: 'Best'),
          Tab(text: 'Base'),
          Tab(text: 'Worst'),
        ],
      ),
    );
  }

  Widget _buildMainMetrics(ProjectScenario scenario) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _MetricTile(label: 'GDP Growth', value: '${scenario.gdpImpact > 0 ? "+" : ""}${scenario.gdpImpact}%', icon: Icons.trending_up, color: _T.success)),
            const SizedBox(width: 16),
            Expanded(child: _MetricTile(label: 'Net Debt', value: '${scenario.debtImpact > 0 ? "+" : ""}${scenario.debtImpact}%', icon: Icons.account_balance, color: _T.error)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _MetricTile(label: 'Avg Inflation', value: '${scenario.inflationImpact}%', icon: Icons.payments, color: _T.warning)),
            const SizedBox(width: 16),
            Expanded(child: _MetricTile(label: 'Risk Score', value: '${scenario.riskScore}', icon: Icons.security, color: _T.blue)),
          ],
        ),
      ],
    );
  }

  Widget _buildLineChart(ProjectScenario scenario) {
    if (scenario.timeline.isEmpty) return const SizedBox.shrink();
    
    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(10, 24, 20, 10),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _T.cardBorder),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: _T.cardBorder, strokeWidth: 1)),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int year = value.toInt();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text('$year', style: const TextStyle(color: _T.textSecondary, fontSize: 10)),
                  );
                },
                interval: 1,
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (value, meta) => Text('${value.toInt()}%', style: const TextStyle(color: _T.textSecondary, fontSize: 10)))),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: scenario.timeline.map((e) => FlSpot(e.year.toDouble(), e.gdp)).toList(),
              isCurved: true,
              color: _T.success,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: _T.success.withOpacity(0.1)),
            ),
            LineChartBarData(
              spots: scenario.timeline.map((e) => FlSpot(e.year.toDouble(), e.debt / 10)).toList(), // Scaled for visibility
              isCurved: true,
              color: _T.error,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: _T.error.withOpacity(0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectorChart() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: widget.analysis.sectorImpacts.map((e) {
                  Color color = _T.blue;
                  if (e.outlook == 'Positive') color = _T.success;
                  if (e.outlook == 'Negative') color = _T.error;
                  return PieChartSectionData(
                    color: color,
                    value: (e.score.abs() + 1), // Avoid 0
                    title: '',
                    radius: 20,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.analysis.sectorImpacts.take(4).map((e) => Padding(
                padding: const EdgeInsets.all(4.0),
                child: Row(
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: e.outlook == 'Positive' ? _T.success : (e.outlook == 'Negative' ? _T.error : _T.blue), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.sector, style: const TextStyle(color: _T.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Peak Impact Comparison (%)', style: TextStyle(color: _T.textSecondary, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 10,
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(color: _T.textSecondary, fontWeight: FontWeight.bold, fontSize: 12);
                        switch (value.toInt()) {
                          case 0: return const Text('BEST', style: style);
                          case 1: return const Text('BASE', style: style);
                          case 2: return const Text('WORST', style: style);
                          default: return const Text('');
                        }
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (value, meta) => Text('${value.toInt()}', style: const TextStyle(color: _T.textSecondary, fontSize: 10)))),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (value) => FlLine(color: _T.cardBorder, strokeWidth: 1)),
                borderData: FlBorderData(show: false),
                barGroups: [
                   _makeGroupData(0, widget.analysis.scenarios[0].gdpImpact, widget.analysis.scenarios[0].debtImpact.abs() / 5),
                   _makeGroupData(1, widget.analysis.scenarios[1].gdpImpact, widget.analysis.scenarios[1].debtImpact.abs() / 5),
                   _makeGroupData(2, widget.analysis.scenarios[2].gdpImpact, widget.analysis.scenarios[2].debtImpact.abs() / 5),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(label: 'GDP Growth', color: _T.success),
              const SizedBox(width: 20),
              _Legend(label: 'Debt Load', color: _T.error),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y1, double y2) {
    return BarChartGroupData(
      barsSpace: 4,
      x: x,
      barRods: [
        BarChartRodData(toY: y1, color: _T.success, width: 12, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: y2, color: _T.error, width: 12, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  Color _getRiskColor(String level) {
    switch (level.toLowerCase()) {
      case 'low': return _T.success;
      case 'medium': return _T.warning;
      case 'high': return _T.error;
      case 'critical': return _T.error;
      default: return _T.textSecondary;
    }
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: _T.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final PolicyInsight insight;
  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    Color color = _T.blue;
    if (insight.type == 'pros') color = _T.success;
    if (insight.type == 'cons') color = _T.error;
    if (insight.type == 'risk') color = _T.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _T.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _T.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(_getIcon(insight.type), color: color, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(insight.description, style: const TextStyle(color: _T.textSecondary, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'pros': return Icons.trending_up;
      case 'cons': return Icons.trending_down;
      case 'risk': return Icons.warning_amber_rounded;
      case 'future': return Icons.auto_awesome;
      default: return Icons.info_outline;
    }
  }
}

class _Legend extends StatelessWidget {
  final String label;
  final Color color;
  const _Legend({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: _T.textSecondary, fontSize: 12)),
      ],
    );
  }
}
