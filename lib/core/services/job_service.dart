import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/job.dart';
import '../../data/repositories/job_repository.dart';

class JobService {
  JobService({
    required this.repo,
    required this.auth,
  });

  final JobRepository repo;
  final FirebaseAuth auth;

  Future<void> createBooking({
    required String category,
    required DateTime scheduledAt,
    required String address,
    required double latitude,
    required double longitude,
  }) async {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('Not logged in');
    }

    final now = DateTime.now();
    final job = Job(
      id: '',
      customerId: user.uid,
      workerId: null,
      category: category,
      address: address,
      latitude: latitude,
      longitude: longitude,
      scheduledAt: scheduledAt,
      status: JobStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await repo.createJob(job);
  }

  Stream<List<Job>> watchPendingJobs() {
    return repo.watchPendingJobs();
  }

  Future<void> acceptJob(String jobId) async {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('Not logged in');
    }

    await repo.acceptJob(jobId, user.uid);
  }

  Future<List<Job>> getMyJobsAsCustomer() async {
    final user = auth.currentUser;
    if (user == null) {
      throw Exception('Not logged in');
    }

    return repo.getJobsByCustomer(user.uid);
  }

  Future<void> cancelJob(String jobId) async {
    await repo.cancelJob(jobId);
  }
}
