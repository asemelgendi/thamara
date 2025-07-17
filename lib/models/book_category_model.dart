import 'package:thamra/models/books_model.dart';

class BookCategoryModel {
  int? id;
  String? categoryName;
  String? categoryDescription;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<BooksModel>? books;

  BookCategoryModel({
    this.id,
    this.categoryName,
    this.categoryDescription,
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
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      books: (json[x] as List?)?.map((e) => BooksModel.fromJson(e)).toList(),
    );
  }
}