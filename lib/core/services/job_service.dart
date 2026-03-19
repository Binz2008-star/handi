import '../../data/models/job.dart';
import '../../data/models/booking_request.dart';
import 'api_service.dart';

class JobService {
  final ApiService _apiService;

  JobService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<Job> createBooking({
    required JobCategory category,
    required DateTime scheduledTime,
    required String address,
    String? notes,
  }) async {
    final request = BookingRequest(
      category: category,
      scheduledTime: scheduledTime,
      address: address,
      notes: notes,
    );

    final validationError = request.validate();
    if (validationError != null) {
      throw Exception(validationError);
    }

    return await _apiService.createBooking(request);
  }

  Future<List<Job>> getCustomerBookings(String customerId) async {
    return await _apiService.getCustomerBookings(customerId);
  }

  Future<void> cancelBooking(String bookingId) async {
    await _apiService.cancelBooking(bookingId);
  }

  void dispose() => _apiService.dispose();
}
