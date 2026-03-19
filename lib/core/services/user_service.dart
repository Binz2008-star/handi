import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/user_repository.dart';

class UserService {
  UserService({
    required this.repo,
    required this.auth,
  });

  final UserRepository repo;
  final FirebaseAuth auth;

  Future<AppUser?> getCurrentUser() async {
    final user = auth.currentUser;
    if (user == null) return null;
    return await repo.getUser(user.uid);
  }

  Stream<AppUser?> watchCurrentUser() {
    final user = auth.currentUser;
    if (user == null) return Stream.value(null);
    return repo.watchUser(user.uid);
  }

  Future<void> createOrUpdateUser({
    required String phoneNumber,
    required UserRole role,
    String? displayName,
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    final now = DateTime.now();
    final existing = await repo.getUser(user.uid);

    if (existing == null) {
      // Create new user
      final newUser = AppUser(
        uid: user.uid,
        phoneNumber: phoneNumber,
        role: role,
        displayName: displayName,
        createdAt: now,
        updatedAt: now,
      );
      await repo.createUser(newUser);
    } else {
      // Update existing user role/profile
      await repo.updateUser(user.uid, {
        'phoneNumber': phoneNumber,
        'role': role.name,
        if (displayName != null) 'displayName': displayName,
      });
    }
  }

  Future<void> updateProfile({
    String? displayName,
    UserRole? role,
  }) async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (role != null) updates['role'] = role.name;

    if (updates.isNotEmpty) {
      await repo.updateUser(user.uid, updates);
    }
  }
}
