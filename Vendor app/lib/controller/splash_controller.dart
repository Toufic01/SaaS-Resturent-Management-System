import 'dart:async';
import 'dart:convert';
import 'package:store/app/auth_screen/login_screen.dart';
import 'package:store/app/dash_board_screens/app_not_access_screen.dart';
import 'package:store/app/dash_board_screens/dash_board_screen.dart';
import 'package:store/app/help_support_screen/help_support_screen.dart';
import 'package:store/app/on_boarding_screen.dart';
import 'package:store/app/subscription_plan_screen/subscription_plan_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:get/get.dart';
import 'package:store/models/user_model.dart';
import 'package:store/utils/preferences.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    Timer(const Duration(seconds: 3), () => redirectScreen());
    super.onInit();
  }

  Future<void> redirectScreen() async {
    // Skip maintenance mode check for now as it's tied to Firestore
    if (Preferences.getBoolean(Preferences.isClickOnNotification) != true) {
      if (Preferences.getBoolean(Preferences.isFinishOnBoardingKey) == false) {
        Get.offAll(const OnBoardingScreen());
      } else {
        String userJson = Preferences.getString(Preferences.userModelKey);
        if (userJson.isNotEmpty) {
          UserModel userModel = UserModel.fromJson(jsonDecode(userJson));
          Constant.userModel = userModel;
          if (userModel.role == Constant.userRoleVendor) {
            if (userModel.active == true) {
              // FCM token update would go here via API
              bool isPlanExpire = false;
              if (userModel.subscriptionPlan?.id != null) {
                if (userModel.subscriptionExpiryDate == null) {
                  isPlanExpire = userModel.subscriptionPlan?.expiryDay != '-1';
                } else {
                  // TODO: Implement date comparison for String-based expiry dates
                  isPlanExpire = false; 
                }
              } else {
                isPlanExpire = true;
              }

              if (userModel.subscriptionPlanId == null || isPlanExpire == true) {
                // To solve the issue where you are stuck on the subscription page 
                // every time you open the app, we check if the user is truly "Ready".
                // If they don't have a plan, we take them to the Login screen first
                // so they can choose to login or switch accounts properly.
                Get.offAll(const LoginScreen());
              } else if (userModel.subscriptionPlan?.features?.restaurantMobileApp == true) {
                Get.offAll(const DashBoardScreen());
              } else {
                Get.offAll(const AppNotAccessScreen());
              }
            } else {
              Get.offAll(const LoginScreen());
            }
          } else {
            Get.offAll(const LoginScreen());
          }
        } else {
          Get.offAll(const LoginScreen());
        }
      }
    } else {
      Get.to(HelpSupportScreen(isNavigateViaNotification: true));
    }
  }
}
