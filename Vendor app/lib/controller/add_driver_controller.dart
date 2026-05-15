import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/models/user_model.dart';
import 'package:store/models/vendor_model.dart';
import 'package:store/utils/fire_store_utils.dart';

class AddDriverController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<TextEditingController> firstNameEditingController = TextEditingController().obs;
  Rx<TextEditingController> lastNameEditingController = TextEditingController().obs;
  Rx<TextEditingController> emailEditingController = TextEditingController().obs;
  Rx<TextEditingController> phoneNUmberEditingController = TextEditingController().obs;
  Rx<TextEditingController> countryCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;
  Rx<TextEditingController> countryISOCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;
  Rx<TextEditingController> passwordEditingController = TextEditingController().obs;
  RxBool passwordVisible = true.obs;
  Rx<TextEditingController> conformPasswordEditingController = TextEditingController().obs;
  RxBool conformPasswordVisible = true.obs;
  Rx<VendorModel> vendorModel = VendorModel().obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      driverModel.value = argumentData['driverModel'];
      if (driverModel.value.id != null) {
        firstNameEditingController.value.text = driverModel.value.firstName ?? '';
        lastNameEditingController.value.text = driverModel.value.lastName ?? '';
        emailEditingController.value.text = driverModel.value.email ?? '';
        phoneNUmberEditingController.value.text = driverModel.value.phoneNumber ?? '';
        countryCodeEditingController.value.text = driverModel.value.countryCode ?? '';
        countryISOCodeEditingController.value.text = driverModel.value.countryISOCode ?? '';
      }
    }
    await FireStoreUtils.getVendorById(Constant.userModel!.vendorID.toString()).then((value) {
      if (value != null) {
        vendorModel.value = value;
      }
    });
    isLoading.value = false;
  }

  Future<void> signUpWithEmailAndPassword() async {
    signUp();
  }

  Rx<UserModel> driverModel = UserModel().obs;
  Future<void> signUp() async {
    ShowToastDialog.showLoader("Please wait".tr);

    try {
      if (driverModel.value.id != null && driverModel.value.id != '') {
        driverModel.value.firstName = firstNameEditingController.value.text.trim();
        driverModel.value.lastName = lastNameEditingController.value.text.trim();
        driverModel.value.email = emailEditingController.value.text.trim();
        driverModel.value.phoneNumber = phoneNUmberEditingController.value.text.trim();
        driverModel.value.countryCode = countryCodeEditingController.value.text.trim();
        driverModel.value.countryISOCode = countryISOCodeEditingController.value.text.trim();
        driverModel.value.zoneId = vendorModel.value.id;
      } else {
        // Migration: Removed Firebase Auth. Backend should handle user creation.
        // Assigning a temporary ID if needed, or letting the backend return one.
        driverModel.value.id = Constant.getUuid();
        driverModel.value.firstName = firstNameEditingController.value.text.trim();
        driverModel.value.lastName = lastNameEditingController.value.text.trim();
        driverModel.value.email = emailEditingController.value.text.trim().toLowerCase();
        driverModel.value.phoneNumber = phoneNUmberEditingController.value.text.trim();
        driverModel.value.role = Constant.userRoleDriver;
        driverModel.value.fcmToken = '';
        driverModel.value.active = true;
        driverModel.value.isDocumentVerify = true;
        driverModel.value.countryCode = countryCodeEditingController.value.text.trim();
        driverModel.value.countryISOCode = countryISOCodeEditingController.value.text.trim();
        driverModel.value.createdAt = DateTime.now().toIso8601String();
        driverModel.value.zoneId = vendorModel.value.id;
        driverModel.value.appIdentifier = Platform.isAndroid ? 'android' : 'ios';
        driverModel.value.provider = 'email';
        driverModel.value.vendorID = Constant.userModel?.vendorID;
      }
      
      // Note: passwordEditingController.value.text should be sent to the backend API
      
      await FireStoreUtils.updateUser(driverModel.value).then(
        (value) async {
          if (value == true) {
            Get.back(result: true);
            ShowToastDialog.showToast("Delivery man details saved successfully!".tr);
          } else {
            ShowToastDialog.showToast("Something went to wrong".tr);
          }
        },
      );
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }

    ShowToastDialog.closeLoader();
  }
}
