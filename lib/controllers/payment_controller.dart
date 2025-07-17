import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:thamra/controllers/user_controller.dart';
import 'package:thamra/services/local_storage_service.dart';
import 'package:thamra/utils/app_constants.dart';

import '../models/subscription_model.dart';
import '../views/Home/nav_bar_screen.dart';
import 'navigation_controller.dart';

class PaymentController extends GetxController {
var isSwitched = false.obs;
RxBool isOtpLoading = false.obs;
RxInt remainingTime = 30.obs;
Timer? _otpTimer;

  void toggleSwitch(bool value) {
    isSwitched.value = value;
  }
  var isPlaying = false.obs;

  void togglePlayPause() {
    isPlaying.toggle();
  }



  Rx<Map<String, dynamic>?> paymentIntent = Rx<Map<String, dynamic>?>(null);
  var isLoading = false.obs;
  Rx<Subscription?> subscription = Rx<Subscription?>(null);
RxList<Map<String, dynamic>> paymentHistory = <Map<String, dynamic>>[].obs;
  final UserController userController = Get.find();
  Future<bool> makePayment(String amount) async {
    try {
      isLoading.value = true;

      paymentIntent.value = await createPaymentIntent(amount);

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent.value!['client_secret'],
          style: ThemeMode.dark,
          merchantDisplayName: 'Thamra',
          primaryButtonLabel: 'Pay \$$amount',
        ),
      );

      await displayPaymentSheet();

      String paymentIntentId = paymentIntent.value!['id'];
      var detailedPaymentData = await retrievePaymentData(paymentIntentId);

      bool success = await createPaymentBackend(detailedPaymentData, paymentIntentId);
      isLoading.value = false;
      Get.back();
      Get.snackbar(
        'نجاح',
        'تم الاشتراك بنجاح.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return success;
    } catch (err) {
      print('Error in makePayment: $err');
      // OOPS: Payment was not successful
      Get.snackbar(
        'عذرًا',
        'فشل الدفع.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> displayPaymentSheet() async {
    try {
      isLoading.value = true;
      await Stripe.instance.presentPaymentSheet();
      isLoading.value = false;
    } on StripeException catch (e) {
      print('StripeException in displayPaymentSheet: $e');
      isLoading.value = false;
      throw Exception('Payment failed: $e');
    } catch (e) {
      print('Error in displayPaymentSheet: $e');
      isLoading.value = false;
      throw Exception('Payment failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchSubscriptionDetails() async {
    try {
      isLoading.value = true;
      final url =
          '${AppConstants.baseUrl}/api/v2/subscriptions/get/${userController.user.value.id}';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
      );
      print("This is the uid of the user ${userController.user.value.id}");
      print("THIS IS THE RESPONSE BODY OF FETCH SUBSCRIPTION DETAILS");
 print("This is the status code of fetch subscription details ${response.statusCode}");
 print("This is the response body of fetch subscription details ${response.body}");
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        subscription.value = Subscription.fromJson(responseData);
      } else {
        Get.snackbar(
          'خطأ',
          'فشل في جلب تفاصيل الاشتراك.',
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
      print("This is the error of fetch subscription details $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> createPaymentIntent(String amount) async {
    try {
      isLoading.value = true;
      // Convert amount to the smallest currency unit
      int amountInSmallestUnit = (double.parse(amount) * 100).toInt();

      Map<String, dynamic> body = {
        'amount': amountInSmallestUnit.toString(),
        'currency': 'usd',
      };

      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET_KEY']}',
          'Content-Type': 'application/x-www-form-urlencoded'
        },
        body: body,
      );

      print('Payment Intent Response: ${response.body}');
      isLoading.value = false;
      return json.decode(response.body);
    } catch (err) {
      print('Error in createPaymentIntent: $err');
      isLoading.value = false;
      throw Exception(err.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, dynamic>> retrievePaymentData(
      String paymentIntentId) async {
    try {
      isLoading.value = true;
      var response = await http.get(
        Uri.parse('https://api.stripe.com/v1/payment_intents/$paymentIntentId'),
        headers: {
          'Authorization': 'Bearer ${dotenv.env['STRIPE_SECRET_KEY']}',
        },
      );
      print('Retrieve Payment Data Response: ${response.body}');
      return json.decode(response.body);
    } catch (err) {
      print('Error in retrievePaymentData: $err');
      throw Exception('Failed to retrieve payment data: $err');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createPaymentBackend(
      Map<String, dynamic> detailedPaymentData, String paymentIntentId) async {
    try {
      isLoading.value = true;

      final body = jsonEncode({
        'userId': userController.user.value.id,
        'paymentId': paymentIntentId,
      });

      print("The body is $body");

      const url = '${AppConstants.baseUrl}/api/v2/subscriptions/create';
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer ${userController.token}',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      print('Response from payment create API: ${response.body}');
      print("Status code: ${response.statusCode}");

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('Response Data: $responseData');

        // Get.dialog(
        //   TransactionSuccessDialog(
        //     amount: premiumController
        //         .subscriptions[premiumController.selectedPlanIndex.value].price
        //         .toStringAsFixed(2),
        //     cardHolderName: userController.user.value!.name,
        //     currency: userController.user.value!.currency,
        //     date: dateTime['date']!,
        //     time: dateTime['time']!,
        //     transactionId: detailedPaymentData['id'],
        //   ),
        //   barrierDismissible: false,
        // );
        userController.user.update((val) {
          val?.isSubscribed = true;
        });
        LocalStorageService.saveUserToPrefs(userController.user.value);
        return responseData['status'] == true;
      } else {
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'عذرًا',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      return false;
    } finally {
      isLoading.value = false;
    }
  }
Future<void> pauseSubscription() async {
  try {
    isLoading.value = true;

    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/api/v2/userSubscription/status/pause'),
      headers: {
        'Authorization': 'Bearer ${userController.token}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userController.user.value.id,
      }),
    );
    print("This is the response of pause subscription ${response.body}");

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['status'] == true) {
      // Success: Subscription paused successfully
      Get.snackbar(
        'نجاح',
        'تم إيقاف الاشتراك مؤقتًا بنجاح.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      userController.user.update((val) {
        val?.isSubscribed = false;
      });
      LocalStorageService.saveUserToPrefs(userController.user.value);


      Get.offAll(()=>BottomNavBarScreen());
      /*Get.offAll(() {
        final navController = Get.isRegistered<NavigationController>()
            ? Get.find<NavigationController>()
            : Get.put(NavigationController());

        navController.setIndex(3);
        return BottomNavBarScreen();
      });*/

    } else {
      Get.snackbar(
        'خطأ',
        responseData['message'] ?? 'فشل إيقاف الاشتراك مؤقتًا.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

    }
  } catch (e) {
// Error: An unexpected error occurred
    Get.snackbar(
      'خطأ',
      'حدث خطأ غير متوقع.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  } finally {
    isLoading.value = false;
  }
}
Future<void> resumeSubscription() async {
  try {
    isLoading.value = true;

    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/api/v2/userSubscription/status/start'),
      headers: {
        'Authorization': 'Bearer ${userController.token}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userController.user.value.id,
      }),
    );

    print("This is the response of resume subscription ${response.body}");
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['status'] == true) {
      // Success: Subscription resumed successfully
      Get.snackbar(
        'نجاح',
        'تم استئناف الاشتراك بنجاح.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      userController.user.update((val) {
        val?.isSubscribed = true;
      });
      LocalStorageService.saveUserToPrefs(userController.user.value);
      /*Get.offAll(() {
        final navController = Get.isRegistered<NavigationController>()
            ? Get.find<NavigationController>()
            : Get.put(NavigationController());

        navController.setIndex(3);
        return BottomNavBarScreen();
      });*/

      Get.offAll(()=>BottomNavBarScreen());
    } else {
      // Error: responseData['message'] ?? 'Resume failed'
      Get.snackbar(
        'خطأ',
        responseData['message'] ?? 'فشل في استئناف الاشتراك.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  } catch (e) {
    // Error: An unexpected error occurred
    Get.snackbar(
      'خطأ',
      'حدث خطأ غير متوقع.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  } finally {
    isLoading.value = false;
  }
}

Future<void> stopSubscription() async {
  try {
    isLoading.value = true;

    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/api/v2/userSubscription/status/stop'),
      headers: {
        'Authorization': 'Bearer ${userController.token}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userController.user.value.id,
      }),
    );

    print("This is the response of stop subscription ${response.body}");
    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200 && responseData['status'] == true) {
      Get.snackbar(
        'نجاح',
        'تم إلغاء الاشتراك بنجاح.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      userController.user.update((val) {
        val?.isSubscribed = false;
      });
      LocalStorageService.saveUserToPrefs(userController.user.value);

      /*Get.offAll(() {
        final navController = Get.isRegistered<NavigationController>()
            ? Get.find<NavigationController>()
            : Get.put(NavigationController());

        navController.setIndex(3);
        return BottomNavBarScreen();
      });*/

      Get.offAll(()=>BottomNavBarScreen());

    } else {
      // Error: responseData['message'] ?? 'Cancellation failed'
      Get.snackbar(
        'خطأ',
        responseData['message'] ?? 'فشل في إلغاء الاشتراك.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  } catch (e) {
    Get.snackbar(
      'خطأ',
      'حدث خطأ غير متوقع.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  } finally {
    isLoading.value = false;
  }
}

Future<void> fetchPaymentHistory() async {
  try {
    isLoading.value = true;
    final url = '${AppConstants.baseUrl}/api/v2/user/paymentHistory?userId=${userController.user.value.id}';

  //  final url = '${AppConstants.baseUrl}/api/v2/user/paymentHistory?userId=1';
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer ${userController.token}',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      paymentHistory.value = List<Map<String, dynamic>>.from(data['data']);
    } else {
      Get.snackbar(
        'خطأ',
        'فشل في جلب سجل الدفعات.',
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


Future<bool> sendOtp(String email) async {
  try {
    isOtpLoading.value = true;
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/v2/otp/sendOtp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    print("Otp sent to email: $email");
    print('Response from sendOtp: ${response.body}');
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
    isOtpLoading.value = false;
  }
}

Future<bool> verifyOtp(String email, String otp) async {
  try {
    isOtpLoading.value = true;
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/v2/otp/verifyOtp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );

    print("The response of verify otp is ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == true) {
        Get.snackbar(
          'نجاح',
          'تم التحقق من رمز التحقق بنجاح.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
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
    Get.snackbar(
      'خطأ',
      'حدث خطأ: $e',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return false;
  } finally {
    isOtpLoading.value = false;
  }
}

void startOtpTimer() {
  _otpTimer?.cancel();
  remainingTime.value = 30;
  _otpTimer = Timer.periodic(Duration(seconds: 1), (timer) {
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
  print('Resend OTP');
}


}
