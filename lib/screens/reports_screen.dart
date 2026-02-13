import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/material.dart' as models;
import '../services/material_service.dart';
import '../utils/app_theme.dart';
import '../widgets/analytics_card.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    
    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: AppTheme.primaryTeal,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Materials', icon: Icon(Icons.inventory)),
            Tab(text: 'Trends', icon: Icon(Icons.trending_up)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _selectDateRange,
            icon: const Icon(Icons.date_range),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Range Display
          if (_selectedDateRange != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppTheme.primaryTeal.withOpacity(0.1),
              child: Text(
                'Period: ${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryTeal,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildMaterialsTab(),
                _buildTrendsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return FutureBuilder<MaterialAnalytics>(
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
            children: [
              // Key Metrics
              GridView.count(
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
                    'Approved Materials',
                    analytics.approvedMaterials.toString(),
                    Icons.check_circle,
                    AppTheme.successGreen,
                  ),
                  _buildMetricCard(
                    'Guest Materials',
                    analytics.gustMaterials.toString(),
                    Icons.person_add,
                    AppTheme.infoBlue,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Status Distribution
              AnalyticsCard(
                title: 'Material Status Distribution',
                child: _buildStatusPieChart(analytics.statusBreakdown),
              ),
              
              const SizedBox(height: 24),
              
              // Recent Activity
              AnalyticsCard(
                title: 'Recent Activity',
                child: _buildRecentActivity(analytics.recentActivity),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMaterialsTab() {
    return FutureBuilder<List<models.Material>>(
      future: MaterialService.getAllMaterials().then((response) => response.data),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }
        
        final materials = snapshot.data ?? [];
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Materials by Category
              AnalyticsCard(
                title: 'Materials by Category',
                child: _buildCategoryChart(materials),
              ),
              
              const SizedBox(height: 24),
              
              // Materials by Priority
              AnalyticsCard(
                title: 'Materials by Priority',
                child: _buildPriorityChart(materials),
              ),
              
              const SizedBox(height: 24),
              
              // Top Companies
              AnalyticsCard(
                title: 'Top Companies by Material Count',
                child: _buildTopCompaniesList(materials),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendsTab() {
    return FutureBuilder<List<models.Material>>(
      future: MaterialService.getAllMaterials().then((response) => response.data),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error.toString());
        }
        
        final materials = snapshot.data ?? [];
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Daily Submissions Trend
              AnalyticsCard(
                title: 'Daily Material Submissions',
                child: _buildDailyTrendChart(materials),
              ),
              
              const SizedBox(height: 24),
              
              // Weekly Comparison
              AnalyticsCard(
                title: 'Weekly Comparison',
                child: _buildWeeklyComparisonChart(materials),
              ),
              
              const SizedBox(height: 24),
              
              // Performance Metrics
              AnalyticsCard(
                title: 'Performance Metrics',
                child: _buildPerformanceMetrics(materials),
              ),
            ],
          ),
        );
      },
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

  Widget _buildStatusPieChart(List<StatusBreakdown> statusBreakdown) {
    if (statusBreakdown.isEmpty) {
      return const Center(child: Text('No status data available'));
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

  Widget _buildRecentActivity(List<RecentActivity> activities) {
    if (activities.isEmpty) {
      return const Center(child: Text('No recent activity'));
    }

    return Column(
      children: activities.take(5).map((activity) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: _getStatusColor(activity.type).withOpacity(0.1),
            child: Icon(
              _getActivityIcon(activity.type),
              color: _getStatusColor(activity.type),
              size: 20,
            ),
          ),
          title: Text(
            activity.description,
            style: const TextStyle(fontSize: 14),
          ),
          subtitle: Text(
            _formatDateTime(activity.timestamp),
            style: const TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryChart(List<models.Material> materials) {
    final categoryCount = <String, int>{};
    for (final material in materials) {
      categoryCount[material.type] = (categoryCount[material.type] ?? 0) + 1;
    }

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: categoryCount.values.isNotEmpty 
              ? categoryCount.values.reduce((a, b) => a > b ? a : b).toDouble() * 1.2
              : 10,
          barGroups: categoryCount.entries.map((entry) {
            final index = categoryCount.keys.toList().indexOf(entry.key);
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: entry.value.toDouble(),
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
                  final categories = categoryCount.keys.toList();
                  final index = value.toInt();
                  if (index >= 0 && index < categories.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        categories[index].length > 8
                            ? '${categories[index].substring(0, 8)}...'
                            : categories[index],
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: true),
        ),
      ),
    );
  }

  Widget _buildPriorityChart(List<models.Material> materials) {
    final priorityCount = <String, int>{};
    for (final material in materials) {
      priorityCount[material.priority] = (priorityCount[material.priority] ?? 0) + 1;
    }

    return Column(
      children: priorityCount.entries.map((entry) {
        final percentage = materials.isNotEmpty 
            ? (entry.value / materials.length * 100)
            : 0.0;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  entry.key.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getPriorityColor(entry.key),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTopCompaniesList(List<models.Material> materials) {
    final companyCount = <String, int>{};
    for (final material in materials) {
      final company = material.companyName ?? material.tenant;
      companyCount[company] = (companyCount[company] ?? 0) + 1;
    }

    final sortedCompanies = companyCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sortedCompanies.take(5).map((entry) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryTeal.withOpacity(0.1),
            child: Text(
              entry.key.isNotEmpty ? entry.key[0].toUpperCase() : 'C',
              style: const TextStyle(
                color: AppTheme.primaryTeal,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(entry.key),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              entry.value.toString(),
              style: const TextStyle(
                color: AppTheme.primaryTeal,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDailyTrendChart(List<models.Material> materials) {
    // Group materials by day for the last 7 days
    final now = DateTime.now();
    final dailyData = <DateTime, int>{};
    
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailyData[date] = 0;
    }
    
    for (final material in materials) {
      final materialDate = DateTime(
        material.createdAt.year,
        material.createdAt.month,
        material.createdAt.day,
      );
      if (dailyData.containsKey(materialDate)) {
        dailyData[materialDate] = dailyData[materialDate]! + 1;
      }
    }

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final dates = dailyData.keys.toList();
                  final index = value.toInt();
                  if (index >= 0 && index < dates.length) {
                    return Text(
                      '${dates[index].day}/${dates[index].month}',
                      style: const TextStyle(fontSize: 10),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: dailyData.entries.map((entry) {
                final index = dailyData.keys.toList().indexOf(entry.key);
                return FlSpot(index.toDouble(), entry.value.toDouble());
              }).toList(),
              isCurved: true,
              color: AppTheme.primaryTeal,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyComparisonChart(List<models.Material> materials) {
    // Simple weekly comparison - current week vs previous week
    final now = DateTime.now();
    final currentWeekStart = now.subtract(Duration(days: now.weekday - 1));
    final previousWeekStart = currentWeekStart.subtract(const Duration(days: 7));
    
    int currentWeekCount = 0;
    int previousWeekCount = 0;
    
    for (final material in materials) {
      if (material.createdAt.isAfter(currentWeekStart)) {
        currentWeekCount++;
      } else if (material.createdAt.isAfter(previousWeekStart) && 
                 material.createdAt.isBefore(currentWeekStart)) {
        previousWeekCount++;
      }
    }

    return Row(
      children: [
        Expanded(
          child: _buildWeekCard('Current Week', currentWeekCount, AppTheme.primaryTeal),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildWeekCard('Previous Week', previousWeekCount, AppTheme.mediumGray),
        ),
      ],
    );
  }

  Widget _buildWeekCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics(List<models.Material> materials) {
    final approvedCount = materials.where((m) => m.status == 'approved').length;
    final rejectedCount = materials.where((m) => m.status == 'rejected').length;
    final pendingCount = materials.where((m) => m.status == 'pending').length;
    
    final approvalRate = materials.isNotEmpty 
        ? (approvedCount / materials.length * 100)
        : 0.0;
    
    return Column(
      children: [
        _buildMetricRow('Approval Rate', '${approvalRate.toStringAsFixed(1)}%', AppTheme.successGreen),
        _buildMetricRow('Total Processed', '${approvedCount + rejectedCount}', AppTheme.infoBlue),
        _buildMetricRow('Pending Items', pendingCount.toString(), AppTheme.warningOrange),
        _buildMetricRow('Average Processing Time', '2.3 hours', AppTheme.primaryTeal),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.darkGray,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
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
            'Failed to load reports',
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

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppTheme.warningOrange;
      case 'urgent':
        return AppTheme.errorRed;
      case 'low':
        return AppTheme.mediumGray;
      default:
        return AppTheme.infoBlue;
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.info;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${_formatDate(dateTime)} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
