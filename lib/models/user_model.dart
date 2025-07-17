import 'package:get/get.dart';

import '../utils/app_images.dart';

///dummy model for now

class UserModel {
  final String name;
  final String contact;
  final String? userType;
  final int? streakCount;
  final int? readCount;
  final String? profilePic;
  final List<String>? userGoals;
  final String? password;
  final String email;
  final List<BadgeModel> badges;
  bool isSubscribed;
  final String language;
  final String signUpMethod;
  final bool activeStatus;
  final int id;

  UserModel({
    this.language = 'en',
    required this.name,
    this.contact = '',
    required this.email,
    required this.signUpMethod,
    required this.activeStatus,
    required this.id,
    this.userType = 'مستخدم مجاني',
    this.streakCount = 1,
    this.profilePic = AppImages.userProfile,
    this.userGoals = const [],
    this.readCount = 0,
    this.password = '*******',
    this.badges = const [
      BadgeModel(
          id: 0, title: 'مستوى المبتدئين', image: AppImages.beginnerBadge),
      BadgeModel(id: 0, title: 'التحدي', image: AppImages.challengerBadge),
      BadgeModel(
        id: 0,
        title: 'متابعة لمدة 15 يومًا',
        image: AppImages.streakBadge,
        isLocked: true,
      ),
    ],
    this.isSubscribed = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    print('This is the response of the user: $json');
    print(
        'This is the type of the userGoals: ${json['userGoals'].runtimeType}');
    final List<String>? userGoals = (json['userGoals'] as List<dynamic>?)
        ?.map((goal) => goal.toString())
        .toList();
    print('This is the userGoals: $userGoals');
    return UserModel(
      name: json['name'] ?? 'Unknown',
      email: json['email'] ?? '',
      language: json['language'] ?? 'en',
      contact: json['contact'] ?? '',
      signUpMethod: json['signUpMethod'] ?? 'unknown',
      activeStatus: json['activeStatus'] ?? false,
      id: json['id'] ?? 0,
      userType: json['userType'] ?? 'مستخدم مجاني',
      streakCount: json['streakCount'] ?? 0,
      readCount: json['readCount'] ?? 0,
      profilePic: json['profilePic'] ?? '',
      userGoals: userGoals ?? [],
      password: json['password'] ?? '*******',
      badges: json['badges'] != null
          ? (json['badges'] as List)
              .map((badge) => BadgeModel.fromJson(badge))
              .toList()
          : [
              BadgeModel(
                  id: 0,
                  title: 'beginner_level_text'.tr,
                  image: AppImages.beginnerBadge),
              BadgeModel(
                  id: 0,
                  title: 'challenger_text'.tr,
                  image: AppImages.challengerBadge),
              const BadgeModel(
                id: 0,
                title: 'متابعة لمدة 15 يومًا',
                image: AppImages.streakBadge,
                isLocked: true,
              ),
            ],
      isSubscribed: json['isSubscribed'] ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'language': language,
      'contact': contact,
      'signUpMethod': signUpMethod,
      'activeStatus': activeStatus,
      'id': id,
      'userType': userType,
      'streak': streakCount,
      'profilePic': profilePic,
      // Convert userGoals to match API format
      'userGoals': userGoals,
      'password': password,
      'streakCount': streakCount,
      'readCount': readCount,
      'badges': badges.map((badge) => badge.toJson()).toList(),
      'isSubscribed': isSubscribed,
    };
  }
}

class BadgeModel {
  final int id;
  final String title;
  final String image;
  final bool isLocked;

  const BadgeModel({
    required this.id,
    required this.title,
    required this.image,
    this.isLocked = false,
  });

  // Factory constructor to create BadgeModel from JSON
  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    print('This is the badge json: $json');
    print('This is the image of the badge: ${json['image']}');
    return BadgeModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      isLocked: json['isLocked'] ?? false,
    );
  }

  // Method to convert BadgeModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'image': image,
      'isLocked': isLocked,
    };
  }
}

/// Dummy user data
final dummyUser = UserModel(
  activeStatus: true,
  id: 1,
  signUpMethod: 'mail',
  name: 'جين دو',
  userType: 'مستخدم مجاني',
  streakCount: 1,
  profilePic: AppImages.userProfile,
  userGoals: [],
  email: 'JaneDoe@gmail.com',
  password: '*******',
  badges: [
    BadgeModel(
        id: 0, title: 'beginner_level_text'.tr, image: AppImages.beginnerBadge),
    BadgeModel(
        id: 0, title: 'challenger_text'.tr, image: AppImages.challengerBadge),
    const BadgeModel(
      title: 'متابعة لمدة 15 يومًا',
      image: AppImages.streakBadge,
      isLocked: true,
      id: 0,
    ),
  ],
  isSubscribed: false,
);
