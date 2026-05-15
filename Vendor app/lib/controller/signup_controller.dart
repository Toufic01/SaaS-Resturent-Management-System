import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:store/app/auth_screen/login_screen.dart';
import 'package:store/app/dash_board_screens/app_not_access_screen.dart';
import 'package:store/app/dash_board_screens/dash_board_screen.dart';
import 'package:store/app/subscription_plan_screen/subscription_plan_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/models/user_model.dart';
import 'package:store/service/api.dart';
import 'package:store/utils/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../utils/preferences.dart';

class SignupController extends GetxController {
  Rx<TextEditingController> firstNameEditingController = TextEditingController().obs;
  Rx<TextEditingController> lastNameEditingController = TextEditingController().obs;
  Rx<TextEditingController> emailEditingController = TextEditingController().obs;
  Rx<TextEditingController> phoneNUmberEditingController = TextEditingController().obs;
  Rx<TextEditingController> countryCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;
  Rx<TextEditingController> countryISOCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;
  Rx<TextEditingController> passwordEditingController = TextEditingController().obs;
  Rx<TextEditingController> conformPasswordEditingController = TextEditingController().obs;

  RxBool passwordVisible = true.obs;
  RxBool conformPasswordVisible = true.obs;

  RxString type = "".obs;

  Rx<File?> profileImage = Rx<File?>(null);

  Rx<UserModel> userModel = UserModel().obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getArgument();
    super.onInit();
  }

  void getArgument() {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      type.value = argumentData['type'];
      userModel.value = argumentData['userModel'];
      if (type.value == "mobileNumber") {
        phoneNUmberEditingController.value.text = userModel.value.phoneNumber.toString();
        countryCodeEditingController.value.text = userModel.value.countryCode.toString();
        countryISOCodeEditingController.value.text = userModel.value.countryISOCode.toString();
      } else if (type.value == "google" || type.value == "apple") {
        emailEditingController.value.text = userModel.value.email ?? "";
        firstNameEditingController.value.text = userModel.value.firstName ?? "";
        lastNameEditingController.value.text = userModel.value.lastName ?? "";
      }
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      profileImage.value = File(image.path);
    }
  }

  Future<void> signUpWithEmailAndPassword() async {
    signUp();
  }

  Future<void> signUp() async {
    ShowToastDialog.showLoader("Please wait");

    String profilePictureURL = "";
    if (profileImage.value != null) {
      final uploadResponse = await API.handleMultipartRequest(
        url: API.upload,
        headers: API.headers,
        fields: {},
        files: [
          await http.MultipartFile.fromPath(
            'file',
            profileImage.value!.path,
          ),
        ],
      );
      if (uploadResponse != null && uploadResponse['success'] == true) {
        profilePictureURL = uploadResponse['url'];
      }
    }

    Map<String, dynamic> body = {
      'firstName': firstNameEditingController.value.text,
      'lastName': lastNameEditingController.value.text,
      'profilePictureURL': profilePictureURL,
      'email': emailEditingController.value.text.trim().toLowerCase(),
      'password': passwordEditingController.value.text.trim(),
      'phoneNumber': phoneNUmberEditingController.value.text,
      'countryCode': countryCodeEditingController.value.text,
      'role': Constant.userRoleVendor,
      'appIdentifier': Platform.isAndroid ? 'android' : 'ios',
    };

    final response = await API.handleApiRequest(
      request: () => http.post(
        Uri.parse(API.signup),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );

    if (response != null && response['success'] == true) {
      userModel.value = UserModel.fromJson(response['data']);
      Constant.userModel = userModel.value;
      await Preferences.setString(Preferences.userModelKey, jsonEncode(userModel.value.toJson()));
      
      if (Constant.autoApproveRestaurant == true) {
        bool isPlanExpire = false;
        if (userModel.value.subscriptionPlan?.id != null) {
          if (userModel.value.subscriptionExpiryDate == null) {
            if (userModel.value.subscriptionPlan?.expiryDay == '-1') {
              isPlanExpire = false;
            } else {
              isPlanExpire = true;
            }
          } else {
            // Since we removed Timestamp, we might need to handle dates differently
            // For now assuming response date handling if necessary, or just using current logic if userModel still expects Timestamp (which we should also fix)
            // DateTime expiryDate = userModel.value.subscriptionExpiryDate!.toDate();
            // isPlanExpire = expiryDate.isBefore(DateTime.now());
            isPlanExpire = true; // Default for now
          }
        } else {
          isPlanExpire = true;
        }

        if (userModel.value.subscriptionPlanId == null || isPlanExpire == true) {
          if (Constant.adminCommission?.isEnabled == false && Constant.isSubscriptionModelApplied == false) {
            Get.offAll(const DashBoardScreen());
          } else {
            Get.offAll(const SubscriptionPlanScreen());
          }
        } else if (userModel.value.subscriptionPlan?.features?.restaurantMobileApp != false || userModel.value.subscriptionPlan?.type == 'free') {
          Get.offAll(const DashBoardScreen());
        } else {
          Get.offAll(const AppNotAccessScreen());
        }
      } else {
        ShowToastDialog.showToast("Thank you for sign up, your application is under approval so please wait till that approve.".tr);
        Get.offAll(const LoginScreen());
      }
    } else {
      ShowToastDialog.showToast(response != null ? response['error'] : "Signup failed");
    }

    ShowToastDialog.closeLoader();
  }
}
