import 'package:thamra/models/books_model.dart';
import 'package:thamra/models/user_model.dart';

class BundleModel {
  final String? name;
  final String? image;
  final int? id;
  final String? description;
  List<BooksModel>? booksList;
  final BadgeModel? badge;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BundleModel({
    this.name,
    this.image,
    this.id,
    this.description,
    this.booksList,
    this.badge,
    this.createdAt,
    this.updatedAt,
  });

  factory BundleModel.fromJson(Map<String, dynamic> json) {

    return BundleModel(
      id: json['id'],
      name: json['title'],
      image: json['cover'],
      description: json['description'],
      booksList: (json['booksList'] as List<dynamic>?)
          ?.map((e) => BooksModel.fromJson(e))
          .toList(),
      badge: json['badge'] != null ? BadgeModel.fromJson(json['badge']) : null,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': name,
      'cover': image,
      'description': description,
      'booksList': booksList?.map((e) => e.toJson()).toList(),
      'badge': badge?.toJson(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
