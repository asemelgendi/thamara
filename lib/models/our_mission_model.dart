class OurMissionModel {
  final int id;
  final String title;
  final String paragraph;
  final String tagline;

  OurMissionModel({
    required this.id,
    required this.title,
    required this.paragraph,
    required this.tagline,
  });

  factory OurMissionModel.fromJson(Map<String, dynamic> json) {
    return OurMissionModel(
      id: json['id'],
      title: json['title'],
      paragraph: json['paragraph'],
      tagline: json['tagline'],
    );
  }
}
