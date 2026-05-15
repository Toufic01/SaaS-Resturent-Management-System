import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:store/utils/utils.dart';
import 'package:store/widget/osm_map/place_model.dart';

class OSMMapController extends GetxController with GetSingleTickerProviderStateMixin {
  final mapController = MapController();
  var pickedPlace = Rxn<PlaceModel>();
  var searchResults = [].obs;
  var isSearching = false.obs;

  late AnimationController _animationController;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    _animationController = AnimationController(duration: const Duration(milliseconds: 500), vsync: this);
    getCurrentLocation();
  }

  @override
  void onClose() {
    _animationController.dispose();
    _debounce?.cancel();
    super.onClose();
  }

  // Smooth movement to a location
  void animatedMapMove(LatLng destLocation, double destZoom) {
    // Start values
    final latStart = mapController.camera.center.latitude;
    final lngStart = mapController.camera.center.longitude;
    final zoomStart = mapController.camera.zoom;

    // Animation configuration
    final latTween = Tween<double>(begin: latStart, end: destLocation.latitude);
    final lngTween = Tween<double>(begin: lngStart, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: zoomStart, end: destZoom);

    final Animation<double> animation = CurvedAnimation(parent: _animationController, curve: Curves.fastOutSlowIn);

    _animationController.reset();

    // Listener to update map on every tick
    void updateListener() {
      mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    }

    _animationController.addListener(updateListener);

    // Remove listener when animation finishes
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        _animationController.removeListener(updateListener);
      }
    });

    _animationController.forward();
  }

  // Debounced search to avoid spamming the API
  void onSearchTextChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchPlace(query);
    });
  }

  Future<void> searchPlace(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      return;
    }

    if (query.length < 3) return;

    isSearching.value = true;
    // General search is better than restricting to city
    final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=10');

    try {
      final response = await http.get(url, headers: {
        'User-Agent': 'VendorAppVendor/1.1',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        searchResults.value = data;
      }
    } catch (e) {
      debugPrint("Search error: $e");
    } finally {
      isSearching.value = false;
    }
  }

  void selectSearchResult(Map<String, dynamic> place) {
    final lat = double.parse(place['lat']);
    final lon = double.parse(place['lon']);
    final address = place['display_name'];

    pickedPlace.value = PlaceModel(
      coordinates: LatLng(lat, lon),
      address: address,
    );
    searchResults.clear();
    animatedMapMove(LatLng(lat, lon), 15);
  }

  void addLatLngOnly(LatLng coords) async {
    final address = await _getAddressFromLatLng(coords);
    pickedPlace.value = PlaceModel(coordinates: coords, address: address);
    animatedMapMove(coords, mapController.camera.zoom);
  }

  Future<String> _getAddressFromLatLng(LatLng coords) async {
    final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?lat=${coords.latitude}&lon=${coords.longitude}&format=json');

    final response = await http.get(url, headers: {
      'User-Agent': 'FlutterMapApp/1.0 (menil.siddhiinfosoft@gmail.com)',
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['display_name'] ?? 'Unknown location';
    } else {
      return 'Unknown location';
    }
  }

  void clearAll() {
    pickedPlace.value = null; // Clear the selected place
  }

  // @override
  // void onInit() {
  //   // TODO: implement onInit
  //   super.onInit();
  //   getCurrentLocation();
  // }

  Future<void> getCurrentLocation() async {
    Position? location = await Utils.getCurrentLocation();
    LatLng latlng = LatLng(location?.latitude ?? 23.8103, location?.longitude ?? 90.4125);
    addLatLngOnly(latlng);
    animatedMapMove(latlng, 15);
  }
}
