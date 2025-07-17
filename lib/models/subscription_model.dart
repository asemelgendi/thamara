class Subscription {
  final int id;
  final int userId;
  final DateTime startDate;
  final DateTime endDate;

  Subscription({
    required this.id,
    required this.userId,
    required this.startDate,
    required this.endDate,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['date']);
    final durationInDays = json['day'] ?? 0;
    return Subscription(
      id: json['id'],
      userId: json['userId'],
      startDate: start,
      endDate: start.add(Duration(days: durationInDays)),
    );
  }
}
