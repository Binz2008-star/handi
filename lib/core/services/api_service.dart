import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../data/models/job.dart';
import '../../data/models/booking_request.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'https://api.handiservices.com';
  static const Duration timeout = Duration(seconds: 30);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<Job> createBooking(BookingRequest request) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/bookings'),
            headers: _headers,
            body: jsonEncode(request.toJson()),
          )
          .timeout(timeout);

      return _handleResponse<Job>(
        response,
        (json) => Job.fromJson(json as Map<String, dynamic>),
      );
    } on SocketException {
      throw ApiException('No internet connection');
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to create booking: $e');
    }
  }

  Future<List<Job>> getCustomerBookings(String customerId) async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/customers/$customerId/bookings'),
            headers: _headers,
          )
          .timeout(timeout);

      return _handleResponse<List<Job>>(
        response,
        (json) => (json as List<dynamic>)
            .map((item) => Job.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on SocketException {
      throw ApiException('No internet connection');
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch bookings: $e');
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      final response = await _client
          .patch(
            Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
            headers: _headers,
          )
          .timeout(timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          'Failed to cancel booking',
          statusCode: response.statusCode,
        );
      }
    } on SocketException {
      throw ApiException('No internet connection');
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to cancel booking: $e');
    }
  }

  T _handleResponse<T>(http.Response response, T Function(dynamic) parser) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return parser(jsonDecode(response.body));
      case 400:
        throw ApiException(
          _extractErrorMessage(response.body),
          statusCode: 400,
        );
      case 401:
        throw ApiException('Please login again.', statusCode: 401);
      case 403:
        throw ApiException('Access denied.', statusCode: 403);
      case 404:
        throw ApiException('Not found.', statusCode: 404);
      case 429:
        throw ApiException('Too many requests. Try again later.', statusCode: 429);
      default:
        throw ApiException(
          'Server error (${response.statusCode})',
          statusCode: response.statusCode,
        );
    }
  }

  String _extractErrorMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic>) {
        return json['message'] ?? json['error'] ?? 'Bad request';
      }
      return body;
    } catch (_) {
      return body;
    }
  }

  void dispose() => _client.close();
}
