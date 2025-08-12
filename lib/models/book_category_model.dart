import 'books_model.dart';

class BookCategoryModel {
  int? id;
  String? categoryName;
  String? categoryDescription;
  String? color;
  String? icon;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<BooksModel>? books;

  BookCategoryModel({
    this.id,
    this.categoryName,
    this.categoryDescription,
    this.color,
    this.icon,
    this.createdAt,
    this.updatedAt,
    this.books,
  });

  factory BookCategoryModel.fromJson(Map<String, dynamic> json, {bool smallBooks = false}) {
    String x = smallBooks ? 'books' : 'Books';

    return BookCategoryModel(
      id: json['id'] as int?,
      categoryName: json['categoryName'] as String?,
      categoryDescription: json['categoryDescription'] as String?,
      color: json['color'] as String?,
      icon: json['icon'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      books: (json[x] as List?)?.map((e) => BooksModel.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson({bool smallBooks = false}) {
    String x = smallBooks ? 'books' : 'Books';

    return {
      'id': id,
      'categoryName': categoryName,
      'categoryDescription': categoryDescription,
      'color': color,
      'icon': icon,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      x: books?.map((book) => book.toJson()).toList(),
    };
  }
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}
class CategoriesResponse {
  final bool status;
  final String message;
  final List<BookCategoryModel> categories;
  final Pagination? pagination;

  CategoriesResponse({
    required this.status,
    required this.message,
    required this.categories,
    this.pagination,
  });

  factory CategoriesResponse.fromJson(Map<String, dynamic> json) {
    return CategoriesResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      categories: (json['categories'] as List? ?? [])
          .map((e) => BookCategoryModel.fromJson(e))
          .toList(),
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }
}
