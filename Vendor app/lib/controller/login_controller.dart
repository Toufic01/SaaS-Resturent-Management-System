import 'dart:convert';
import 'package:store/app/auth_screen/signup_screen.dart';
import 'package:store/app/dash_board_screens/app_not_access_screen.dart';
import 'package:store/app/dash_board_screens/dash_board_screen.dart';
import 'package:store/app/subscription_plan_screen/subscription_plan_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/models/user_model.dart';
import 'package:store/service/api.dart';
import 'package:store/utils/notification_service.dart';
import 'package:store/utils/preferences.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class LoginController extends GetxController {
  //Owner
  Rx<TextEditingController> emailEditingControllerOwner = TextEditingController().obs;
  Rx<TextEditingController> passwordEditingControllerOwner = TextEditingController().obs;
  RxBool passwordVisibleOwner = true.obs;

  RxInt selectedTabbar = 0.obs;

//employee
  Rx<TextEditingController> emailEditingControllerEmployee = TextEditingController().obs;
  Rx<TextEditingController> passwordEditingControllerEmployee = TextEditingController().obs;
  RxBool passwordVisible = true.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> onwerloginWithEmailAndPassword() async {
    ShowToastDialog.showLoader("Please wait.".tr);
    
    Map<String, dynamic> body = {
      'email': emailEditingControllerOwner.value.text.toLowerCase().trim(),
      'password': passwordEditingControllerOwner.value.text.trim(),
    };

    final response = await API.handleApiRequest(
      request: () => http.post(
        Uri.parse(API.login),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );

    if (response != null && response['success'] == true) {
      UserModel userModel = UserModel.fromJson(response['data']);
      Constant.userModel = userModel;
      await Preferences.setString(Preferences.userModelKey, jsonEncode(userModel.toJson()));

      if (userModel.role == Constant.userRoleVendor) {
        if (userModel.active == true) {
          userModel.fcmToken = await NotificationService.getToken();
          
          bool isPlanExpire = true;
          if (userModel.subscriptionPlanId != null && userModel.subscriptionPlanId!.isNotEmpty) {
            if (userModel.subscriptionExpiryDate == null) {
               // If no expiry date but has plan, check if it's a legacy or trial thing, 
               // but usually we should have a date. 
               // Let's assume for now if they have a plan ID and no expiry, it might be expired or needs renewal
               isPlanExpire = true; 
            } else {
              DateTime expiryDate = DateTime.parse(userModel.subscriptionExpiryDate!);
              isPlanExpire = expiryDate.isBefore(DateTime.now());
            }
          } else {
            isPlanExpire = true;
          }

          if (isPlanExpire == false) {
             Get.offAll(const DashBoardScreen());
          } else {
            if (Constant.adminCommission?.isEnabled == false && Constant.isSubscriptionModelApplied == false) {
              Get.offAll(const DashBoardScreen());
            } else {
              Get.offAll(const SubscriptionPlanScreen());
            }
          }
        } else {
          ShowToastDialog.showToast("This user is disable please contact to administrator".tr);
        }
      } else {
        ShowToastDialog.showToast("This user is not created in store application.".tr);
      }
    } else {
      ShowToastDialog.showToast(response != null ? response['error'] : "Login failed");
    }
    ShowToastDialog.closeLoader();
  }

  Future<void> loginWithGoogle() async {
    ShowToastDialog.showToast("Google login bypassed for now.".tr);
  }

  Future<void> loginWithApple() async {
    ShowToastDialog.showToast("Apple login bypassed for now.".tr);
  }

  Future<void> employeeloginWithEmailAndPassword() async {
    ShowToastDialog.showLoader("Please wait.".tr);
    // Similar to owner login but for employees
    Map<String, dynamic> body = {
      'email': emailEditingControllerEmployee.value.text.toLowerCase().trim(),
      'password': passwordEditingControllerEmployee.value.text.trim(),
    };

    final response = await API.handleApiRequest(
      request: () => http.post(
        Uri.parse(API.login),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );

    if (response != null && response['success'] == true) {
       UserModel userModel = UserModel.fromJson(response['data']);
       if (userModel.role == Constant.userRoleEmployee) {
          Constant.userModel = userModel;
          await Preferences.setString(Preferences.userModelKey, jsonEncode(userModel.toJson()));
          Get.offAll(const DashBoardScreen());
       } else {
          ShowToastDialog.showToast("Access denied: Not an employee account.".tr);
       }
    }
    ShowToastDialog.closeLoader();
  }
}
