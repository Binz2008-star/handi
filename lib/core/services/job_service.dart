import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/job.dart';
import '../../data/repositories/job_repository.dart';

class JobService {
  JobService({
    required JobRepository jobRepository,
    required FirebaseAuth firebaseAuth,
  })  : _jobRepository = jobRepository,
        _firebaseAuth = firebaseAuth;

  final JobRepository _jobRepository;
  final FirebaseAuth _firebaseAuth;

  Future<void> createBooking({
    required String category,
    required DateTime scheduledAt,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Not logged in');
    }

    if (category.trim().isEmpty) {
      throw ArgumentError('Category is required');
    }
    if (address.trim().isEmpty) {
      throw ArgumentError('Address is required');
    }
    if (scheduledAt.isBefore(DateTime.now())) {
      throw ArgumentError('Scheduled time must be in the future');
    }
    if (latitude < -90 || latitude > 90) {
      throw ArgumentError('Invalid latitude');
    }
    if (longitude < -180 || longitude > 180) {
      throw ArgumentError('Invalid longitude');
    }

    final now = DateTime.now();
    final job = Job(
      id: '',
      customerId: user.uid,
      workerId: null,
      category: category.trim(),
      address: address.trim(),
      latitude: latitude,
      longitude: longitude,
      scheduledAt: scheduledAt,
      status: JobStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await _jobRepository.createJob(job);
  }

  Stream<List<Job>> watchPendingJobs() {
    return _jobRepository.watchPendingJobs();
  }

  Future<void> acceptJob(String jobId) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Not logged in');
    }

    await _jobRepository.acceptJob(jobId, user.uid);
  }

  Future<List<Job>> getMyJobsAsCustomer() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Not logged in');
    }

    return _jobRepository.getJobsByCustomer(user.uid);
  }

  Future<void> cancelJob(String jobId) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Not logged in');
    }

    await _jobRepository.cancelJob(jobId, user.uid);
  }

  Future<void> updateJobStatus({
    required String jobId,
    required JobStatus status,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Not logged in');
    }

    await _jobRepository.updateJobStatus(jobId, status, user.uid);
  }
}
