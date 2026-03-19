import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job.dart';

abstract class JobRepository {
  Future<void> createJob(Job job);
  Future<List<Job>> getJobsByCustomer(String customerId);
  Stream<List<Job>> watchPendingJobs();
  Future<void> acceptJob(String jobId, String workerId);
  Future<void> cancelJob(String jobId);
}

class FirebaseJobRepository implements JobRepository {
  FirebaseJobRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _jobs =>
      _db.collection('jobs');

  @override
  Future<void> createJob(Job job) async {
    final docRef = _jobs.doc();
    final jobWithId = job.copyWith(id: docRef.id);
    await docRef.set(jobWithId.toFirestore());
  }

  @override
  Future<List<Job>> getJobsByCustomer(String customerId) async {
    final snapshot = await _jobs
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Job.fromFirestore(doc)).toList();
  }

  @override
  Stream<List<Job>> watchPendingJobs() {
    return _jobs
        .where('status', isEqualTo: JobStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Job.fromFirestore(doc)).toList());
  }

  @override
  Future<void> acceptJob(String jobId, String workerId) async {
    await _db.runTransaction((transaction) async {
      final docRef = _jobs.doc(jobId);
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw Exception('Job not found');
      }

      final currentStatus = snapshot.data()?['status'] as String?;
      if (currentStatus != JobStatus.pending.name) {
        throw Exception('Job is no longer available');
      }

      transaction.update(docRef, {
        'workerId': workerId,
        'status': JobStatus.accepted.name,
      });
    });
  }

  @override
  Future<void> cancelJob(String jobId) async {
    await _jobs.doc(jobId).update({
      'status': JobStatus.cancelled.name,
    });
  }
}
