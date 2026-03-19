import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';

class BookingCreateScreen extends ConsumerStatefulWidget {
  const BookingCreateScreen({super.key});

  @override
  ConsumerState<BookingCreateScreen> createState() =>
      _BookingCreateScreenState();
}

class _BookingCreateScreenState extends ConsumerState<BookingCreateScreen> {
  static const List<String> _categories = <String>[
    'Cleaning',
    'AC Maintenance',
    'Plumbing',
    'Electrical',
    'Elder Assistance',
  ];

  final _formKey = GlobalKey<FormState>();

  String _selectedCategory = _categories.first;
  DateTime _scheduledTime = DateTime.now().add(const Duration(hours: 2));
  bool _isSubmitting = false;

  String get _formattedSchedule =>
      DateFormat('dd/MM/yyyy hh:mm a').format(_scheduledTime);

  Future<void> _pickDateTime() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _scheduledTime.isBefore(now) ? now : _scheduledTime,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledTime),
    );

    if (pickedTime == null || !mounted) return;

    final nextScheduled = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (nextScheduled.isBefore(DateTime.now())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a future date and time'),
          ),
        );
      }
      return;
    }

    setState(() {
      _scheduledTime = nextScheduled;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final locationAsync = ref.read(currentLocationProvider);
    final location = locationAsync.valueOrNull;

    if (location == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Current location is not available yet. Please refresh and try again.',
          ),
        ),
      );
      return;
    }

    if (_scheduledTime.isBefore(DateTime.now())) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Please select a future date and time'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await ref.read(jobServiceProvider).createBooking(
            category: _selectedCategory,
            scheduledAt: _scheduledTime,
            address: location.address,
            latitude: location.latitude,
            longitude: location.longitude,
          );

      ref.invalidate(myJobsProvider);

      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(content: Text('Booking created successfully')),
      );

      navigator.pop();
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text('Failed to create booking: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(currentLocationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Booking'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.home_repair_service, size: 36),
                        SizedBox(height: 12),
                        Text(
                          'Book a Service',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Your location will be captured automatically',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Service Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          if (value == null) return;
                          setState(() => _selectedCategory = value);
                        },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _isSubmitting ? null : _pickDateTime,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Scheduled Date & Time',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(_formattedSchedule),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                locationAsync.when(
                  data: (location) => InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Detected Location',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => ref.invalidate(currentLocationProvider),
                        icon: const Icon(Icons.refresh),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(location.address),
                        const SizedBox(height: 8),
                        Text(
                          'Lat: ${location.latitude.toStringAsFixed(6)}, '
                          'Lng: ${location.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Detected Location',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text('Capturing current location...'),
                        ),
                      ],
                    ),
                  ),
                  error: (error, _) => InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Detected Location',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => ref.invalidate(currentLocationProvider),
                        icon: const Icon(Icons.refresh),
                      ),
                    ),
                    child: Text(
                      'Could not get location: $error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _isSubmitting ? 'Submitting...' : 'Confirm Booking',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
