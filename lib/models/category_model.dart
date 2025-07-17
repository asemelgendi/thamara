class CategoryModel {
  final int? categoryId;
  final String? categoryName;
  final String? categoryDescription;
  final bool? isHidden;

  CategoryModel(
      {this.categoryId,
      this.categoryName,
      this.categoryDescription,
      this.isHidden});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json['id'],
      categoryName: json['categoryName'] ?? '',
      categoryDescription: json['categoryDescription'] ?? '',
      isHidden: json['category_visibility']['isHidden'] ?? '',
    );
  }
}
