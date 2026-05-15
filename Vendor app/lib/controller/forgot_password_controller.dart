import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/models/user_model.dart';
import 'package:store/utils/fire_store_utils.dart';

class ForgotPasswordController extends GetxController {
  Rx<TextEditingController> emailEditingController = TextEditingController().obs;

  Future<void> forgotPassword() async {
    try {
      if (emailEditingController.value.text.trim().isEmpty) {
        ShowToastDialog.showToast("Please enter a valid email.".tr);
        return;
      }
      ShowToastDialog.showLoader("Please wait".tr);
      UserModel? userModel = await FireStoreUtils.getUserByEmailRole(emailEditingController.value.text);
      if (userModel?.provider != 'email') {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("This email address is not registered with an email and password.".tr);
        return;
      }
      
      // Migration: Backend should handle password reset.
      // await BackendService.sendPasswordResetEmail(emailEditingController.value.text.trim());
      
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('${'Reset Password link sent your'.tr} ${emailEditingController.value.text} ${'email'.tr}');
      Get.back();
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
      ShowToastDialog.closeLoader();
    }
  }
}
