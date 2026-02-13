import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import '../models/material.dart' as models;
import '../navigation/app_router.dart';
import '../services/material_service.dart';
import '../utils/app_theme.dart';
import '../widgets/material_card.dart';

final materialsProvider = FutureProvider<List<models.Material>>((ref) async {
  final response = await MaterialService.getAllMaterials();
  return response.data;
});

class MaterialsListScreen extends ConsumerStatefulWidget {
  const MaterialsListScreen({super.key});

  @override
  ConsumerState<MaterialsListScreen> createState() => _MaterialsListScreenState();
}

class _MaterialsListScreenState extends ConsumerState<MaterialsListScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'all';
  String _sortBy = 'created_at';
  bool _sortAscending = false;

  final List<String> _statusFilters = [
    'all',
    'pending',
    'approved',
    'rejected',
    'in_transit',
    'delivered',
    'overdue',
  ];

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(materialsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Materials'),
        actions: [
          IconButton(
            onPressed: () => AppNavigation.goToGuestRegistration(context),
            icon: const Icon(Icons.add),
          ),
          IconButton(
            onPressed: () => AppNavigation.goToMaterialDashboard(context),
            icon: Icon(MdiIcons.chartBox),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search materials...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                
                const SizedBox(height: 12),
                
                // Filter and Sort Row
                Row(
                  children: [
                    // Status Filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: _statusFilters.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(_getStatusDisplayName(status)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value!;
                          });
                        },
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // Sort Button
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _sortAscending = !_sortAscending;
                        });
                      },
                      icon: Icon(
                        _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 16,
                      ),
                      label: const Text('Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Materials List
          Expanded(
            child: materialsAsync.when(
              data: (materials) {
                final filteredMaterials = _filterAndSortMaterials(materials);
                
                if (filteredMaterials.isEmpty) {
                  return _buildEmptyState();
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(materialsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredMaterials.length,
                    itemBuilder: (context, index) {
                      return MaterialCard(
                        material: filteredMaterials[index],
                        onTap: () => _showMaterialDetails(filteredMaterials[index]),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => _buildErrorState(error),
            ),
          ),
        ],
      ),
    );
  }

  List<models.Material> _filterAndSortMaterials(List<models.Material> materials) {
    var filtered = materials.where((material) {
      // Search filter
      final matchesSearch = _searchQuery.isEmpty ||
          material.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          material.displayCompany.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          material.recipient.toLowerCase().contains(_searchQuery.toLowerCase());
      
      // Status filter
      final matchesStatus = _selectedStatus == 'all' || material.status == _selectedStatus;
      
      return matchesSearch && matchesStatus;
    }).toList();

    // Sort
    filtered.sort((a, b) {
      int comparison = a.createdAt.compareTo(b.createdAt);
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            MdiIcons.cubeOutline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'No materials found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.mediumGray,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.mediumGray,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => AppNavigation.goToGuestRegistration(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Material'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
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
            'Failed to load materials',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGray,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.mediumGray,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(materialsProvider);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showMaterialDetails(models.Material material) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MaterialDetailsSheet(material: material),
    );
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'all':
        return 'All Status';
      case 'pending':
        return 'Pending';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'in_transit':
        return 'In Transit';
      case 'delivered':
        return 'Delivered';
      case 'overdue':
        return 'Overdue';
      default:
        return status.toUpperCase();
    }
  }
}

class MaterialDetailsSheet extends StatelessWidget {
  final Material material;

  const MaterialDetailsSheet({
    super.key,
    required this.material,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    material.displayName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Material ID', material.id),
                  _buildDetailRow('Company', material.displayCompany),
                  _buildDetailRow('Type', material.type),
                  _buildDetailRow('Status', material.status),
                  _buildDetailRow('Priority', material.priority),
                  _buildDetailRow('Recipient', material.recipient),
                  _buildDetailRow('Created', _formatDate(material.createdAt)),
                  if (material.dueDate != null)
                    _buildDetailRow('Due Date', _formatDate(material.dueDate!)),
                  if (material.description != null)
                    _buildDetailRow('Description', material.description!),
                  if (material.trackingNumber != null)
                    _buildDetailRow('Tracking Number', material.trackingNumber!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.mediumGray,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
