class TodoModel {
  final int? id;
  final String? bookTitle;
  final String? content;
  final String? icon;
  final String? tags;

  TodoModel({
    this.id,
    this.bookTitle,
    this.content,
    this.icon,
    this.tags,
  });

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as int?,
      bookTitle: json['bookTitle'] as String?,
      content: json['content'] as String?,
      icon: json['icon'] as String?,
      tags: json['tags'] as String?,
    );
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
