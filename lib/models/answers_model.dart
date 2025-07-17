class DiscussionModel {
  final String userName;
  final String userImage;
  final String timeAgo;
  final String question;
  final List<AnswerModel>? answers;

  DiscussionModel({
    required this.userName,
    required this.userImage,
    required this.timeAgo,
    required this.question,
    this.answers,
  });
}

class AnswerModel {
  final String userName;
  final String userImage;
  final String timeAgo;
  final String answer;

  AnswerModel({
    required this.userName,
    required this.userImage,
    required this.timeAgo,
    required this.answer,
  });
}
