class AdvertisementModel {
  String? coverImage;
  String? createdAt;
  String? description;
  String? endDate;
  String? id;
  bool? paymentStatus;
  String? priority;
  String? profileImage;
  bool? showRating;
  bool? showReview;
  String? startDate;
  String? status;
  String? title;
  String? type;
  String? vendorId;
  String? video;
  dynamic isPaused;
  String? updatedAt;
  String? canceledNote;
  String? pauseNote;

  AdvertisementModel(
      {this.coverImage,
      this.createdAt,
      this.description,
      this.endDate,
      this.id,
      this.paymentStatus,
      this.priority,
      this.profileImage,
      this.showRating,
      this.showReview,
      this.startDate,
      this.status,
      this.title,
      this.type,
      this.vendorId,
      this.video,
      this.isPaused,
      this.updatedAt,
      this.canceledNote,
      this.pauseNote});

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    return AdvertisementModel(
        coverImage: json['coverImage'],
        createdAt: json['createdAt']?.toString(),
        description: json['description'],
        endDate: json['endDate']?.toString(),
        id: json['id'],
        paymentStatus: json['paymentStatus'],
        priority: json['priority'],
        profileImage: json['profileImage'],
        showRating: json['showRating'],
        showReview: json['showReview'],
        startDate: json['startDate']?.toString(),
        status: json['status'],
        title: json['title'],
        type: json['type'],
        vendorId: json['vendorId'],
        video: json['video'],
        isPaused: json['isPaused'],
        updatedAt: json['updatedAt']?.toString(),
        canceledNote: json['canceledNote'],
        pauseNote: json['pauseNote']);
  }

  Map<String, dynamic> toJson() {
    return {
      'coverImage': coverImage,
      'createdAt': createdAt,
      'description': description,
      'endDate': endDate,
      'id': id,
      'paymentStatus': paymentStatus,
      'priority': priority,
      'profileImage': profileImage,
      'showRating': showRating,
      'showReview': showReview,
      'startDate': startDate,
      'status': status,
      'title': title,
      'type': type,
      'vendorId': vendorId,
      'video': video,
      'isPaused': isPaused,
      'updatedAt': updatedAt,
      'canceledNote': canceledNote,
      'pauseNote': pauseNote
    };
  }
}
