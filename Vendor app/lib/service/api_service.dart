import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:store/service/api.dart';
import 'package:store/constant/constant.dart';

class ApiService {
  // Store/Vendor related endpoints
  static String get vendor => "${API.baseUrl}/vendors";
  static String get vendorCategories => "${API.baseUrl}/vendor-categories";
  static String get zones => "${API.baseUrl}/zones";
  static String get deliverySettings => "${API.baseUrl}/settings/delivery";

  // Create or Update Store
  static Future<dynamic> saveStore(Map<String, dynamic> body) async {
    return await API.handleApiRequest(
      request: () => http.post(
        Uri.parse(vendor),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );
  }

  // Get Store Details
  static Future<dynamic> getStore(String vendorId) async {
    return await API.handleApiRequest(
      request: () => http.get(
        Uri.parse("$vendor/$vendorId"),
        headers: API.headers,
      ),
      showLoader: false,
    );
  }

  // Get Vendor Categories
  static Future<dynamic> getVendorCategories() async {
    return await API.handleApiRequest(
      request: () => http.get(
        Uri.parse(vendorCategories),
        headers: API.headers,
      ),
      showLoader: false,
    );
  }

  // Get Zones
  static Future<dynamic> getZones() async {
    return await API.handleApiRequest(
      request: () => http.get(
        Uri.parse(zones),
        headers: API.headers,
      ),
      showLoader: false,
    );
  }

  // Get Delivery Settings
  static Future<dynamic> getDeliverySettings() async {
    return await API.handleApiRequest(
      request: () => http.get(
        Uri.parse(deliverySettings),
        headers: API.headers,
      ),
      showLoader: false,
    );
  }

  // Generic Methods to maintain compatibility with FireStoreUtils
  static Future<dynamic> get(String endpoint) async {
    return await API.handleApiRequest(
      request: () => http.get(
        Uri.parse("${API.baseUrl}$endpoint"),
        headers: API.headers,
      ),
      showLoader: false,
    );
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    return await API.handleApiRequest(
      request: () => http.post(
        Uri.parse("${API.baseUrl}$endpoint"),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    return await API.handleApiRequest(
      request: () => http.put(
        Uri.parse("${API.baseUrl}$endpoint"),
        headers: API.headers,
        body: jsonEncode(body),
      ),
    );
  }

  static Future<dynamic> delete(String endpoint) async {
    return await API.handleApiRequest(
      request: () => http.delete(
        Uri.parse("${API.baseUrl}$endpoint"),
        headers: API.headers,
      ),
    );
  }
}
