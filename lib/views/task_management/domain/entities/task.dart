class Task {
  final int id;
  final String? bookTitle;
  final String? content;
  final String? icon;
  final String? tags;
  final String? dueDate;
  final String? status;
  final bool overdue;
  final String? reminder;

  Task({
    required this.id,
    this.bookTitle,
    this.content,
    this.icon,
    this.tags,
    this.dueDate,
    this.status,
    required this.overdue,
    this.reminder,
  });

  Task copyWith({
    int? id,
    String? bookTitle,
    String? content,
    String? icon,
    String? tags,
    String? dueDate,
    String? status,
    bool? overdue,
    String? reminder,
  }) {
    return Task(
      id: id ?? this.id,
      bookTitle: bookTitle ?? this.bookTitle,
      content: content ?? this.content,
      icon: icon ?? this.icon,
      tags: tags ?? this.tags,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      overdue: overdue ?? this.overdue,
      reminder: reminder ?? this.reminder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}