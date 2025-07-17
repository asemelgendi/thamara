import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';

import '../utils/app_constants.dart';

class StreakController extends GetxController {
  // Simulated streak data (true means streak exists, false means no streak)
  RxInt streakCount = 0.obs;
  RxMap<int, bool> weeklyStreak = <int, bool>{}.obs;
  RxInt currentDayIndex = (DateTime.now().weekday % 7).obs;

  RxBool isLoading = false.obs;

  /// Fetch streak data from API
  Future<void> fetchUserStreak() async {
    try {
      isLoading.value = true;
      final userId = Get.find<UserController>().user.value.id;

      //final userId = 1;
      print("User is $userId");
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/streaks/getUserStreak/$userId'),
      );

      print(
          "This is the status code of fetchUserStreak: ${response.statusCode}");
      print("This is the response of fetchUserStreak: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          streakCount.value = data['userStreaks']['streakCount'];
          final streakMap = data['userStreaks']['weeklyStreak'] as Map;
          weeklyStreak.value = streakMap.map(
            (key, value) => MapEntry(int.parse(key), value),
          );
        }
      } else {
        print('Failed to fetch streak: ${response.body}');
      }
    } catch (e) {
      print('Error fetching streak: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Timer? _timer;

  /// Starts a 3-minute timer for API call
  void start3MinApiCall({required int bookId}) {
    // Cancel any existing timer if present
    _timer?.cancel();

    // Start a new timer
    _timer = Timer(const Duration(minutes: 3), () async {
      await updateStreakCount();
      await updateReadCount(bookId);
    });
  }

  /// Cancels the timer
  void cancelTimer() {
    _timer?.cancel();
  }

  /// Makes the API call
  Future<void> updateStreakCount() async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/streaks/update?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
        body: '{"userId": $userId}',
      );

      print("This is the status code of 3 minute api: ${response.statusCode}");
      print("This is the response of 3 minute api: ${response.body}");

      if (response.statusCode == 200) {
        print('Streak updated successfully!');
      } else {
        print('Failed to update streak: ${response.body}');
      }
    } catch (e) {
      print('Error hitting streak API: $e');
    }
  }

  Future<void> updateReadCount(int bookId) async {
    try {
      final userId = Get.find<UserController>().user.value.id;
      final response = await http.post(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v2/userBooks/increment?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
        body: '{"userId": $userId,"bookId": $bookId}',
      );

      print(
          "This is the status code of read count api: ${response.statusCode}");
      print("This is the response of read count api: ${response.body}");

      if (response.statusCode == 200) {
        print('Read Count updated successfully!');
      } else {
        print('Failed to update read count: ${response.body}');
      }
    } catch (e) {
      print('Error hitting read count API: $e');
    }
  }

  @override
  void onClose() {
    cancelTimer(); // Cleanup timer when controller is disposed
    super.onClose();
  }
}
