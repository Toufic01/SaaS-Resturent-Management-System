import 'dart:convert';
import 'package:store/constant/constant.dart';
import 'package:store/models/currency_model.dart';
import 'package:store/models/user_model.dart';
import 'package:store/service/api.dart';
import 'package:store/utils/fire_store_utils.dart';
import 'package:store/utils/notification_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class GlobalSettingController extends GetxController {
  @override
  void onInit() {
    notificationInit();
    getCurrentCurrency();

    super.onInit();
  }

  Future<void> getCurrentCurrency() async {
    try {
      final response = await API.handleApiRequest(
        request: () => http.get(Uri.parse(API.activeCurrency), headers: API.headers),
        showLoader: false,
      );

      if (response != null && response['success'] == true) {
        Constant.currencyModel = CurrencyModel.fromJson(response['data']);
      } else {
        Constant.currencyModel = CurrencyModel(id: "", code: "USD", decimalDigits: 2, enable: true, name: "US Dollar", symbol: "\$", symbolAtRight: false);
      }

      await getSettings();
    } catch (e) {
      print("Error fetching currency: $e");
      Constant.currencyModel = CurrencyModel(id: "", code: "USD", decimalDigits: 2, enable: true, name: "US Dollar", symbol: "\$", symbolAtRight: false);
    }
  }

  Future<void> getSettings() async {
    try {
      final response = await API.handleApiRequest(
        request: () => http.get(Uri.parse(API.globalSettings), headers: API.headers),
        showLoader: false,
      );

      if (response != null && response['success'] == true) {
        Map<String, dynamic> data = response['data'];
        
        final globalSettings = data['globalSettings'] ?? {};
        Constant.apiSecureKey = globalSettings['apiSecureKey']?.toString() ?? "";
        Constant.defaultCountryCode = globalSettings["defaultCountryCode"] ?? '';

        final restaurant = data['restaurant'] ?? {};
        Constant.isEmployeeManagement = restaurant['isEmployeeManagement'] == 1 || restaurant['isEmployeeManagement'] == true;
        Constant.isSubscriptionModelApplied = restaurant['subscription_model'] == 1 || restaurant['subscription_model'] == true;
        Constant.autoApproveRestaurant = restaurant['auto_approve_restaurant'] == 1 || restaurant['auto_approve_restaurant'] == true;
        // Add other settings as needed
      }
    } catch (e) {
      print("Error fetching settings: $e");
    }
  }

  NotificationService notificationService = NotificationService();

  Future<void> notificationInit() async {
    notificationService.initInfo().then((value) async {
      String? token = await NotificationService.getToken();
      if (FireStoreUtils.getCurrentUid().isNotEmpty) {
        await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid()).then((value) {
          if (value != null) {
            UserModel model = value;
            model.fcmToken = token;
            FireStoreUtils.updateUser(model);
          }
        });
      }
    });
  }
}
