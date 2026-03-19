import 'job.dart';

class BookingRequest {
  final JobCategory category;
  final DateTime scheduledTime;
  final String address;
  final String? notes;

  BookingRequest({
    required this.category,
    required this.scheduledTime,
    required this.address,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    final categoryKey = _categoryToString(category);
    return {
      'category': categoryKey,
      'scheduledTime': scheduledTime.toIso8601String(),
      'address': address,
      if (notes != null) 'notes': notes,
    };
  }

  String? validate() {
    final addressError = Job.validateAddress(address);
    if (addressError != null) return addressError;

    final timeError = Job.validateScheduledTime(scheduledTime);
    if (timeError != null) return timeError;

    return null;
  }

  static String _categoryToString(JobCategory cat) {
    switch (cat) {
      case JobCategory.cleaning:
        return 'cleaning';
      case JobCategory.acMaintenance:
        return 'ac_maintenance';
      case JobCategory.plumbing:
        return 'plumbing';
      case JobCategory.electrical:
        return 'electrical';
      case JobCategory.elderAssistance:
        return 'elder_assistance';
      case JobCategory.handyman:
        return 'handyman';
      case JobCategory.other:
        return 'other';
    }
  }
}
