import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models/app_user.dart';
import '../../data/models/job.dart';
import '../../data/repositories/job_repository.dart';
import '../../data/repositories/user_repository.dart';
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
    repo: ref.read(jobRepositoryProvider),
    auth: ref.read(firebaseAuthProvider),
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

// ── Job streams / futures ─────────────────────────────────

final pendingJobsProvider = StreamProvider<List<Job>>((ref) {
  return ref.read(jobServiceProvider).watchPendingJobs();
});

final myJobsProvider = FutureProvider<List<Job>>((ref) {
  return ref.read(jobServiceProvider).getMyJobsAsCustomer();
});

// ── Current App User ─────────────────────────────────────────

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  return ref.read(userServiceProvider).watchCurrentUser();
});

// ── Location ──────────────────────────────────────────────

class CapturedLocation {
  const CapturedLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String address;
  final double latitude;
  final double longitude;
}

final currentLocationProvider = FutureProvider<CapturedLocation>((ref) async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services are disabled');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw Exception('Location permission denied');
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permission permanently denied');
  }

  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
    ),
  );

  String address = 'Lat: ${position.latitude}, Lng: ${position.longitude}';

  try {
    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      final p = placemarks.first;
      final parts = [
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
        p.country,
      ].where((e) => e != null && e.trim().isNotEmpty).cast<String>().toList();

      if (parts.isNotEmpty) {
        address = parts.join(', ');
      }
    }
  } catch (_) {
    // Fallback to lat/lng string if reverse geocoding fails
  }

  return CapturedLocation(
    address: address,
    latitude: position.latitude,
    longitude: position.longitude,
  );
});
