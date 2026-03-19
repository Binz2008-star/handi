import 'package:equatable/equatable.dart';

enum JobStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}

enum JobCategory {
  cleaning,
  acMaintenance,
  plumbing,
  electrical,
  elderAssistance,
  handyman,
  other,
}

class Job extends Equatable {
  final String id;
  final JobCategory category;
  final DateTime scheduledTime;
  final String address;
  final JobStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final String? customerId;
  final String? providerId;

  const Job({
    required this.id,
    required this.category,
    required this.scheduledTime,
    required this.address,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.customerId,
    this.providerId,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as String,
      category: _categoryFromString(json['category'] as String),
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      address: json['address'] as String,
      status: _statusFromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      notes: json['notes'] as String?,
      customerId: json['customerId'] as String?,
      providerId: json['providerId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': categoryKey,
        'scheduledTime': scheduledTime.toIso8601String(),
        'address': address,
        'status': statusKey,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'notes': notes,
        'customerId': customerId,
        'providerId': providerId,
      };

  Job copyWith({
    String? id,
    JobCategory? category,
    DateTime? scheduledTime,
    String? address,
    JobStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? customerId,
    String? providerId,
  }) {
    return Job(
      id: id ?? this.id,
      category: category ?? this.category,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      address: address ?? this.address,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
    );
  }

  @override
  List<Object?> get props => [
        id, category, scheduledTime, address, status,
        createdAt, updatedAt, notes, customerId, providerId,
      ];

  // ── Display helpers ─────────────────────────────────────

  String get categoryDisplayName {
    switch (category) {
      case JobCategory.cleaning:
        return 'Cleaning';
      case JobCategory.acMaintenance:
        return 'AC Maintenance';
      case JobCategory.plumbing:
        return 'Plumbing';
      case JobCategory.electrical:
        return 'Electrical';
      case JobCategory.elderAssistance:
        return 'Elder Assistance';
      case JobCategory.handyman:
        return 'Handyman';
      case JobCategory.other:
        return 'Other';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case JobStatus.pending:
        return 'Pending';
      case JobStatus.confirmed:
        return 'Confirmed';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get categoryKey {
    switch (category) {
      case JobCategory.cleaning:
        return 'cleaning';
      case JobCategory.acMaintenance:
        return 'ac_maintenance';
      case JobCategory.plumbing:
        return 'plumbing';
      case JobCategory.electrical:
        return 'electrical';
      case JobCategory.elderAssistance:
        return 'elder_assistance';
      case JobCategory.handyman:
        return 'handyman';
      case JobCategory.other:
        return 'other';
    }
  }

  String get statusKey {
    switch (status) {
      case JobStatus.pending:
        return 'pending';
      case JobStatus.confirmed:
        return 'confirmed';
      case JobStatus.inProgress:
        return 'in_progress';
      case JobStatus.completed:
        return 'completed';
      case JobStatus.cancelled:
        return 'cancelled';
    }
  }

  bool get isUpcoming => scheduledTime.isAfter(DateTime.now());
  bool get canBeCancelled =>
      status == JobStatus.pending || status == JobStatus.confirmed;

  // ── Validation helpers ──────────────────────────────────

  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) return 'Address is required';
    if (value.trim().length < 10) return 'Please enter a complete address';
    return null;
  }

  static String? validateScheduledTime(DateTime? value) {
    if (value == null) return 'Please select a date and time';
    if (value.isBefore(DateTime.now().add(const Duration(hours: 2)))) {
      return 'Booking must be at least 2 hours in advance';
    }
    if (value.isAfter(DateTime.now().add(const Duration(days: 90)))) {
      return 'Booking cannot be more than 90 days ahead';
    }
    return null;
  }

  // ── Private enum parsers ────────────────────────────────

  static JobCategory _categoryFromString(String value) {
    switch (value) {
      case 'cleaning':
        return JobCategory.cleaning;
      case 'ac_maintenance':
        return JobCategory.acMaintenance;
      case 'plumbing':
        return JobCategory.plumbing;
      case 'electrical':
        return JobCategory.electrical;
      case 'elder_assistance':
        return JobCategory.elderAssistance;
      case 'handyman':
        return JobCategory.handyman;
      default:
        return JobCategory.other;
    }
  }

  static JobStatus _statusFromString(String value) {
    switch (value) {
      case 'pending':
        return JobStatus.pending;
      case 'confirmed':
        return JobStatus.confirmed;
      case 'in_progress':
        return JobStatus.inProgress;
      case 'completed':
        return JobStatus.completed;
      case 'cancelled':
        return JobStatus.cancelled;
      default:
        return JobStatus.pending;
    }
  }
}
