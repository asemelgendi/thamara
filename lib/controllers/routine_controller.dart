import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/di/service_locator.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:thamra/views/task_management/domain/entities/routine.dart';
import 'package:thamra/views/task_management/domain/usecases/get_tasks.dart';

import '../models/subscription_model.dart';
import '../views/Home/nav_bar_screen.dart';
import 'navigation_controller.dart';

class RoutineController extends GetxController {
  final UserController userController = Get.find();
  final NavigationController navigationController = Get.find();
  final RxBool isLoading = false.obs;
  final RxBool isOtpLoading = false.obs;
  RxList<Routine> _currentRoutines = <Routine>[].obs;
  final RxList<Routine> _myRoutines = <Routine>[].obs;
  var allRoutines = <Routine>[].obs;
  final GetTasks _getTasks = sl<GetTasks>();
  RxList<Routine> get currentRoutines => _currentRoutines;
  RxList<Routine> get myRoutines => _myRoutines;

  Future<void> fetchMyRoutines() async {
    try {
      isLoading.value = true;
      final url = '${AppConstants.baseUrl}/api/v2/routines/user/routines';
      log('Fetching my routines from: $url with token: ${userController.token}');
      log('Fetching my routines from: $url with token: ${userController.user.value.id!}');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
      );
      log('Response status: ${response.statusCode}');
      log('Response status: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        log('Fetched my routines: $responseData');
        _myRoutines.value = (responseData as List)
            .map((data) => Routine.fromJson(data))
            .toList();
      } else {
        Get.snackbar(
          'خطأ',
          'فشل في جلب الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      // Error: e.toString()
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAllRoutines(int bookId) async {
    try {
      isLoading.value = true;
      final url =
          '${AppConstants.baseUrl}/api/v2/routines/user/available-routines/$bookId';
      log('Fetching my routines from: $url with token: ${userController.token}');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
      );
      log('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        allRoutines.value = (responseData as List)
            .map((data) => Routine.fromJson(data))
            .toList();
        allRoutines.sort((a, b) => a.step?.compareTo(b.step ?? 0) ?? 0);
        log('Fetched all routines: ${allRoutines.length} routines');
        update();
      } else {
        Get.snackbar(
          'خطأ',
          'فشل في جلب الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        update();
      }
    } catch (e) {
      // Error: e.toString()
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      update();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> completeRoutineAction(int? id) async {
    try {
      isLoading.value = true;

      final url =
          '${AppConstants.baseUrl}/api/v2/routines/user/routine-logs/${id}/mark-done';
      log('Completing routine with ID: $id at $url');
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
      );
      log('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        log('Routine completed successfully');
        Get.snackbar(
          'نجاح',
          'تم اكمال الروتين بنجاح',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchMyRoutines();
      } else {
        log('Failed to complete routine: ${response.statusCode}');
        Get.snackbar(
          'خطأ',
          'فشل في اكمال الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
      isLoading.value = false;
      update();
    } catch (e) {
      log('Error completing routine: $e');
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      update();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Routine? findMyRoutine(int id) {
    try {
      // filter the routines to find the one with the matching ID
      final routine = _myRoutines.firstWhereOrNull((r) => r.id == id);
      if (routine != null) {
        log('Found routine with ID $id: $routine');
        return routine;
      } else {
        log('No routine found with ID $id');
        return null;
      }
    } catch (e) {
      log('Error fetching routine: $e');
      return null;
    }
  }

  void reorderRoutines(int oldIndex, int newIndex) {
    log("oldIndex $oldIndex");
    log("newIndex $newIndex");
    log("length $_currentRoutines.length");
    if (oldIndex < 0 || oldIndex >= myRoutines.length) return;
    if (newIndex > myRoutines.length) return;

    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final routine = myRoutines.removeAt(oldIndex);
    myRoutines.insert(newIndex, routine);

    final newRoutineId = myRoutines.elementAt(newIndex).id;
    updateRoutine(routineId: newRoutineId, order: newIndex);
  }

  Future<void> createRoutine({
    required int routineId,
    required String frequency,
    required int timesPerPeriod,
    required bool reminder,
    required List<String> reminderTimes,
    required String startDate,
    required int daysCount,
  }) async {
    // Replace with your actual API logic
    final data = {
      "routineId": routineId,
      "frequency": frequency,
      "timesPerPeriod": timesPerPeriod,
      "reminder": reminder,
      "reminderTimes": reminderTimes,
      "startDate": startDate,
      "daysCount": daysCount,
      "order": _myRoutines.length,
    };
    try {
      final url = '${AppConstants.baseUrl}/api/v2/routines/user/routine-logs';
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode != 201) {
        Get.snackbar(
          'خطأ',
          'فشل في اضافة الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
      fetchMyRoutines();

      Get.snackbar("نجاح", "تم اضافة الروتين بنجاح",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      isLoading.value = false;
      update();
    } catch (e) {
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      update();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> updateRoutine({
    int? routineId,
    String? frequency,
    int? timesPerPeriod,
    bool? reminder,
    List<String>? reminderTimes,
    String? startDate,
    int? daysCount,
    int? order,
  }) async {
    // Replace with your actual API logic
    final data = {
      "routineId": routineId,
      "frequency": frequency,
      "timesPerPeriod": timesPerPeriod,
      "reminder": (reminder ?? false) ? 1 : 0,
      "reminderTimes": reminderTimes,
      "startDate": startDate,
      "daysCount": daysCount,
      "order": order
    };
    try {
      final url =
          '${AppConstants.baseUrl}/api/v2/routines/user/routines/$routineId';
      final response = await http.patch(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );
      log("response: ${response.body}");

      if (response.statusCode != 200) {
        Get.snackbar(
          'خطأ',
          'فشل في تحديث الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      fetchMyRoutines();

      Get.snackbar("نجاح", "تم تحديث الروتين بنجاح",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      isLoading.value = false;
      update();
    } catch (e) {
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      update();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> deleteRoutine(int id) async {
    try {
      isLoading.value = true;
      final url =
          '${AppConstants.baseUrl}/api/v2/routines/user/routine-logs/$id';
      log('Deleting routine with ID: $id at $url');
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
      );
      log('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        log('Routine deleted successfully');
        Get.snackbar(
          'نجاح',
          'تم حذف الروتين بنجاح',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        await fetchMyRoutines();
      } else {
        log('Failed to delete routine: ${response.statusCode}');
        Get.snackbar(
          'خطأ',
          'فشل في حذف الروتين.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      log('Error deleting routine: $e');
      Get.snackbar(
        'خطأ',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
      update();
    }
  }
}
