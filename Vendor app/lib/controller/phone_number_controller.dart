import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:store/app/auth_screen/otp_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';

class PhoneNumberController extends GetxController {
  Rx<TextEditingController> phoneNUmberEditingController = TextEditingController().obs;
  Rx<TextEditingController> countryCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;
  Rx<TextEditingController> countryISOCodeEditingController = TextEditingController(text: Constant.defaultCountryCode).obs;

  Future<void> sendCode() async {
    ShowToastDialog.showLoader("please wait...".tr);
    // Bypassing Firebase Auth. 
    // In a real migration, this would call your backend to send an OTP via SMS.
    ShowToastDialog.closeLoader();
    Get.to(const OtpScreen(), arguments: {
      "countryCode": countryCodeEditingController.value.text,
      "countryISOCode": countryISOCodeEditingController.value.text,
      "phoneNumber": phoneNUmberEditingController.value.text,
      "verificationId": "mock_verification_id",
    });
  }
}
