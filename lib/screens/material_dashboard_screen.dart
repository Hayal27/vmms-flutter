import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/material.dart';
import '../services/material_service.dart';
import '../utils/app_theme.dart';
import '../widgets/analytics_card.dart';

class MaterialDashboardScreen extends ConsumerWidget {
  const MaterialDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Material Dashboard'),
        backgroundColor: AppTheme.primaryTeal,
      ),
      body: FutureBuilder<MaterialAnalytics>(
        future: MaterialService.getMaterialAnalytics(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }
          
          final analytics = snapshot.data ?? MaterialAnalytics.empty();
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overview Cards
                _buildOverviewCards(analytics),
                
                const SizedBox(height: 24),
                
                // Status Distribution Chart
                AnalyticsCard(
                  title: 'Status Distribution',
                  child: _buildStatusChart(analytics.statusBreakdown),
                ),
                
                const SizedBox(height: 24),
                
                // Entry vs Dispense Trend
                AnalyticsCard(
                  title: 'Entry vs Dispense Trend',
                  child: _buildTrendChart(analytics),
                ),
                
                const SizedBox(height: 24),
                
                // Top Companies Chart
                if (analytics.topCompanies.isNotEmpty)
                  AnalyticsCard(
                    title: 'Top Companies by Material Count',
                    child: _buildCompaniesChart(analytics.topCompanies),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(MaterialAnalytics analytics) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          'Total Materials',
          analytics.totalMaterials.toString(),
          Icons.inventory,
          AppTheme.primaryTeal,
        ),
        _buildMetricCard(
          'Pending Approvals',
          analytics.pendingApprovals.toString(),
          Icons.pending_actions,
          AppTheme.warningOrange,
        ),
        _buildMetricCard(
          'Approved Today',
          analytics.todayEntries.toString(),
          Icons.check_circle,
          AppTheme.successGreen,
        ),
        _buildMetricCard(
          'Weekly Entries',
          analytics.weeklyEntries.toString(),
          Icons.trending_up,
          AppTheme.infoBlue,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.mediumGray,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChart(List<StatusBreakdown> statusBreakdown) {
    if (statusBreakdown.isEmpty) {
      return const Center(
        child: Text('No status data available'),
      );
    }

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: statusBreakdown.map((status) {
            return PieChartSectionData(
              value: status.percentage,
              title: '${status.percentage.toStringAsFixed(1)}%',
              color: _getStatusColor(status.status),
              radius: 60,
              titleStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  Widget _buildTrendChart(MaterialAnalytics analytics) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: [analytics.totalEntries, analytics.totalDispenses]
              .reduce((a, b) => a > b ? a : b)
              .toDouble() * 1.2,
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: analytics.totalEntries.toDouble(),
                  color: AppTheme.successGreen,
                  width: 20,
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: analytics.totalDispenses.toDouble(),
                  color: AppTheme.errorRed,
                  width: 20,
                ),
              ],
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text('Entries');
                    case 1:
                      return const Text('Dispenses');
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true),
        ),
      ),
    );
  }

  Widget _buildCompaniesChart(List<TopCompany> companies) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: companies.first.count.toDouble() * 1.2,
          barGroups: companies.take(5).map((company) {
            final index = companies.indexOf(company);
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: company.count.toDouble(),
                  color: AppTheme.primaryTeal,
                  width: 20,
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < companies.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        companies[index].name.length > 10
                            ? '${companies[index].name.substring(0, 10)}...'
                            : companies[index].name,
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorRed,
          ),
          const SizedBox(height: 16),
          const Text(
            'Failed to load dashboard',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGray,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mediumGray,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppTheme.warningOrange;
      case 'approved':
        return AppTheme.successGreen;
      case 'rejected':
        return AppTheme.errorRed;
      case 'in_transit':
        return AppTheme.infoBlue;
      case 'delivered':
        return AppTheme.successGreen;
      default:
        return AppTheme.mediumGray;
    }
  }
}
