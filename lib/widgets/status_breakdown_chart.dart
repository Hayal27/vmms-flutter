import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/material.dart';
import '../utils/app_theme.dart';

class StatusBreakdownChart extends StatelessWidget {
  final List<StatusBreakdown> statusBreakdown;

  const StatusBreakdownChart({
    super.key,
    required this.statusBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    if (statusBreakdown.isEmpty) {
      return const Center(
        child: Text(
          'No status data available',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 14,
          ),
        ),
      );
    }

    return Column(
      children: [
        // Progress Bars
        ...statusBreakdown.map((status) => _buildStatusBar(status)),
        
        const SizedBox(height: 16),
        
        // Pie Chart (if more than one status)
        if (statusBreakdown.length > 1)
          SizedBox(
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
          ),
      ],
    );
  }

  Widget _buildStatusBar(StatusBreakdown status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getStatusColor(status.status),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getStatusDisplayName(status.status),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    status.count.toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '(${status.percentage.toStringAsFixed(1)}%)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: status.percentage / 100,
            backgroundColor: const Color(0xFFF3F4F6),
            valueColor: AlwaysStoppedAnimation<Color>(
              _getStatusColor(status.status),
            ),
            minHeight: 6,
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
      case 'checked_out':
        return AppTheme.infoBlue;
      case 'returned':
        return AppTheme.mediumGray;
      case 'overdue':
        return AppTheme.errorRed;
      case 'damaged':
        return AppTheme.errorRed;
      case 'lost':
        return AppTheme.errorRed;
      default:
        return AppTheme.mediumGray;
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending Approval';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'in_transit':
        return 'In Transit';
      case 'delivered':
        return 'Delivered';
      case 'checked_out':
        return 'Checked Out';
      case 'returned':
        return 'Returned';
      case 'overdue':
        return 'Overdue';
      case 'damaged':
        return 'Damaged';
      case 'lost':
        return 'Lost';
      default:
        return status.toUpperCase();
    }
  }
}
