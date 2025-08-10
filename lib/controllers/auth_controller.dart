import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/models/user_model.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/utils/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/views/onboarding/sign_in_screen.dart';
import 'package:thamra/services/notifications/firebase_messaging_service.dart';

class AuthController extends GetxController {
  var isAccepted = false.obs;
  var isPasswordObscured = true.obs;
  var isRememberMe = false.obs;
  var remainingTime = 30.obs;
  Timer? _timer;
  final RxBool isLoading = false.obs;

  var selectedGoals = <String>[].obs;

//resetpassword
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController newConfirmPasswordController = TextEditingController();
  var isNewPasswordObscured = true.obs;
  var isConfirmNewPasswordObscured = true.obs;
  final RxBool isResetPasswordLoading = false.obs;
  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<bool> loginUser(String email, String password) async {
    isLoading.value = true;

    try {
      // Get FCM token
      final fcmToken = await FirebaseMessagingService.instance().getFcmToken();
      log("login with mail token $fcmToken");
      var body = {
        "email": email,
        "password": password ,
        "fcmToken": fcmToken ?? '',
      } ;

      log("📤 [loginUser] Request Body: ${jsonEncode(body)}");
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/user/signin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print("$fcmToken");
        final data = jsonDecode(response.body);log("response of login:$data");
        if (data['status'] == true) {
          final UserController userController =
              Get.isRegistered<UserController>()
                  ? Get.find<UserController>()
                  : Get.put(UserController(), permanent: true);
          final userModel = UserModel.fromJson(data['user']);
          userController.updateUser(userModel, data['token']);
          await LocalStorageService.saveUserToPrefs(userController.user.value);
          await LocalStorageService.saveTokenToPrefs(userController.token);
          http.put(
            Uri.parse('${AppConstants.baseUrl}/api/v2/user/updateFcmToken'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${data['token']}',
            },
            body: jsonEncode({
              'fcmToken': fcmToken,
            }),
          ) ;

          Get.snackbar(
            'نجاح',
            'تم تسجيل الدخول بنجاح!',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        } else {
          Get.snackbar(
            'خطأ',
            data['message'] ?? 'فشل تسجيل الدخول.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'فشل تسجيل الدخول.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      // Show exception error
      Get.snackbar(
        'خطأ',
        'حدث خطأ: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signupUser(String name, String email, String password) async {
    isLoading.value = true;
    try {
      // Get FCM token
      final fcmToken = await FirebaseMessagingService.instance().getFcmToken();
      log("login with  register token $fcmToken");
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/user/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,   'fcmToken': fcmToken ?? '',
         // 'myGoals': selectedGoals.join(','),
          'myGoals': 'static_goal1,static_goal2',

        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          Get.off(() => SignInScreen());

          Get.snackbar(
            'نجاح',
            'تم إنشاء الحساب بنجاح. الرجاء تسجيل الدخول باستخدام نفس البيانات.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        } else {
          Get.snackbar(
            'خطأ',
            data['message'] ?? 'حدث خطأ ما.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'حدث خطأ ما.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ. الرجاء المحاولة مرة أخرى.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signInWithGoogle(String email, String? profilePic, String name) async {
    isLoading.value = true;

    const url = '${AppConstants.baseUrl}/api/v2/user/signInwithGoogle';
    log("🔗 [signInWithGoogle] URL: $url");

    final body = {
      "email": email,
      "profilePic": profilePic,
      "name": name,
    };
    log("📤 [signInWithGoogle] Request Body: ${jsonEncode(body)}");

    try {
      // Get FCM token
      final fcmToken = await FirebaseMessagingService.instance().getFcmToken();
      log("📥 [signInWithGoogle] FCM Token: $fcmToken");
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},

        body: jsonEncode({
          "email": email,
          "profilePic": profilePic,
          "name": name,
          "fcmToken": fcmToken ?? '',
        }),

      );

      log("📥 [signInWithGoogle] Response Status Code: ${response.statusCode}");
      log("📥 [signInWithGoogle] Raw Response Body: ${response.body}");

      final data = jsonDecode(response.body);
      log("📄 [signInWithGoogle] Decoded Response: $data");

      if ((response.statusCode == 200 || response.statusCode == 201) && data['status'] == true) {
        final token = data['token'];
        final userJson = data['user'];
        log("✅ [signInWithGoogle] Token: $token");
        log("👤 [signInWithGoogle] User JSON: $userJson");

        Get.snackbar(
          'نجاح',
          'تم تسجيل الدخول باستخدام Google بنجاح!',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        final UserController userController = Get.isRegistered<UserController>()
            ? Get.find<UserController>()
            : Get.put(UserController(), permanent: true);

        final userModel = UserModel.fromJson(userJson);

        userController.updateUser(userModel, token ?? '');

        await LocalStorageService.saveUserToPrefs(userController.user.value);
        await LocalStorageService.saveTokenToPrefs(userController.token);
        http.put(
          Uri.parse('${AppConstants.baseUrl}/api/v2/user/updateFcmToken'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${data['token']}',
          },
          body: jsonEncode({
            'fcmToken': fcmToken,
          }),
        ) ;
        return true;
      } else {
        log("❌ [signInWithGoogle] Login failed. Message: ${data['message']}");
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'فشل تسجيل الدخول.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (error, stacktrace) {
      log("💥 [signInWithGoogle] Exception occurred: $error");
      log("🧱 [signInWithGoogle] Stacktrace: $stacktrace");

      Get.snackbar(
        'خطأ',
        'حدث خطأ. الرجاء المحاولة مرة أخرى.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

//Forget Password Api's
  Future<bool> resetPassword(String email, String password) async {
    isResetPasswordLoading.value = true;

    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/api/v2/user/resetPassword'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          Get.snackbar(
            'نجاح',
            'تم إعادة تعيين كلمة المرور بنجاح. يمكنك الآن تسجيل الدخول باستخدام الكلمة الجديدة.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        } else {
          Get.snackbar(
            'خطأ',
            data['message'] ?? 'فشل في إعادة تعيين كلمة المرور.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'فشل في إعادة تعيين كلمة المرور.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ ما.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isResetPasswordLoading.value = false;
    }
  }

  Future<bool> sendOtp(String email) async {
    try {
      isResetPasswordLoading.value = true;

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/otp/sendOtp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
       if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          Get.snackbar(
            'نجاح',
            'تم إرسال رمز التحقق إلى بريدك الإلكتروني.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        } else {
          Get.snackbar(
            'خطأ',
            data['message'] ?? 'فشل في إرسال رمز التحقق.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
      } else {
        final data = jsonDecode(response.body);
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'فشل في إرسال رمز التحقق.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ. الرجاء المحاولة مرة أخرى.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isResetPasswordLoading.value = false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {

    try {
      isResetPasswordLoading.value = true;
      final reversedOtp = otp.split('').reversed.join();

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/api/v2/otp/verifyOtp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': reversedOtp,
        }),
      );

       if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          // OTP verified successfully
          Get.snackbar(
            'نجاح',
            'تم التحقق من رمز التحقق بنجاح.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );
          return true;
        } else {
          // Error message from response
          Get.snackbar(
            'خطأ',
            data['message'] ?? 'فشل في التحقق من رمز التحقق.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
      } else {
        // Handle non-200 responses
        final data = jsonDecode(response.body);
        Get.snackbar(
          'خطأ',
          data['message'] ?? 'فشل في التحقق من رمز التحقق.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      // Handle exceptions
      Get.snackbar(
        'خطأ',
        'حدث خطأ: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false;
    } finally {
      isResetPasswordLoading.value = false;
    }
  }

  void startOtpTimer() {
    _timer?.cancel();
    remainingTime.value = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendOtp(String email) async {
    final res = await sendOtp(email);
    if (res) {
      remainingTime.value = 30;
      startOtpTimer();
    }


  }

  void toggleCheckbox() {
    isAccepted.value = !isAccepted.value;
  }

  bool validateSignupForm(
      String name, String email, String password, RxBool isAccepted) {
    if (name.isEmpty) {
      Get.snackbar(
        'خطأ',
        'الاسم مطلوب.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false;
    }

    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(name)) {
      Get.snackbar(
        'خطأ',
        'يجب أن يحتوي الاسم على أحرف ومسافات فقط.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false;
    }

    if (email.isEmpty) {
      Get.snackbar(
        'خطأ',
        'البريد الإلكتروني مطلوب.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false;
    }

    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
        .hasMatch(email)) {
      Get.snackbar(
        'خطأ',
        'تنسيق البريد الإلكتروني غير صالح.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.isEmpty) {
      Get.snackbar(
        'خطأ',
        'كلمة المرور مطلوبة.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.length < 6) {
      Get.snackbar(
        'خطأ',
        'يجب أن تكون كلمة المرور 6 أحرف على الأقل.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!isAccepted.value) {
      Get.snackbar(
        'خطأ',
        'يجب أن توافق على الشروط والأحكام.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  bool validateSigninForm(String email, String password) {
    if (email.isEmpty) {
      Get.snackbar(
        'Error',
        'Email is required.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
        .hasMatch(email)) {
      Get.snackbar(
        'خطأ',
        'البريد الإلكتروني مطلوب.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.isEmpty) {
      Get.snackbar(
        'خطأ',
        'كلمة المرور مطلوبة.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (password.length < 6) {
      Get.snackbar(
        'خطأ',
        'يجب أن تكون كلمة المرور 6 أحرف على الأقل.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  void togglePasswordVisibility() {
    isPasswordObscured.value = !isPasswordObscured.value;
  }

  void toggleCheckboxRemember() {
    isRememberMe.value = !isRememberMe.value;
  }

  ///for resetPassword
  void toggleNewPasswordVisibility() {
    isNewPasswordObscured.value = !isNewPasswordObscured.value;
  }

  void toggleConfirmNewPasswordVisibility() {
    isConfirmNewPasswordObscured.value = !isConfirmNewPasswordObscured.value;
  }
}
