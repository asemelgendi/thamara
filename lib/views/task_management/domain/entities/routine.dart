import 'dart:ffi';

class Routine {
  final int? id;
  final String? title;
  final String? bookTitle;
  final String? action;
  final String? frequency;
  final String? progress;
  final double? completion;
  final bool? completed;
  final int? timesPerPeriod;
  final bool? reminder;
  final List<String>? reminderTimes;
  final String? startDate;
  final int? daysCount;
  final String? status;
  final bool? isDueToday;
  final bool? iOverdue;
  final int? step;

  Routine({
    required this.id,
    required this.bookTitle,
    required this.title,
    required this.action,
    required this.frequency,
    required this.progress,
    required this.completed,
    this.timesPerPeriod,
    this.reminder,
    this.reminderTimes,
    this.startDate,
    this.daysCount,
    this.status,
    this.isDueToday,
    this.iOverdue,
    this.completion,
    this.step,
  });

  Routine copyWith({
    int? id,
    int? bookId,
    String? bookTitle,
    String? title,
    String? action,
    String? frequency,
    String? progress,
    double? completion,
    double? total,
    bool? completed,
    int? timesPerPeriod,
    bool? reminder,
    List<String>? reminderTimes,
    String? startDate,
    int? daysCount,
    String? status,
    bool? isDueToday,
    bool? iOverdue,
    int? step,
  }) {
    return Routine(
        id: id ?? this.id,
        bookTitle: bookTitle ?? this.bookTitle,
        title: title ?? this.title,
        action: action ?? this.action,
        frequency: frequency ?? this.frequency,
        progress: progress ?? this.progress,
        completed: completed ?? this.completed,
        timesPerPeriod: timesPerPeriod ?? this.timesPerPeriod,
        reminder: reminder ?? this.reminder,
        reminderTimes: reminderTimes ?? this.reminderTimes,
        startDate: startDate ?? this.startDate,
        daysCount: daysCount ?? this.daysCount,
        status: status ?? this.status,
        isDueToday: isDueToday ?? this.isDueToday,
        iOverdue: iOverdue ?? this.iOverdue,
        completion: completion ?? this.completion,
        step: step ?? this.step);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Routine && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  // add fromJson and toJson methods if needed
  factory Routine.fromJson(Map<String, dynamic> json) {
    try {
      return Routine(
        id: json['id'],
        title: json['title'],
        bookTitle: json['bookTitle'] ?? '-',
        action: json['content'] ?? '-',
        frequency: json['frequency'],
        progress: json['progress'] ?? 0.0,
        completed: json['completed'] ?? false,
        timesPerPeriod: json['timesPerPeriod'],
        reminder: json['reminder'] != null
            ? (int.tryParse(json['reminder'].toString()) == 1)
            : false,
        reminderTimes: (json['reminderTimes'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        startDate: json['startDate'],
        daysCount: json['daysCount'],
        status: json['status'] ?? 'active',
        isDueToday: json['isDueToday'] ?? false,
        iOverdue: json['iOverdue'] ?? false,
        completion: json['completion'] != null
            ? (json['completion']?.toDouble() ?? 0.0)
            : null,
        step: json['step'],
      );
    } catch (e) {
      print('Error parsing Routine from JSON: $e');
      return Routine(
        id: json['id'],
        title: json['title'],
        bookTitle: json['bookTitle'] ?? '-',
        action: json['content'] ?? '-',
        frequency: json['frequency'],
        progress: '0.0',
        completed: false,
        timesPerPeriod: 0,
        reminder: false,
        reminderTimes: [],
        startDate: '',
        daysCount: 0,
        status: 'active',
        isDueToday: false,
        iOverdue: false,
      );
    }
  }
}
