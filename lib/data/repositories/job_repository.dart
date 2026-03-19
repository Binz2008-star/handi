import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/captured_location.dart';
import '../models/job.dart';

abstract class JobRepository {
  Future<void> createJob(Job job);
  Future<List<Job>> getJobsByCustomer(String customerId);
  Stream<List<Job>> watchPendingJobs();
  Future<void> acceptJob(String jobId, String workerId);
  Future<void> cancelJob(String jobId, String customerId);
  Stream<Job> watchJob(String jobId);
  Future<void> updateWorkerLocation(String jobId, double lat, double lng);
  Stream<CapturedLocation?> watchWorkerLocation(String jobId);
  Future<void> updateJobStatus(String jobId, JobStatus status, String workerId);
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
  Future<void> cancelJob(String jobId, String customerId) async {
    await _db.runTransaction((tx) async {
      final ref = _jobs.doc(jobId);
      final snap = await tx.get(ref);

      if (!snap.exists) {
        throw StateError('Job not found');
      }

      final data = snap.data();
      if (data == null) throw StateError('Job data missing');

      if (data['customerId'] != customerId) {
        throw StateError('Not authorized to cancel this job');
      }

      if (data['status'] != JobStatus.pending.name) {
        throw StateError('Can only cancel pending jobs');
      }

      tx.update(ref, {
        'status': JobStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Stream<Job> watchJob(String jobId) {
    return _jobs.doc(jobId).snapshots().map((doc) {
      if (!doc.exists) {
        throw Exception('Job not found');
      }
      return Job.fromDocumentSnapshot(doc);
    });
  }

  @override
  Future<void> updateWorkerLocation(
      String jobId, double lat, double lng) async {
    await _jobs.doc(jobId).update({
      'workerLocation': {
        'address': '',
        'latitude': lat,
        'longitude': lng,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    });
  }

  @override
  Stream<CapturedLocation?> watchWorkerLocation(String jobId) {
    return _jobs.doc(jobId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;

      final raw = data['workerLocation'];
      if (raw is! Map) return null;

      return CapturedLocation.fromJson(
        Map<String, dynamic>.from(raw),
      );
    });
  }

  @override
  Future<void> updateJobStatus(
      String jobId, JobStatus status, String workerId) async {
    await _db.runTransaction((tx) async {
      final ref = _jobs.doc(jobId);
      final snap = await tx.get(ref);

      if (!snap.exists) {
        throw StateError('Job not found');
      }

      final data = snap.data();
      if (data == null) throw StateError('Job data missing');

      final currentStatus = data['status'] as String?;
      final currentWorkerId = data['workerId'] as String?;

      if (currentWorkerId != workerId) {
        throw StateError('Not authorized');
      }

      final next = status.name;

      final isValidTransition = (next == JobStatus.inProgress.name &&
              currentStatus == JobStatus.accepted.name) ||
          (next == JobStatus.completed.name &&
              currentStatus == JobStatus.inProgress.name);

      if (!isValidTransition) {
        throw StateError('Invalid transition');
      }

      tx.update(ref, {
        'status': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
