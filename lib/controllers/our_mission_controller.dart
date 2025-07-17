import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/utils/app_constants.dart';

import '../models/our_mission_model.dart';

class OurMissionController extends GetxController {
  static const String apiUrl = "${AppConstants.baseUrl}/api/v2/mission/";
  var isLoading = false.obs;
  var mission = Rxn<OurMissionModel>();

  @override
  void onInit() {
    super.onInit();
    fetchMission();
  }

  // Method to fetch mission data from API.
  Future<void> fetchMission() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        mission.value = OurMissionModel.fromJson(data);
      } else {
        Get.snackbar("Error", "Server Error: ${response.statusCode}");
      }
    } catch (e) {
      Get.snackbar("Error", "Error fetching data: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
