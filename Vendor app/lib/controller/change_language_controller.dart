import 'package:get/get.dart';
import 'package:store/constant/constant.dart';
import 'package:store/models/language_model.dart';
import 'package:store/utils/fire_store_utils.dart';
import 'package:store/utils/preferences.dart';

class ChangeLanguageController extends GetxController {
  Rx<LanguageModel> selectedLanguage = LanguageModel().obs;
  RxList<LanguageModel> languageList = <LanguageModel>[].obs;
  RxBool isLoading = true.obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getLanguage();

    super.onInit();
  }

  Future<void> getLanguage() async {
    languageList.value = await FireStoreUtils.getLanguages();

    if (Preferences.getString(Preferences.languageCodeKey).toString().isNotEmpty) {
      LanguageModel pref = Constant.getLanguage();
      for (var element in languageList) {
        if (element.slug == pref.slug) {
          selectedLanguage.value = element;
        }
      }
    }

    isLoading.value = false;
  }
}
