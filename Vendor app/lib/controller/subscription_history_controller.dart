import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:store/constant/constant.dart';
import 'package:store/models/subscription_history.dart';
import 'package:store/service/api.dart';
import 'package:store/utils/fire_store_utils.dart';

class SubscriptionHistoryController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<SubscriptionHistoryModel> subscriptionHistoryList = <SubscriptionHistoryModel>[].obs;

  @override
  void onInit() {
    getAllSubscriptionList();
    super.onInit();
  }

  Future<void> getAllSubscriptionList() async {
    isLoading.value = true;
    final response = await API.handleApiRequest(
      request: () => http.get(
        Uri.parse("${API.subscriptionHistory}/${FireStoreUtils.getCurrentUid()}"),
        headers: API.headers,
      ),
    );

    if (response != null && response['success'] == true) {
      subscriptionHistoryList.clear();
      List<dynamic> data = response['data'];
      for (var item in data) {
        subscriptionHistoryList.add(SubscriptionHistoryModel.fromJson(item));
      }
    }
    isLoading.value = false;
  }
}
