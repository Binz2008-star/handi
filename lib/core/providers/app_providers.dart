import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_user.dart';
import '../../data/models/captured_location.dart';
import '../../data/models/job.dart';
import '../../data/repositories/job_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/location_service.dart';
import '../services/job_service.dart';
import '../services/user_service.dart';

// ── Firebase providers ────────────────────────────────────

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// ── Repository + Service ──────────────────────────────────

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return FirebaseJobRepository(ref.read(firestoreProvider));
});

final jobServiceProvider = Provider<JobService>((ref) {
  return JobService(
    jobRepository: ref.read(jobRepositoryProvider),
    firebaseAuth: ref.read(firebaseAuthProvider),
  );
});

// ── User Repository + Service ───────────────────────────────

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirebaseUserRepository(ref.read(firestoreProvider));
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService(
    repo: ref.read(userRepositoryProvider),
    auth: ref.read(firebaseAuthProvider),
  );
});

// ── Location Service ───────────────────────────────────────

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

// ── Job streams / futures ─────────────────────────────────

final pendingJobsProvider = StreamProvider<List<Job>>((ref) {
  return ref.read(jobServiceProvider).watchPendingJobs();
});

final myJobsProvider = FutureProvider<List<Job>>((ref) {
  return ref.read(jobServiceProvider).getMyJobsAsCustomer();
});

final jobStreamProvider = StreamProvider.family<Job, String>((ref, jobId) {
  final repo = ref.watch(jobRepositoryProvider);
  return repo.watchJob(jobId);
});

// ── Current App User ─────────────────────────────────────────

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  return ref.read(userServiceProvider).watchCurrentUser();
});

// ── Location ──────────────────────────────────────────────

final currentLocationProvider = FutureProvider<CapturedLocation>((ref) async {
  final locationService = ref.read(locationServiceProvider);

  try {
    final (address, lat, lng) = await locationService.getCurrentAddress();

    return CapturedLocation(
      address: address,
      latitude: lat,
      longitude: lng,
    );
  } catch (e) {
    if (e is LocationException) {
      throw e.message;
    }
    throw 'Location service unavailable: ${e.toString()}';
  }
});
