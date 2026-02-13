import 'package:json_annotation/json_annotation.dart';

part 'material.g.dart';

@JsonSerializable()
class Material {
  final String id;
  final String name;
  final String tenant;
  final String type;
  final String status;
  final String priority;
  final double value;
  final String recipient;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'due_date')
  final DateTime? dueDate;
  @JsonKey(name: 'tracking_number')
  final String? trackingNumber;
  @JsonKey(name: 'company_name')
  final String? companyName;
  @JsonKey(name: 'material_name')
  final String? materialName;
  @JsonKey(name: 'tenant_id')
  final String? tenantId;
  final String? description;
  @JsonKey(name: 'material_type')
  final String? materialType;
  @JsonKey(name: 'is_gust_entry')
  final bool? isGustEntry;

  Material({
    required this.id,
    required this.name,
    required this.tenant,
    required this.type,
    required this.status,
    required this.priority,
    required this.value,
    required this.recipient,
    required this.createdAt,
    this.dueDate,
    this.trackingNumber,
    this.companyName,
    this.materialName,
    this.tenantId,
    this.description,
    this.materialType,
    this.isGustEntry,
  });

  factory Material.fromJson(Map<String, dynamic> json) => _$MaterialFromJson(json);
  Map<String, dynamic> toJson() => _$MaterialToJson(this);

  String get displayName => materialName ?? name;
  String get displayCompany => companyName ?? tenant;
  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!);
  bool get isGuestEntry => isGustEntry ?? false;

  Material copyWith({
    String? id,
    String? name,
    String? tenant,
    String? type,
    String? status,
    String? priority,
    double? value,
    String? recipient,
    DateTime? createdAt,
    DateTime? dueDate,
    String? trackingNumber,
    String? companyName,
    String? materialName,
    String? tenantId,
    String? description,
    String? materialType,
    bool? isGustEntry,
  }) {
    return Material(
      id: id ?? this.id,
      name: name ?? this.name,
      tenant: tenant ?? this.tenant,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      value: value ?? this.value,
      recipient: recipient ?? this.recipient,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      companyName: companyName ?? this.companyName,
      materialName: materialName ?? this.materialName,
      tenantId: tenantId ?? this.tenantId,
      description: description ?? this.description,
      materialType: materialType ?? this.materialType,
      isGustEntry: isGustEntry ?? this.isGustEntry,
    );
  }
}

@JsonSerializable()
class MaterialAnalytics {
  @JsonKey(name: 'total_materials')
  final int totalMaterials;
  @JsonKey(name: 'pending_approvals')
  final int pendingApprovals;
  @JsonKey(name: 'approved_materials')
  final int approvedMaterials;
  @JsonKey(name: 'gust_materials')
  final int gustMaterials;
  @JsonKey(name: 'today_entries')
  final int todayEntries;
  @JsonKey(name: 'weekly_entries')
  final int weeklyEntries;
  @JsonKey(name: 'total_entries')
  final int totalEntries;
  @JsonKey(name: 'total_dispenses')
  final int totalDispenses;
  @JsonKey(name: 'today_entry_dispense')
  final EntryDispenseData todayEntryDispense;
  @JsonKey(name: 'weekly_entry_dispense')
  final EntryDispenseData weeklyEntryDispense;
  @JsonKey(name: 'entry_dispense_ratio')
  final double entryDispenseRatio;
  @JsonKey(name: 'status_breakdown')
  final List<StatusBreakdown> statusBreakdown;
  @JsonKey(name: 'top_companies')
  final List<TopCompany> topCompanies;
  @JsonKey(name: 'recent_activity')
  final List<RecentActivity> recentActivity;

  MaterialAnalytics({
    required this.totalMaterials,
    required this.pendingApprovals,
    required this.approvedMaterials,
    required this.gustMaterials,
    required this.todayEntries,
    required this.weeklyEntries,
    required this.totalEntries,
    required this.totalDispenses,
    required this.todayEntryDispense,
    required this.weeklyEntryDispense,
    required this.entryDispenseRatio,
    required this.statusBreakdown,
    required this.topCompanies,
    required this.recentActivity,
  });

  factory MaterialAnalytics.fromJson(Map<String, dynamic> json) => _$MaterialAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$MaterialAnalyticsToJson(this);

  factory MaterialAnalytics.empty() {
    return MaterialAnalytics(
      totalMaterials: 0,
      pendingApprovals: 0,
      approvedMaterials: 0,
      gustMaterials: 0,
      todayEntries: 0,
      weeklyEntries: 0,
      totalEntries: 0,
      totalDispenses: 0,
      todayEntryDispense: EntryDispenseData(entries: 0, dispenses: 0),
      weeklyEntryDispense: EntryDispenseData(entries: 0, dispenses: 0),
      entryDispenseRatio: 0,
      statusBreakdown: [],
      topCompanies: [],
      recentActivity: [],
    );
  }
}

@JsonSerializable()
class EntryDispenseData {
  final int entries;
  final int dispenses;

  EntryDispenseData({
    required this.entries,
    required this.dispenses,
  });

  factory EntryDispenseData.fromJson(Map<String, dynamic> json) => _$EntryDispenseDataFromJson(json);
  Map<String, dynamic> toJson() => _$EntryDispenseDataToJson(this);
}

@JsonSerializable()
class StatusBreakdown {
  final String status;
  final int count;
  final double percentage;

  StatusBreakdown({
    required this.status,
    required this.count,
    required this.percentage,
  });

  factory StatusBreakdown.fromJson(Map<String, dynamic> json) => _$StatusBreakdownFromJson(json);
  Map<String, dynamic> toJson() => _$StatusBreakdownToJson(this);
}

@JsonSerializable()
class TopCompany {
  final String name;
  final int count;

  TopCompany({
    required this.name,
    required this.count,
  });

  factory TopCompany.fromJson(Map<String, dynamic> json) => _$TopCompanyFromJson(json);
  Map<String, dynamic> toJson() => _$TopCompanyToJson(this);
}

@JsonSerializable()
class RecentActivity {
  final String id;
  final String type;
  final String description;
  final DateTime timestamp;

  RecentActivity({
    required this.id,
    required this.type,
    required this.description,
    required this.timestamp,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) => _$RecentActivityFromJson(json);
  Map<String, dynamic> toJson() => _$RecentActivityToJson(this);
}
