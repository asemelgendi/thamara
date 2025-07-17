import 'books_model.dart';

class HighlightModel {
  final int bookId;
  final String summary;
  final int pageNo;
  final DateTime? createdAt;
  final int userId;
  final BooksModel? book;

  HighlightModel(
      {required this.userId,
      required this.bookId,
      required this.summary,
      required this.pageNo,
      required this.createdAt,
      this.book});

  factory HighlightModel.fromJson(Map<String, dynamic> json) {
    return HighlightModel(
      userId: json['userId'],
      bookId: json['bookId'],
      summary: json['summary'],
      pageNo: json['pageNo'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      book: json['Book'] != null ? BooksModel.fromJson(json['Book']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'bookId': bookId,
      'summary': summary,
      'pageNo': pageNo,
      'createdAt': createdAt?.toIso8601String(),
      'Book': book,
    };
  }
}
