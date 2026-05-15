import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:store/constant/constant.dart';
import 'package:store/constant/show_toast_dialog.dart';
import 'package:store/models/user_model.dart';
import 'package:store/models/vendor_category_model.dart';
import 'package:store/models/vendor_model.dart';
import 'package:store/models/zone_model.dart';
import 'package:store/models/custom_geo_point.dart';
import 'package:store/service/api.dart';
import 'package:store/service/api_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../utils/preferences.dart';

class AddRestaurantController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool isAddressEnable = false.obs;
  RxBool isEnableDeliverySettings = true.obs;
  final myKey1 = GlobalKey<DropdownSearchState<VendorCategoryModel>>();

  Rx<TextEditingController> restaurantNameController = TextEditingController().obs;
  Rx<TextEditingController> restaurantDescriptionController = TextEditingController().obs;
  Rx<TextEditingController> mobileNumberController = TextEditingController().obs;
  Rx<TextEditingController> countryCodeEditingController = TextEditingController().obs;
  Rx<TextEditingController> addressController = TextEditingController().obs;

  Rx<TextEditingController> chargePerKmController = TextEditingController().obs;
  Rx<TextEditingController> minDeliveryChargesController = TextEditingController().obs;
  Rx<TextEditingController> minDeliveryChargesWithinKMController = TextEditingController().obs;

  Rx<TextEditingController> packagingChargeAmountController = TextEditingController().obs;

  LatLng? selectedLocation;

  RxList images = <dynamic>[].obs;

  RxList<VendorCategoryModel> vendorCategoryList = <VendorCategoryModel>[].obs;
  RxList<ZoneModel> zoneList = <ZoneModel>[].obs;
  Rx<ZoneModel> selectedZone = ZoneModel().obs;

  // Rx<VendorCategoryModel> selectedCategory = VendorCategoryModel().obs;
  RxList selectedService = [].obs;

  RxList<VendorCategoryModel> selectedCategories = <VendorCategoryModel>[].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    // Pre-populate with hardcoded defaults to ensure dropdown is NEVER empty
    populateDefaultZones();
    getRestaurant();
    super.onInit();
  }

  void populateDefaultZones() {
    zoneList.clear();
    zoneList.add(ZoneModel(id: 'zone-local', name: 'Local', publish: true, area: [CustomGeoPoint(latitude: 23.8103, longitude: 90.4125)]));
    zoneList.add(ZoneModel(id: 'zone-nationwide', name: 'Nationwide', publish: true, area: [CustomGeoPoint(latitude: 23.6850, longitude: 90.3563)]));
    zoneList.refresh(); // Ensure GetX observers are notified
  }

  Rx<UserModel> userModel = UserModel().obs;
  Rx<VendorModel> vendorModel = VendorModel().obs;
  Rx<DeliveryCharge> deliveryChargeModel = DeliveryCharge().obs;
  RxBool isSelfDelivery = false.obs;

  Future<void> getRestaurant() async {
    try {
      // Get User Profile from API
      final userResponse = await API.handleApiRequest(
        request: () => http.get(Uri.parse("${API.baseUrl}/users/${Constant.userModel?.id}"), headers: API.headers),
        showLoader: false,
      );
      if (userResponse != null && userResponse['success'] == true) {
        userModel.value = UserModel.fromJson(userResponse['data']);
        Constant.userModel = userModel.value;
      }

      // Get Vendor Categories from API
      final catResponse = await ApiService.getVendorCategories();
      if (catResponse != null && catResponse['success'] == true && catResponse['data'] != null) {
        vendorCategoryList.clear();
        if (catResponse['data'] is List) {
          for (var item in catResponse['data']) {
            vendorCategoryList.add(VendorCategoryModel.fromJson(item));
          }
        } else if (catResponse['data'] is Map) {
          vendorCategoryList.add(VendorCategoryModel.fromJson(catResponse['data']));
        }
      }

      // Get Zones from API
      final zoneResponse = await ApiService.getZones();
      debugPrint("ZONE_DEBUG :: Response received :: $zoneResponse");
      if (zoneResponse != null && zoneResponse['success'] == true && zoneResponse['data'] != null) {
        List<ZoneModel> apiZones = [];
        if (zoneResponse['data'] is List) {
          for (var item in zoneResponse['data']) {
            apiZones.add(ZoneModel.fromJson(item));
          }
        } else if (zoneResponse['data'] is Map) {
          apiZones.add(ZoneModel.fromJson(zoneResponse['data']));
        }
        
        if (apiZones.isNotEmpty) {
          zoneList.assignAll(apiZones);
          debugPrint("ZONE_DEBUG :: zoneList updated with ${zoneList.length} items from API");
        }
      }
      
      // Safety check: if API returned nothing or failed, keep or re-add defaults
      if (zoneList.isEmpty) {
        debugPrint("ZONE_DEBUG :: API returned no zones, using defaults");
        populateDefaultZones();
      }
      zoneList.refresh();

      if (Constant.userModel?.vendorID != null && Constant.userModel?.vendorID?.isNotEmpty == true) {
        final vendorResponse = await ApiService.getStore(Constant.userModel!.vendorID.toString());
        if (vendorResponse != null && vendorResponse['success'] == true) {
          vendorModel.value = VendorModel.fromJson(vendorResponse['data']);
          
          restaurantNameController.value.text = vendorModel.value.title.toString();
          restaurantDescriptionController.value.text = vendorModel.value.description.toString();
          mobileNumberController.value.text = vendorModel.value.phonenumber.toString();
          addressController.value.text = vendorModel.value.location.toString();
          packagingChargeAmountController.value.text = vendorModel.value.packagingCharge != null ? vendorModel.value.packagingCharge.toString() : '0';
          isSelfDelivery.value = vendorModel.value.isSelfDelivery ?? false;
          if (addressController.value.text.isNotEmpty) {
            isAddressEnable.value = true;
          }
          selectedLocation = LatLng(vendorModel.value.latitude!, vendorModel.value.longitude!);
          for (var element in vendorModel.value.photos!) {
            images.add(element);
          }

          for (var element in zoneList) {
            if (element.id == vendorModel.value.zoneId) {
              selectedZone.value = element;
              break;
            }
          }

          if (vendorModel.value.categoryID!.isNotEmpty) {
            selectedCategories.value = vendorCategoryList.where((category) => vendorModel.value.categoryID!.contains(category.id)).toList();
          }

          vendorModel.value.filters!.toJson().forEach((key, value) {
            if (value.contains("Yes")) {
              selectedService.add(key);
            }
          });
        }
      }

      // Get Delivery Settings from API
      final deliveryResponse = await ApiService.getDeliverySettings();
      if (deliveryResponse != null && deliveryResponse['success'] == true) {
        deliveryChargeModel.value = DeliveryCharge.fromJson(deliveryResponse['data']);
        isEnableDeliverySettings.value = deliveryChargeModel.value.vendorCanModify ?? false;
        
        if (deliveryChargeModel.value.vendorCanModify == true && vendorModel.value.deliveryCharge != null) {
          chargePerKmController.value.text = (vendorModel.value.deliveryCharge!.deliveryChargesPerKm ?? deliveryChargeModel.value.deliveryChargesPerKm ?? 0).toString();
          minDeliveryChargesController.value.text = (vendorModel.value.deliveryCharge!.minimumDeliveryCharges ?? deliveryChargeModel.value.minimumDeliveryCharges ?? 0).toString();
          minDeliveryChargesWithinKMController.value.text = (vendorModel.value.deliveryCharge!.minimumDeliveryChargesWithinKm ?? deliveryChargeModel.value.minimumDeliveryChargesWithinKm ?? 0).toString();
        } else {
          chargePerKmController.value.text = (deliveryChargeModel.value.deliveryChargesPerKm ?? 0).toString();
          minDeliveryChargesController.value.text = (deliveryChargeModel.value.minimumDeliveryCharges ?? 0).toString();
          minDeliveryChargesWithinKMController.value.text = (deliveryChargeModel.value.minimumDeliveryChargesWithinKm ?? 0).toString();
        }
      }
    } catch (e) {
      debugPrint("Error in getRestaurant: $e");
    }

    isLoading.value = false;
  }

  Future<void> saveDetails() async {
    // 1. Check Subscription Plane Logic
    if (Constant.isSubscriptionModelApplied == true) {
      if (userModel.value.subscriptionPlan == null) {
        ShowToastDialog.showToast("Please purchase a subscription plan to add a store.".tr);
        return;
      }

      // Check for expiration
      if (userModel.value.subscriptionExpiryDate != null) {
        DateTime expiry = DateTime.parse(userModel.value.subscriptionExpiryDate!);
        if (expiry.isBefore(DateTime.now())) {
          ShowToastDialog.showToast("Your subscription plan has expired. Please renew to continue.".tr);
          return;
        }
      }
      
      // If adding a new store (vendorID is empty or null)
      if (Constant.userModel?.vendorID == null || Constant.userModel!.vendorID!.isEmpty) {
        final shopLimit = int.tryParse(userModel.value.subscriptionPlan?.orderLimit ?? "0") ?? 0;
        if (shopLimit == 0) {
           ShowToastDialog.showToast("Your current plan does not allow creating a store. Please upgrade your plan.".tr);
           return;
        }
        // Note: Full enforcement happens on the server side which counts existing shops.
      }
    }

    if (restaurantNameController.value.text.isEmpty) {
      ShowToastDialog.showToast("Please enter Store Name".tr);
    } else if (restaurantDescriptionController.value.text.isEmpty) {
      ShowToastDialog.showToast("Please enter Description".tr);
    } else if (mobileNumberController.value.text.isEmpty) {
      ShowToastDialog.showToast("Please enter phone number".tr);
    } else if (addressController.value.text.isEmpty) {
      ShowToastDialog.showToast("Please enter address".tr);
    } else if (selectedZone.value.id == null) {
      ShowToastDialog.showToast("Please select zone".tr);
    } else if (selectedCategories.isEmpty) {
      ShowToastDialog.showToast("Please select category".tr);
    } else if (selectedLocation == null) {
      ShowToastDialog.showToast("Please select location on map".tr);
    } else {
      // Zone Area Check (Geo-fencing) - Removed mandatory check as requested
      /*
      if (Constant.isPointInPolygon(selectedLocation!, selectedZone.value.area!)) {
        ...
      } else {
        ShowToastDialog.showToast("The chosen area is outside the selected zone.".tr);
      }
      */
      
      ShowToastDialog.showLoader("Please wait".tr);
      filter();
      DeliveryCharge deliveryChargeModel = DeliveryCharge(
            vendorCanModify: true,
            deliveryChargesPerKm: num.tryParse(chargePerKmController.value.text) ?? 0,
            minimumDeliveryCharges: num.tryParse(minDeliveryChargesController.value.text) ?? 0,
            minimumDeliveryChargesWithinKm: num.tryParse(minDeliveryChargesWithinKMController.value.text) ?? 0);

        if (vendorModel.value.id == null) {
          vendorModel.value = VendorModel();
          vendorModel.value.createdAt = DateTime.now().toIso8601String();
        }
        for (int i = 0; i < images.length; i++) {
          if (images[i].runtimeType == XFile) {
            final uploadResponse = await API.handleMultipartRequest(
              url: API.upload,
              headers: API.headers,
              fields: {},
              files: [
                await http.MultipartFile.fromPath(
                  'file',
                  images[i].path,
                ),
              ],
            );
            if (uploadResponse != null && uploadResponse['success'] == true) {
              images.removeAt(i);
              images.insert(i, uploadResponse['url']);
            }
          }
        }

        vendorModel.value.id = Constant.userModel?.vendorID;
        vendorModel.value.author = Constant.userModel!.id;
        vendorModel.value.authorName = Constant.userModel!.firstName;
        vendorModel.value.authorProfilePic = Constant.userModel!.profilePictureURL;

        vendorModel.value.categoryID = selectedCategories.map((e) => e.id ?? '').toList();
        vendorModel.value.categoryTitle = selectedCategories.map((e) => e.title ?? '').toList();
        vendorModel.value.g = G(
            geohash: "",
            geopoint: CustomGeoPoint(latitude: selectedLocation!.latitude, longitude: selectedLocation!.longitude));
        vendorModel.value.description = restaurantDescriptionController.value.text;
        vendorModel.value.phonenumber = mobileNumberController.value.text;
        vendorModel.value.filters = Filters.fromJson(filters);
        vendorModel.value.location = addressController.value.text;
        vendorModel.value.latitude = selectedLocation!.latitude;
        vendorModel.value.longitude = selectedLocation!.longitude;
        vendorModel.value.photos = images;
        if (images.isNotEmpty) {
          vendorModel.value.photo = images.first;
        } else {
          vendorModel.value.photo = null;
        }

        vendorModel.value.deliveryCharge = deliveryChargeModel;
        vendorModel.value.title = restaurantNameController.value.text;
        vendorModel.value.zoneId = selectedZone.value.id;
        vendorModel.value.isSelfDelivery = isSelfDelivery.value;
        vendorModel.value.packagingCharge = packagingChargeAmountController.value.text.isNotEmpty ? packagingChargeAmountController.value.text : '0';

        if ((Constant.adminCommission?.isEnabled == true || Constant.isSubscriptionModelApplied == true) && Constant.userModel?.role != Constant.userRoleEmployee) {
          vendorModel.value.subscriptionPlanId = userModel.value.subscriptionPlanId;
          vendorModel.value.subscriptionPlan = userModel.value.subscriptionPlan;
          vendorModel.value.subscriptionExpiryDate = userModel.value.subscriptionExpiryDate;
          vendorModel.value.subscriptionTotalOrders = userModel.value.subscriptionPlan?.orderLimit;
        }

        final response = await ApiService.saveStore(vendorModel.value.toJson());
        ShowToastDialog.closeLoader();
        
        if (response != null && response['success'] == true) {
          ShowToastDialog.showToast("Store details saved successfully".tr);
          
          // Update local user model if a new vendorID was assigned
          if (Constant.userModel?.vendorID == null || Constant.userModel!.vendorID!.isEmpty) {
             Constant.userModel?.vendorID = response['data']['id'];
             await Preferences.setString(Preferences.userModelKey, jsonEncode(Constant.userModel?.toJson()));
          }
          
          Get.back(result: {'lat': vendorModel.value.latitude, 'lng': vendorModel.value.longitude});
        } else {
          ShowToastDialog.showToast(response != null ? response['error'] : "Failed to save store details");
        }
      }
    }

  Map<String, dynamic> filters = {};

  void filter() {
    if (selectedService.contains('Good for Breakfast')) {
      filters['Good for Breakfast'] = 'Yes';
    } else {
      filters['Good for Breakfast'] = 'No';
    }
    if (selectedService.contains('Good for Lunch')) {
      filters['Good for Lunch'] = 'Yes';
    } else {
      filters['Good for Lunch'] = 'No';
    }

    if (selectedService.contains('Good for Dinner')) {
      filters['Good for Dinner'] = 'Yes';
    } else {
      filters['Good for Dinner'] = 'No';
    }

    if (selectedService.contains('Takes Reservations')) {
      filters['Takes Reservations'] = 'Yes';
    } else {
      filters['Takes Reservations'] = 'No';
    }

    if (selectedService.contains('Vegetarian Friendly')) {
      filters['Vegetarian Friendly'] = 'Yes';
    } else {
      filters['Vegetarian Friendly'] = 'No';
    }

    if (selectedService.contains('Live Music')) {
      filters['Live Music'] = 'Yes';
    } else {
      filters['Live Music'] = 'No';
    }

    if (selectedService.contains('Outdoor Seating')) {
      filters['Outdoor Seating'] = 'Yes';
    } else {
      filters['Outdoor Seating'] = 'No';
    }

    if (selectedService.contains('Free Wi-Fi')) {
      filters['Free Wi-Fi'] = 'Yes';
    } else {
      filters['Free Wi-Fi'] = 'No';
    }
  }

  final ImagePicker _imagePicker = ImagePicker();

  Future pickFile({required ImageSource source}) async {
    try {
      XFile? image = await _imagePicker.pickImage(source: source);
      if (image == null) return;
      images.add(image);
      Get.back();
    } catch (e) {
      if (source == ImageSource.camera) {
        ShowToastDialog.showToast("Camera access is not enabled. Please allow camera permission.");
      } else {
        ShowToastDialog.showToast("Storage permission is not enabled. Please allow it.");
      }
    }
  }
}
