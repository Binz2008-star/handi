import 'package:cloud_firestore/cloud_firestore.dart';

enum JobStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
}

class Job {
  const Job({
    required this.id,
    required this.customerId,
    required this.workerId,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.scheduledAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String customerId;
  final String? workerId;
  final String category;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime scheduledAt;
  final JobStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Job copyWith({
    String? id,
    String? customerId,
    String? workerId,
    String? category,
    String? address,
    double? latitude,
    double? longitude,
    DateTime? scheduledAt,
    JobStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Job(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      workerId: workerId ?? this.workerId,
      category: category ?? this.category,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'customerId': customerId,
      'workerId': workerId,
      'category': category,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory Job.fromFirestore(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    return Job(
      id: (data['id'] as String?) ?? doc.id,
      customerId: data['customerId'] as String,
      workerId: data['workerId'] as String?,
      category: data['category'] as String,
      address: (data['address'] as String?) ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      scheduledAt: (data['scheduledAt'] as Timestamp).toDate(),
      status: JobStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => JobStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  factory Job.fromDocumentSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Job document does not exist');
    }

    return Job(
      id: (data['id'] as String?) ?? doc.id,
      customerId: data['customerId'] as String,
      workerId: data['workerId'] as String?,
      category: data['category'] as String,
      address: (data['address'] as String?) ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      scheduledAt: (data['scheduledAt'] as Timestamp).toDate(),
      status: JobStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => JobStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  String get statusDisplayName {
    switch (status) {
      case JobStatus.pending:
        return 'Pending';
      case JobStatus.accepted:
        return 'Accepted';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get canBeCancelled => status == JobStatus.pending;
}
