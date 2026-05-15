import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:store/app/auth_screen/phone_number_screen.dart';
import 'package:store/app/auth_screen/signup_screen.dart';
import 'package:store/app/forgot_password_screen/forgot_password_screen.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/controller/login_controller.dart';
import 'package:store/themes/app_them_data.dart';
import 'package:store/themes/round_button_fill.dart';
import 'package:store/themes/text_field_widget.dart';
import 'package:store/utils/dark_theme_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    LoginController controller = Get.put(LoginController());
    return Scaffold(
      appBar: AppBar(
        backgroundColor: themeChange.getThem() ? AppThemeData.surfaceDark : AppThemeData.surface,
      ),
      body: DefaultTabController(
        length: Constant.isEmployeeManagement == true ? 2 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome! 👋".tr,
                style: TextStyle(
                  color: themeChange.getThem() ? AppThemeData.grey50 : AppThemeData.grey900,
                  fontSize: 22,
                  fontFamily: AppThemeData.semiBold,
                ),
              ),
              Text(
                "Log in to continue managing your Store’s orders and reservations seamlessly.".tr,
                style: TextStyle(
                  color: themeChange.getThem() ? AppThemeData.grey400 : AppThemeData.grey500,
                  fontSize: 16,
                  fontFamily: AppThemeData.regular,
                ),
              ),
              const SizedBox(height: 20),
              TabBar(
                onTap: (value) {
                  controller.selectedTabbar.value = value;
                },
                isScrollable: false,
                dividerColor: Colors.transparent,
                indicatorColor: AppThemeData.secondary300,
                labelColor: AppThemeData.secondary300,
                unselectedLabelColor: themeChange.getThem() ? AppThemeData.grey600 : AppThemeData.grey400,
                labelStyle: TextStyle(fontFamily: AppThemeData.semiBold, fontSize: 16),
                unselectedLabelStyle: TextStyle(fontFamily: AppThemeData.medium, fontSize: 16),
                indicatorWeight: 2,
                indicatorSize: TabBarIndicatorSize.label,
                tabs: Constant.isEmployeeManagement == true
                    ? const [
                        Tab(text: "Owner Login"),
                        Tab(text: "Employee Login"),
                      ]
                    : const [
                        Tab(text: "Owner Login"),
                      ],
              ),
              const SizedBox(height: 40),
              Expanded(
                child: TabBarView(
                  children: Constant.isEmployeeManagement == true
                      ? [
                          OwnerLoginForm(controller: controller),
                          EmployeeLoginForm(controller: controller),
                        ]
                      : [
                          OwnerLoginForm(controller: controller),
                        ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const SizedBox(),
    );
  }
}

class OwnerLoginForm extends StatelessWidget {
  final LoginController controller;
  const OwnerLoginForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFieldWidget(
              title: 'Email'.tr,
              controller: controller.emailEditingControllerOwner.value,
              hintText: 'Enter email address'.tr,
              prefix: Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  'assets/icons/ic_mail.svg',
                  colorFilter: ColorFilter.mode(
                    themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            TextFieldWidget(
              title: 'Password'.tr,
              controller: controller.passwordEditingControllerOwner.value,
              hintText: 'Enter Password'.tr,
              obscureText: controller.passwordVisible.value,
              prefix: Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  'assets/icons/ic_lock.svg',
                  colorFilter: ColorFilter.mode(
                    themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              suffix: Padding(
                padding: const EdgeInsets.all(12),
                child: InkWell(
                  splashColor: Colors.transparent,
                  onTap: () => controller.passwordVisible.value = !controller.passwordVisible.value,
                  child: SvgPicture.asset(
                    controller.passwordVisible.value ? "assets/icons/ic_password_show.svg" : "assets/icons/ic_password_close.svg",
                    colorFilter: ColorFilter.mode(
                      themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                splashColor: Colors.transparent,
                onTap: () => Get.to(const ForgotPasswordScreen()),
                child: Text(
                  "Forgot Password".tr,
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                    decorationColor: AppThemeData.secondary300,
                    color: AppThemeData.secondary300,
                    fontSize: 14,
                    fontFamily: AppThemeData.regular,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            RoundedButtonFill(
              title: "Login".tr,
              color: AppThemeData.secondary300,
              textColor: AppThemeData.grey50,
              onPress: () {
                if (controller.emailEditingControllerOwner.value.text.trim().isEmpty) {
                  ShowToastDialog.showToast("Please enter valid email".tr);
                } else if (controller.passwordEditingControllerOwner.value.text.trim().isEmpty) {
                  ShowToastDialog.showToast("Please enter valid password".tr);
                } else {
                  controller.onwerloginWithEmailAndPassword();
                }
              },
            ),
            const SizedBox(height: 20),
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Didn't have an account? ".tr,
                      style: TextStyle(
                        color: themeChange.getThem() ? AppThemeData.grey50 : AppThemeData.grey900,
                        fontFamily: AppThemeData.medium,
                      ),
                    ),
                    TextSpan(
                      text: "Sign up".tr,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Get.to(const SignupScreen());
                        },
                      style: TextStyle(
                        color: AppThemeData.secondary300,
                        decoration: TextDecoration.underline,
                        decorationColor: AppThemeData.secondary300,
                        fontFamily: AppThemeData.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmployeeLoginForm extends StatelessWidget {
  final LoginController controller;
  const EmployeeLoginForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFieldWidget(
              title: 'Email'.tr,
              controller: controller.emailEditingControllerEmployee.value,
              hintText: 'Enter email address'.tr,
              prefix: Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  'assets/icons/ic_mail.svg',
                  colorFilter: ColorFilter.mode(
                    themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            TextFieldWidget(
              title: 'Password'.tr,
              controller: controller.passwordEditingControllerEmployee.value,
              hintText: 'Enter Password'.tr,
              obscureText: controller.passwordVisible.value,
              prefix: Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  'assets/icons/ic_lock.svg',
                  colorFilter: ColorFilter.mode(
                    themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              suffix: Padding(
                padding: const EdgeInsets.all(12),
                child: InkWell(
                  splashColor: Colors.transparent,
                  onTap: () => controller.passwordVisible.value = !controller.passwordVisible.value,
                  child: SvgPicture.asset(
                    controller.passwordVisible.value ? "assets/icons/ic_password_show.svg" : "assets/icons/ic_password_close.svg",
                    colorFilter: ColorFilter.mode(
                      themeChange.getThem() ? AppThemeData.grey300 : AppThemeData.grey600,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            RoundedButtonFill(
              title: "Login".tr,
              color: AppThemeData.secondary300,
              textColor: AppThemeData.grey50,
              onPress: () {
                if (controller.emailEditingControllerEmployee.value.text.trim().isEmpty) {
                  ShowToastDialog.showToast("Please enter valid email".tr);
                } else if (controller.passwordEditingControllerEmployee.value.text.trim().isEmpty) {
                  ShowToastDialog.showToast("Please enter valid password".tr);
                } else {
                  controller.employeeloginWithEmailAndPassword();
                }
              },
            ),
            const SizedBox(height: 20),
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Didn't have an account? ".tr,
                      style: TextStyle(
                        color: themeChange.getThem() ? AppThemeData.grey50 : AppThemeData.grey900,
                        fontFamily: AppThemeData.medium,
                      ),
                    ),
                    TextSpan(
                      text: "Sign up".tr,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Get.to(const SignupScreen());
                        },
                      style: TextStyle(
                        color: AppThemeData.secondary300,
                        decoration: TextDecoration.underline,
                        decorationColor: AppThemeData.secondary300,
                        fontFamily: AppThemeData.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
