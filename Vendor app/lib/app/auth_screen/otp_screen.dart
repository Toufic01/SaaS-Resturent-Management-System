import 'package:store/app/auth_screen/login_screen.dart';
import 'package:store/app/auth_screen/signup_screen.dart';
import 'package:store/app/dash_board_screens/dash_board_screen.dart';
import 'package:store/app/dash_board_screens/app_not_access_screen.dart';
import 'package:store/app/subscription_plan_screen/subscription_plan_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/controller/otp_controller.dart';
import 'package:store/models/user_model.dart';
import 'package:store/themes/app_them_data.dart';
import 'package:store/themes/round_button_fill.dart';
import 'package:store/utils/dark_theme_provider.dart';
import 'package:store/utils/fire_store_utils.dart';
import 'package:store/utils/notification_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<OtpController>(
        init: OtpController(),
        builder: (controller) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: themeChange.getThem() ? AppThemeData.surfaceDark : AppThemeData.surface,
            ),
            body: controller.isLoading.value
                ? Constant.loader()
                : SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Verify Your Number 📱".tr,
                            style: TextStyle(color: themeChange.getThem() ? AppThemeData.grey50 : AppThemeData.grey900, fontSize: 22, fontFamily: AppThemeData.semiBold),
                          ),
                          Text(
                            "${'Enter the OTP sent to your mobile number.'.tr} ${controller.countryCode.value} ${Constant.maskingString(controller.phoneNumber.value, 3)}".tr,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: themeChange.getThem() ? AppThemeData.grey200 : AppThemeData.grey700,
                              fontSize: 16,
                              fontFamily: AppThemeData.regular,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(
                            height: 60,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: MaterialPinField(
                              length: 6,
                              keyboardType: TextInputType.number,
                              enableAutofill: true,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              hintCharacter: "-",

                              // Controller
                              pinController: controller.otpController.value,

                              // Theme
                              theme: MaterialPinTheme(
                                cellSize: const Size(50, 50),
                                shape: MaterialPinShape.outlined,
                                borderRadius: BorderRadius.circular(10),
                                textStyle: TextStyle(
                                  fontFamily: AppThemeData.regular,
                                  color: themeChange.getThem() ? AppThemeData.grey50 : AppThemeData.grey900,
                                ),
                                hintStyle: TextStyle(
                                  fontFamily: AppThemeData.regular,
                                  color: themeChange.getThem() ? AppThemeData.grey500 : AppThemeData.grey400,
                                ),
                                fillColor: themeChange.getThem() ? AppThemeData.grey900 : AppThemeData.grey50,
                                borderColor: themeChange.getThem() ? AppThemeData.grey900 : AppThemeData.grey300,
                                focusedBorderColor: AppThemeData.secondary300,
                                cursorColor: AppThemeData.secondary300,
                                errorColor: themeChange.getThem() ? AppThemeData.grey600 : AppThemeData.grey300,
                              ),

                              onChanged: (value) {
                                // Optional: handle typing
                              },

                              onCompleted: (pin) async {
                                debugPrint("OTP Completed: $pin");
                                // Call verify method here
                              },
                            ),
                          ),
                          const SizedBox(
                            height: 50,
                          ),
                          RoundedButtonFill(
                            title: "Verify & Next".tr,
                            color: AppThemeData.secondary300,
                            textColor: AppThemeData.grey50,
                            onPress: () async {
                              if (controller.otpController.value.text.length == 6) {
                                ShowToastDialog.showLoader("Verify otp".tr);

                                // Bypassing Firebase Auth verification
                                String? fcmToken = await NotificationService.getToken();
                                String mockUid = "mock_user_${controller.phoneNumber.value}";

                                await FireStoreUtils.userExistOrNot(mockUid).then((userExit) async {
                                  ShowToastDialog.closeLoader();
                                  if (userExit == true) {
                                    UserModel? userModel = await FireStoreUtils.getUserProfile(mockUid);
                                    if (userModel!.role == Constant.userRoleVendor) {
                                      if (userModel.active == true) {
                                        userModel.fcmToken = await NotificationService.getToken();
                                        await FireStoreUtils.updateUser(userModel);
                                        bool isPlanExpire = false;
                                        if (userModel.subscriptionPlan?.id != null) {
                                          if (userModel.subscriptionExpiryDate == null) {
                                            if (userModel.subscriptionPlan?.expiryDay == '-1') {
                                              isPlanExpire = false;
                                            } else {
                                              isPlanExpire = true;
                                            }
                                          } else {
                                            DateTime expiryDate = DateTime.parse(userModel.subscriptionExpiryDate!);
                                            isPlanExpire = expiryDate.isBefore(DateTime.now());
                                          }
                                        } else {
                                          isPlanExpire = true;
                                        }
                                        if (userModel.subscriptionPlanId == null || isPlanExpire == true) {
                                          if (Constant.adminCommission?.isEnabled == false && Constant.isSubscriptionModelApplied == false) {
                                            Get.offAll(const DashBoardScreen());
                                          } else {
                                            Get.offAll(const SubscriptionPlanScreen());
                                          }
                                        } else if (userModel.subscriptionPlan?.features?.restaurantMobileApp == true) {
                                          Get.offAll(const DashBoardScreen());
                                        } else {
                                          Get.offAll(const AppNotAccessScreen());
                                        }
                                      } else {
                                        ShowToastDialog.showToast("This user is disable please contact to administrator".tr);
                                        Get.offAll(const LoginScreen());
                                      }
                                    } else {
                                      Get.offAll(const LoginScreen());
                                      ShowToastDialog.showToast("This user is not created in store application.".tr);
                                    }
                                  } else {
                                    UserModel userModel = UserModel();
                                    userModel.id = mockUid;
                                    userModel.countryCode = controller.countryCode.value;
                                    userModel.countryISOCode = controller.countryISOCode.value;
                                    userModel.phoneNumber = controller.phoneNumber.value;
                                    userModel.fcmToken = fcmToken;
                                    userModel.provider = 'phone';

                                    Get.off(const SignupScreen(), arguments: {
                                      "userModel": userModel,
                                      "type": "mobileNumber",
                                    });
                                  }
                                });
                              } else {
                                ShowToastDialog.showToast("Enter Valid otp".tr);
                              }
                            },
                          ),
                          const SizedBox(
                            height: 40,
                          ),
                          Text.rich(
                            textAlign: TextAlign.start,
                            TextSpan(
                              text: "${'Did’t receive any code? '.tr} ",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                fontFamily: AppThemeData.medium,
                                color: themeChange.getThem() ? AppThemeData.grey100 : AppThemeData.grey800,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      controller.otpController.value.clear();
                                      controller.sendOTP();
                                    },
                                  text: 'Send Again'.tr,
                                  style: TextStyle(
                                      color: themeChange.getThem() ? AppThemeData.secondary300 : AppThemeData.secondary300,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                      fontFamily: AppThemeData.medium,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppThemeData.secondary300),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
          );
        });
  }
}
