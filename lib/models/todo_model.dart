class TodoModel {
  final int? id;
  final String? bookTitle;
  final String? title;
  final String? content;
  final String? icon;
  final String? tags;
  final int? step;

  TodoModel({
    this.id,
    this.bookTitle,
    this.content,
    this.title,
    this.icon,
    this.tags,
    this.step,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
        id: json['id'] as int?,
        bookTitle: json['bookTitle'] as String?,
        content: json['content'] as String?,
        title: json['title'] as String?,
        icon: json['icon'] as String?,
        tags: json['tags'] as String?,
        step: json['step'] as int?);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookTitle': bookTitle,
      'content': content,
      'icon': icon,
      'tags': tags,
    };
  }
}
