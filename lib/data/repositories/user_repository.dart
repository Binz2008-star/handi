import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

abstract class UserRepository {
  Future<AppUser?> getUser(String uid);
  Future<void> createUser(AppUser user);
  Future<void> updateUser(String uid, Map<String, dynamic> data);
  Stream<AppUser?> watchUser(String uid);
  Future<void> updateUserRole(String uid, String role);
}

class FirebaseUserRepository implements UserRepository {
  FirebaseUserRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  @override
  Future<AppUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  @override
  Future<void> createUser(AppUser user) async {
    await _users.doc(user.uid).set(user.toFirestore());
  }

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update({
      ...data,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> updateUserRole(String uid, String role) async {
    await _users.doc(uid).update({
      'role': role,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }
}
