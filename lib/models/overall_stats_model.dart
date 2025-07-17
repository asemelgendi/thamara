class OverallStatsModel {
  final int readingTime;
  final int averageReadingTime;
  final String categoryBreakDown;

  OverallStatsModel({
    required this.readingTime,
    required this.averageReadingTime,
    required this.categoryBreakDown,
  });

  factory OverallStatsModel.fromJson(Map<String, dynamic> json) {
    int parseValue(dynamic value) {
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) return parsed.toInt();
      }
      return 0;
    }

    return OverallStatsModel(
      readingTime: parseValue(json['totalReadingTime']),
      averageReadingTime: parseValue(json['averageReadingTime']),
      categoryBreakDown: json['topReadingCategory'] ?? '',
    );
  }
}
