import 'dart:developer';

import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../models/notification_model.dart';

class NotificationController extends GetxController {
  var notifications = <NotificationModel>[].obs;
  var isLoading = false.obs;
  var error = ''.obs;

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    error.value = '';
    try {
      var headers = {
        'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjExMywiZW1haWwiOiJ0QHQuY29tIiwiaWF0IjoxNzU0NDcyMjIwfQ.ClEPL-aUw9gTMfHpfrNpvoui59q68cupCL1DjODU6PY'
      };
      var dio = Dio();
      var response = await dio.request(
        'https://back.thamragroup.com/api/v2/notifications/113?offset=0&limit=10',
        options: Options(
          method: 'GET',
          headers: headers,
        ),
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        log('Notifications fetched successfull y : ${response.data['data']}');
        notifications.value = (response.data['data'] as List)
            .map((e) => NotificationModel.fromJson(e))
            .toList();
      } else {
        error.value = response.statusMessage ?? 'Unknown error';
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
