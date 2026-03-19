import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/job_service.dart';
import '../../data/models/job.dart';

// ── Service providers ─────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final jobServiceProvider = Provider<JobService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return JobService(apiService: apiService);
});

// ── Booking creation state ────────────────────────────────

class BookingState {
  final bool isLoading;
  final String? error;
  final Job? createdJob;

  const BookingState({
    this.isLoading = false,
    this.error,
    this.createdJob,
  });

  BookingState copyWith({
    bool? isLoading,
    String? error,
    Job? createdJob,
    bool clearError = false,
    bool clearJob = false,
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      createdJob: clearJob ? null : (createdJob ?? this.createdJob),
    );
  }
}

class BookingNotifier extends StateNotifier<BookingState> {
  final JobService _jobService;

  BookingNotifier(this._jobService) : super(const BookingState());

  Future<bool> createBooking({
    required JobCategory category,
    required DateTime scheduledTime,
    required String address,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final job = await _jobService.createBooking(
        category: category,
        scheduledTime: scheduledTime,
        address: address,
        notes: notes,
      );
      state = state.copyWith(isLoading: false, createdJob: job);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);
  void clearCreatedJob() => state = state.copyWith(clearJob: true);
}

final bookingProvider =
    StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  final jobService = ref.watch(jobServiceProvider);
  return BookingNotifier(jobService);
});
