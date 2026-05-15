import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:store/constant/show_toast_dialog.dart';

class OtpController extends GetxController {
  Rx<PinInputController> otpController = PinInputController().obs;

  RxString countryCode = "".obs;
  RxString countryISOCode = "".obs;
  RxString phoneNumber = "".obs;
  RxString verificationId = "".obs;
  RxInt resendToken = 0.obs;
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      countryCode.value = argumentData['countryCode'];
      countryISOCode.value = argumentData['countryISOCode'];
      phoneNumber.value = argumentData['phoneNumber'];
      verificationId.value = argumentData['verificationId'] ?? "";
    }
    isLoading.value = false;
    update();
  }

  Future<bool> sendOTP() async {
    // For now, bypassing Firebase OTP sending.
    ShowToastDialog.showToast("OTP sent (Bypassed)".tr);
    return true;
  }
}
