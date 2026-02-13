// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Material _$MaterialFromJson(Map<String, dynamic> json) => Material(
      id: json['id'] as String,
      name: json['name'] as String,
      tenant: json['tenant'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      priority: json['priority'] as String,
      value: (json['value'] as num).toDouble(),
      recipient: json['recipient'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date'] as String),
      trackingNumber: json['tracking_number'] as String?,
      companyName: json['company_name'] as String?,
      materialName: json['material_name'] as String?,
      tenantId: json['tenant_id'] as String?,
      description: json['description'] as String?,
      materialType: json['material_type'] as String?,
      isGustEntry: json['is_gust_entry'] as bool?,
    );

Map<String, dynamic> _$MaterialToJson(Material instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'tenant': instance.tenant,
      'type': instance.type,
      'status': instance.status,
      'priority': instance.priority,
      'value': instance.value,
      'recipient': instance.recipient,
      'created_at': instance.createdAt.toIso8601String(),
      'due_date': instance.dueDate?.toIso8601String(),
      'tracking_number': instance.trackingNumber,
      'company_name': instance.companyName,
      'material_name': instance.materialName,
      'tenant_id': instance.tenantId,
      'description': instance.description,
      'material_type': instance.materialType,
      'is_gust_entry': instance.isGustEntry,
    };

MaterialAnalytics _$MaterialAnalyticsFromJson(Map<String, dynamic> json) =>
    MaterialAnalytics(
      totalMaterials: (json['total_materials'] as num).toInt(),
      pendingApprovals: (json['pending_approvals'] as num).toInt(),
      approvedMaterials: (json['approved_materials'] as num).toInt(),
      gustMaterials: (json['gust_materials'] as num).toInt(),
      todayEntries: (json['today_entries'] as num).toInt(),
      weeklyEntries: (json['weekly_entries'] as num).toInt(),
      totalEntries: (json['total_entries'] as num).toInt(),
      totalDispenses: (json['total_dispenses'] as num).toInt(),
      todayEntryDispense: EntryDispenseData.fromJson(
          json['today_entry_dispense'] as Map<String, dynamic>),
      weeklyEntryDispense: EntryDispenseData.fromJson(
          json['weekly_entry_dispense'] as Map<String, dynamic>),
      entryDispenseRatio: (json['entry_dispense_ratio'] as num).toDouble(),
      statusBreakdown: (json['status_breakdown'] as List<dynamic>)
          .map((e) => StatusBreakdown.fromJson(e as Map<String, dynamic>))
          .toList(),
      topCompanies: (json['top_companies'] as List<dynamic>)
          .map((e) => TopCompany.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentActivity: (json['recent_activity'] as List<dynamic>)
          .map((e) => RecentActivity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MaterialAnalyticsToJson(MaterialAnalytics instance) =>
    <String, dynamic>{
      'total_materials': instance.totalMaterials,
      'pending_approvals': instance.pendingApprovals,
      'approved_materials': instance.approvedMaterials,
      'gust_materials': instance.gustMaterials,
      'today_entries': instance.todayEntries,
      'weekly_entries': instance.weeklyEntries,
      'total_entries': instance.totalEntries,
      'total_dispenses': instance.totalDispenses,
      'today_entry_dispense': instance.todayEntryDispense,
      'weekly_entry_dispense': instance.weeklyEntryDispense,
      'entry_dispense_ratio': instance.entryDispenseRatio,
      'status_breakdown': instance.statusBreakdown,
      'top_companies': instance.topCompanies,
      'recent_activity': instance.recentActivity,
    };

EntryDispenseData _$EntryDispenseDataFromJson(Map<String, dynamic> json) =>
    EntryDispenseData(
      entries: (json['entries'] as num).toInt(),
      dispenses: (json['dispenses'] as num).toInt(),
    );

Map<String, dynamic> _$EntryDispenseDataToJson(EntryDispenseData instance) =>
    <String, dynamic>{
      'entries': instance.entries,
      'dispenses': instance.dispenses,
    };

StatusBreakdown _$StatusBreakdownFromJson(Map<String, dynamic> json) =>
    StatusBreakdown(
      status: json['status'] as String,
      count: (json['count'] as num).toInt(),
      percentage: (json['percentage'] as num).toDouble(),
    );

Map<String, dynamic> _$StatusBreakdownToJson(StatusBreakdown instance) =>
    <String, dynamic>{
      'status': instance.status,
      'count': instance.count,
      'percentage': instance.percentage,
    };

TopCompany _$TopCompanyFromJson(Map<String, dynamic> json) => TopCompany(
      name: json['name'] as String,
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$TopCompanyToJson(TopCompany instance) =>
    <String, dynamic>{
      'name': instance.name,
      'count': instance.count,
    };

RecentActivity _$RecentActivityFromJson(Map<String, dynamic> json) =>
    RecentActivity(
      id: json['id'] as String,
      type: json['type'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$RecentActivityToJson(RecentActivity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'description': instance.description,
      'timestamp': instance.timestamp.toIso8601String(),
    };
