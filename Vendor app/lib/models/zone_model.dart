import 'dart:convert';

import 'package:store/models/custom_geo_point.dart';

class ZoneModel {
  List<CustomGeoPoint>? area;
  bool? publish;
  double? latitude;
  String? name;
  String? id;
  double? longitude;

  ZoneModel(
      {this.area,
        this.publish,
        this.latitude,
        this.name,
        this.id,
        this.longitude});

  ZoneModel.fromJson(Map<String, dynamic> json) {
    if (json['area'] != null) {
      area = <CustomGeoPoint>[];
      var areaData = json['area'];
      if (areaData is String) {
        try {
          areaData = jsonDecode(areaData);
        } catch (e) {
          areaData = [];
        }
      }
      if (areaData is List) {
        areaData.forEach((v) {
          area!.add(CustomGeoPoint.fromJson(v));
        });
      }
    }

    publish = json['publish'];
    latitude = double.tryParse(json['latitude']?.toString() ?? "");
    name = json['name'];
    id = json['id'];
    longitude = double.tryParse(json['longitude']?.toString() ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (area != null) {
      data['area'] = area!.map((v) => v.toJson()).toList();
    }
    data['publish'] = publish;
    data['latitude'] = latitude;
    data['name'] = name;
    data['id'] = id;
    data['longitude'] = longitude;
    return data;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZoneModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
