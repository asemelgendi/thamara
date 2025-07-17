import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/utils/app_constants.dart';

import '../models/terms_and_condition_model.dart';

class TermsController extends GetxController {
  static const String apiUrl =
      "${AppConstants.baseUrl}/api/v2/terms-and-conditions/";

  var isLoading = false.obs;
  var terms = Rxn<TermsAndConditionsModel>();

  @override
  void onInit() {
    super.onInit();
    fetchTerms();
  }

  Future<void> fetchTerms() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        terms.value = TermsAndConditionsModel.fromJson(data);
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
