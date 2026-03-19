import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/job.dart';

class BookingCreateScreen extends ConsumerStatefulWidget {
  const BookingCreateScreen({super.key});

  @override
  ConsumerState<BookingCreateScreen> createState() =>
      _BookingCreateScreenState();
}

class _BookingCreateScreenState extends ConsumerState<BookingCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  JobCategory? _selectedCategory;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  static const _categories = JobCategory.values;

  bool _isLoading = false;

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── Pickers ─────────────────────────────────────────────

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(hours: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (date != null && mounted) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ??
          TimeOfDay.fromDateTime(
            DateTime.now().add(const Duration(hours: 2)),
          ),
    );
    if (time != null && mounted) {
      setState(() => _selectedTime = time);
    }
  }

  // ── Submit ──────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      _snack('Please select a category');
      return;
    }
    if (_selectedDate == null || _selectedTime == null) {
      _snack('Please select date and time');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final scheduled = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final timeError = Job.validateScheduledTime(scheduled);
      if (timeError != null) {
        _snack(timeError);
        return;
      }

      await ref.read(jobServiceProvider).createBooking(
            category: _selectedCategory!,
            scheduledTime: scheduled,
            address: _addressController.text.trim(),
            notes: _notesController.text.trim().isNotEmpty
                ? _notesController.text.trim()
                : null,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e, st) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create booking: $e'),
          backgroundColor: Colors.red,
        ),
      );
      debugPrint('Booking error: $e\n$st');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Helpers ─────────────────────────────────────────────

  String _scheduledText() {
    if (_selectedDate != null && _selectedTime != null) {
      return DateFormat('dd MMM yyyy • HH:mm').format(DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      ));
    }
    return 'Tap to select';
  }

  IconData _categoryIcon(JobCategory cat) {
    switch (cat) {
      case JobCategory.cleaning:
        return Icons.cleaning_services;
      case JobCategory.acMaintenance:
        return Icons.ac_unit;
      case JobCategory.plumbing:
        return Icons.water_drop;
      case JobCategory.electrical:
        return Icons.electrical_services;
      case JobCategory.elderAssistance:
        return Icons.elderly;
      case JobCategory.handyman:
        return Icons.build;
      case JobCategory.other:
        return Icons.miscellaneous_services;
    }
  }

  String _categoryLabel(JobCategory cat) {
    switch (cat) {
      case JobCategory.cleaning:
        return 'Cleaning';
      case JobCategory.acMaintenance:
        return 'AC Maintenance';
      case JobCategory.plumbing:
        return 'Plumbing';
      case JobCategory.electrical:
        return 'Electrical';
      case JobCategory.elderAssistance:
        return 'Elder Assistance';
      case JobCategory.handyman:
        return 'Handyman';
      case JobCategory.other:
        return 'Other';
    }
  }

  // ── Build ───────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Booking')),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Header ──────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        theme.colorScheme.primary.withOpacity(0.12),
                        theme.colorScheme.primary.withOpacity(0.04),
                      ]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.home_repair_service,
                            size: 48, color: theme.colorScheme.primary),
                        const SizedBox(height: 12),
                        Text('Book a Service',
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Fill in the details below',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.6),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Category ────────────────────────────
                  DropdownButtonFormField<JobCategory>(
                    value: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Service Category',
                      prefixIcon: const Icon(Icons.category),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _categories
                        .map((cat) => DropdownMenuItem(
                              value: cat,
                              child: Row(children: [
                                Icon(_categoryIcon(cat), size: 20),
                                const SizedBox(width: 12),
                                Text(_categoryLabel(cat)),
                              ]),
                            ))
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (v) => setState(() => _selectedCategory = v),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                  const SizedBox(height: 24),

                  // ── Date & Time ─────────────────────────
                  InkWell(
                    onTap: _isLoading
                        ? null
                        : () async {
                            await _pickDate();
                            if (_selectedDate != null && mounted) {
                              await _pickTime();
                            }
                          },
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Scheduled Date & Time',
                        prefixIcon: const Icon(Icons.schedule),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        _scheduledText(),
                        style: TextStyle(
                          color: (_selectedDate != null && _selectedTime != null)
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Address ─────────────────────────────
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: 'Full Address',
                      prefixIcon: const Icon(Icons.location_on),
                      hintText: 'Apartment, building, street, Ajman',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    validator: Job.validateAddress,
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 24),

                  // ── Notes (optional) ────────────────────
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: const Icon(Icons.note_add),
                      hintText: 'Any special instructions...',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 40),

                  // ── Submit ──────────────────────────────
                  FilledButton.icon(
                    onPressed: _isLoading ? null : _submit,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                        _isLoading ? 'Creating...' : 'Confirm Booking'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
