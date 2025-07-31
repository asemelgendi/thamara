import '../repositories/task_repository.dart';

class UpdateTask {
  final TaskRepository repository;

  UpdateTask(this.repository);

  Future<void> call(int id, Map<String, dynamic> data) async {
    // Validate the data before sending
    final validatedData = _validateUpdateData(data);
    return repository.updateTask(id, validatedData);
  }

  Map<String, dynamic> _validateUpdateData(Map<String, dynamic> data) {
    final validated = <String, dynamic>{};

    // Validate status
    if (data.containsKey('status')) {
      final status = data['status']?.toString();
      if (status == 'pending' || status == 'completed') {
        validated['status'] = status;
      }
    }

    // Validate date format (YYYY-MM-DD)
    if (data.containsKey('due_date') || data.containsKey('date')) {
      final dateValue = data['due_date'] ?? data['date'];
      if (dateValue != null) {
        try {
          final date = DateTime.parse(dateValue.toString());
          validated['due_date'] = date.toIso8601String().split('T')[0]; // YYYY-MM-DD format
        } catch (e) {
          throw ArgumentError('Invalid date format. Expected YYYY-MM-DD');
        }
      }
    }

    // Validate reminder (boolean -> 0 or 1)
    if (data.containsKey('reminder')) {
      final reminder = data['reminder'];
      if (reminder is bool) {
        validated['reminder'] = reminder;
      } else if (reminder is int && (reminder == 0 || reminder == 1)) {
        validated['reminder'] = reminder == 1;
      }
    }

    // Validate reminder time format (HH:mm)
    if (data.containsKey('reminderTime')) {
      final timeValue = data['reminderTime']?.toString();
      if (timeValue != null && _isValidTimeFormat(timeValue)) {
        validated['reminderTime'] = timeValue;
      }
    }

    return validated;
  }

  bool _isValidTimeFormat(String time) {
    final timeRegex = RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');
    return timeRegex.hasMatch(time);
  }
}
