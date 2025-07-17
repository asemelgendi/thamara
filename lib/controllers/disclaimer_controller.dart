import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/utils/app_constants.dart';

import '../models/disclaimer_model.dart';

class DisclaimerController extends GetxController {
  static const String apiUrl = "${AppConstants.baseUrl}/api/v2/disclaimer/";
  var isLoading = false.obs;
  var disclaimer = Rxn<DisclaimerModel>();

  @override
  void onInit() {
    super.onInit();
    fetchDisclaimer();
  }

  Future<void> fetchDisclaimer() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        disclaimer.value = DisclaimerModel.fromJson(data);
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
