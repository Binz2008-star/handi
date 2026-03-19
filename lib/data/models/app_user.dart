import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  customer,
  worker,
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.phoneNumber,
    required this.role,
    this.displayName,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  final String uid;
  final String phoneNumber;
  final UserRole role;
  final String? displayName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  AppUser copyWith({
    String? uid,
    String? phoneNumber,
    UserRole? role,
    String? displayName,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'role': role.name,
      'displayName': displayName,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AppUser(
      uid: data['uid'] as String,
      phoneNumber: data['phoneNumber'] as String,
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => UserRole.customer,
      ),
      displayName: data['displayName'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  String get roleDisplayName {
    switch (role) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.worker:
        return 'Worker';
    }
  }

  bool get isCustomer => role == UserRole.customer;
  bool get isWorker => role == UserRole.worker;
}
