class BooksModel {
  final String? image;
  final String? title;
  final String? author;
  String? status;
  final String? headerImage;
  final List<String>? tags;
  final String? duration;
  final String? pages;
  final int? id;
  // final String? content;
  final int? categoryId;
  final bool? isPremium;
  final List<String>? keyPoints;
  final String? bookOverview;
  final String? aboutAuthor;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<HighlightOverview>? highlightOverviews;
  final List<String>? contentParts;

  BooksModel({
    this.image,
    this.title,
    this.author,
    this.status,
    this.headerImage,
    this.tags,
    this.duration,
    this.pages,
    this.id,
    // this.content,
    this.categoryId,
    this.isPremium,
    this.keyPoints,
    this.bookOverview,
    this.aboutAuthor,
    this.createdAt,
    this.updatedAt,
    this.highlightOverviews,
    this.contentParts,
  });

  factory BooksModel.fromJson(Map<String, dynamic> json) {
    return BooksModel(
      id: json['id'] as int?,
      title: json['title'] as String?,
      // content: json['content'] as String?,
      image: json['cover'] as String?,
      categoryId: json['categoryId'] as int?,
      status: json['status'] as String?,
      duration: json['time'] as String?,
      pages: json['pages']?.toString(),
      author: json['author'] as String?,
      isPremium: json['isPremium'] as bool?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      keyPoints: (json['keyPoints'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      bookOverview: json['bookOverview'] as String?,
      aboutAuthor: json['aboutAuthor'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      highlightOverviews: (json['highlightOverviews'] as List<dynamic>?)
          ?.map((e) => HighlightOverview.fromJson(e as Map<String, dynamic>))
          .toList(),
      contentParts: json['contentParts'] == null
          ? ["", ""]
          : [
              (json['contentParts'] as List<dynamic>).firstWhere(
                  (element) => element['part'] == "before")['content'],
              (json['contentParts'] as List).length > 1
                  ? (json['contentParts'] as List<dynamic>).firstWhere(
                      (element) => element['part'] == "after")['content']
                  : "",
            ],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'categoryId': categoryId,
      'status': status,
      'duration': duration,
      'pages': pages,
      'author': author,
      'isPremium': isPremium,
      'tags': tags,
      'keyPoints': keyPoints,
      'bookOverview': bookOverview,
      'aboutAuthor': aboutAuthor,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'highlightOverviews': highlightOverviews
          ?.map((e) => e.toJson())
          .toList(),
      'contentParts': contentParts
          ?.map((content) => {'content': content})
          .toList(),
    };
  }
}

class HighlightOverview {
  final int? id;
  final int? bookId;
  final int? userId;
  final String? summary;
  final int? pageNo;
  final int? startIndex;
  final int? endIndex;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  HighlightOverview({
    this.id,
    this.bookId,
    this.userId,
    this.summary,
    this.pageNo,
    this.startIndex,
    this.endIndex,
    this.createdAt,
    this.updatedAt,
  });

  factory HighlightOverview.fromJson(Map<String, dynamic> json) {
    return HighlightOverview(
      id: json['id'] as int?,
      bookId: json['bookId'] as int?,
      userId: json['userId'] as int?,
      summary: json['summary'] as String?,
      pageNo: json['pageNo'] as int?,
      startIndex: json['startIndex'] as int?,
      endIndex: json['endIndex'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'userId': userId,
      'summary': summary,
      'pageNo': pageNo,
      'startIndex': startIndex,
      'endIndex': endIndex,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
