class TaskDto {
  final int id;
  final String? bookTitle;
  final String? content;
  final String? icon;
  final String? tags;
  final String? dueDate;
  final String? status;
  final bool overdue;
  final String? reminder;

  TaskDto({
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

  factory TaskDto.fromJson(Map<String, dynamic> json) => TaskDto(
    id: json['id'] as int,
    bookTitle: json['bookTitle']??'' as String?,
    content: json['content']??'' as String?,
    icon: json['icon']??'' as String?,
    tags: json['tags'] ??''as String?,
    dueDate: json['dueDate']??'' as String?,
    status: json['status']??'' as String?,
    overdue: json['overdue']??false as bool? ?? false,
    reminder: json['reminder']??'' as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookTitle': bookTitle,
    'content': content,
    'icon': icon,
    'tags': tags,
    'dueDate': dueDate,
    'status': status,
    'overdue': overdue,
    'reminder': reminder,
  };
}