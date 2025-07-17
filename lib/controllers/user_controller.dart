import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:thamra/utils/app_constants.dart';

import '../models/user_model.dart';
import '../services/local_storage_service.dart';

class UserController extends GetxController {
  final user = dummyUser.obs;
  late RxList<String> editableGoals;
  String token = '';
  RxBool isLoading = false.obs;
  bool get isSubscribed => user.value.isSubscribed;
  TextEditingController userEmailController = TextEditingController();
  TextEditingController fullNameController = TextEditingController();
  TextEditingController currentPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  void updateUser(UserModel updatedUser, String newToken) {
    user.value = updatedUser;
    token = newToken;
  }

  var selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      selectedImage.value = File(pickedFile.path);
    }
  }

  @override
  void onInit() {
    super.onInit();
    editableGoals = RxList<String>.from(user.value.userGoals ?? []);

    ever(user, (_) {
      editableGoals.value = user.value.userGoals ?? [];
    });
  }

  void removeGoal(String goal) {
    editableGoals.remove(goal);
  }

  Future<bool> changePassword() async {
    isLoading.value = true;

    try {
      if (currentPasswordController.text.length < 6 ||
          newPasswordController.text.length < 6) {
        // Oops - Password must be at least 6 characters long
        Get.snackbar("عذرًا", "يجب أن تتكون كلمة المرور من 6 أحرف على الأقل",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );

        return false;
      }
      final url =
          '${AppConstants.baseUrl}/api/v2/user/edit?userId=${user.value.id}';
      var request = http.MultipartRequest('PUT', Uri.parse(url));

      print('CURRENT PASSWORD ${currentPasswordController.text}');
      print('NEW PASSWORD ${newPasswordController.text}');
      request.fields['currentPassword'] = currentPasswordController.text.trim();
      request.fields['newPassword'] = newPasswordController.text.trim();

      // Send request
      var response = await request.send();

      final responseBody = await response.stream.bytesToString();
      isLoading.value = false;

      print("Response Body: $responseBody");
      print("Response Code: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = json.decode(responseBody);
        print("Success: $jsonResponse");
        //Get.snackbar("Success", "Password Changed Successfully!");
        currentPasswordController.clear();
        newPasswordController.clear();
        return true;
      } else {
        final errorMessage =
            json.decode(responseBody)['message'] ?? "Failed to change profile.";
        print(errorMessage);
        //Get.snackbar("Error", errorMessage);
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      print("Error: $e");
      //Get.snackbar("Error", "An unexpected error occurred!");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> editProfile() async {
    isLoading.value = true;

    try {
      if (fullNameController.text.isEmpty) {
        // Oops - Name is required
        Get.snackbar("عذرًا", "الاسم مطلوب",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
      final url =
          '${AppConstants.baseUrl}/api/v2/user/edit?userId=${user.value.id}';
      var request = http.MultipartRequest('PUT', Uri.parse(url));

      request.fields['name'] = fullNameController.text;

      request.fields['myGoals'] = editableGoals.join(',');

      if (selectedImage.value != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'profilePic',
          selectedImage.value!.path,
        ));
      }
      print('Sending goals: ${editableGoals.toList()}');
      print(fullNameController.text);

      // Send request
      var response = await request.send();

      final responseBody = await response.stream.bytesToString();
      isLoading.value = false;

      print("Response Body: $responseBody");
      print("Response Code: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = json.decode(responseBody);
        print("Success: $jsonResponse");
        user.value = UserModel.fromJson(jsonResponse['user']);
        await LocalStorageService.saveUserToPrefs(user.value);
        //Get.snackbar("Success", "Profile Edited Successfully!");
        return true;
      } else {
        final errorMessage =
            json.decode(responseBody)['message'] ?? "Failed to edit profile.";
        print(errorMessage);
        //Get.snackbar("Error", errorMessage);
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      print("Error: $e");
      //Get.snackbar("Error", "An unexpected error occurred!");
      return false;
    } finally {
      isLoading.value = false;
      selectedImage.value = null;
    }
  }

  Future<bool> fetchUserById() async {
    isLoading.value = true;
    try {
      final url =
          '${AppConstants.baseUrl}/api/v2/user/checkById?id=${user.value.id}';

      final response = await http.get(Uri.parse(url));
      print("GET Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true) {
          // Update the user model using the response from the API
          user.value = UserModel.fromJson(jsonResponse['user']);
          await LocalStorageService.saveUserToPrefs(user.value);
          //Get.snackbar("Success", jsonResponse['message']);
          return true;
        } else {
          //Get.snackbar("Error", jsonResponse['message']);
          return false;
        }
      } else {
        final errorMessage =
            json.decode(response.body)['message'] ?? "Failed to fetch user.";
        print(errorMessage);
        //Get.snackbar("Error", errorMessage);
        return false;
      }
    } catch (e) {
      print("Error fetching user by id: $e");
      //Get.snackbar("Error", "An unexpected error occurred!");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> deleteAccount() async {
    isLoading.value = true;
    final userId = user.value.id;
    try {
      final url = '${AppConstants.baseUrl}/api/v2/user/delete?userId=$userId';
      final response = await http.delete(Uri.parse(url));

      print(
          "This is the response body of deactivate account: ${response.body}");
      print(
          "This is the response status code of deactivate account: ${response.statusCode}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["status"] == true) {
          user.value = dummyUser;
          LocalStorageService.clearUserAndTokenFromPrefs();
          print("Account deactivated successfully.");
          return true;
        } else {
          print("Failed to deactivate account: ${data['message']}");
          return false;
        }
      } else {
        print("Failed to deactivate account: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error deactivating account: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
