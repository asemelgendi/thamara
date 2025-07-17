class TermsAndConditionsModel {
  final int id;
  final String title;
  final String notice;
  final String acceptableUse;
  final String subscriptionsAndPayments;
  final String privacyPolicy;
  final String amendments;
  final String inquiriesContact;

  TermsAndConditionsModel({
    required this.id,
    required this.title,
    required this.notice,
    required this.acceptableUse,
    required this.subscriptionsAndPayments,
    required this.privacyPolicy,
    required this.amendments,
    required this.inquiriesContact,
  });

  factory TermsAndConditionsModel.fromJson(Map<String, dynamic> json) {
    return TermsAndConditionsModel(
      id: json['id'],
      title: json['title'],
      notice: json['notice'],
      acceptableUse: json['acceptableUse'],
      subscriptionsAndPayments: json['subscriptionsAndPayments'],
      privacyPolicy: json['privacyPolicy'],
      amendments: json['amendments'],
      inquiriesContact: json['inquiriesContact'],
    );
  }
}
