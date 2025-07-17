class DisclaimerModel {
  final int id;
  final String note;
  final String accuracyOfInformation;
  final String subscriptionsAndPayments;
  final String amendmentsAndChanges;
  final String contactUs;

  DisclaimerModel({
    required this.id,
    required this.note,
    required this.accuracyOfInformation,
    required this.subscriptionsAndPayments,
    required this.amendmentsAndChanges,
    required this.contactUs,
  });

  factory DisclaimerModel.fromJson(Map<String, dynamic> json) {
    return DisclaimerModel(
      id: json['id'],
      note: json['Note'],
      accuracyOfInformation: json['accuracyOfInformation'],
      subscriptionsAndPayments: json['subscriptionsAndPayments'],
      amendmentsAndChanges: json['amendmentsAndChanges'],
      contactUs: json['contactUs'],
    );
  }
}
