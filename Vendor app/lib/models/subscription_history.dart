import 'package:store/models/subscription_plan_model.dart';

class SubscriptionHistoryModel {
  String? id;
  String? userId;
  String? expiryDate;
  String? createdAt;
  SubscriptionPlanModel? subscriptionPlan;
  String? paymentType;
  String? transactionId;
  String? amount;
  String? status;

  SubscriptionHistoryModel({
    this.id,
    this.userId,
    this.expiryDate,
    this.createdAt,
    this.subscriptionPlan,
    this.paymentType,
    this.transactionId,
    this.amount,
    this.status,
  });

  factory SubscriptionHistoryModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryModel(
      id: json['id'],
      userId: json['user_id'],
      expiryDate: json['expiry_date']?.toString(),
      createdAt: json['createdAt']?.toString(),
      subscriptionPlan: json['subscription_plan'] != null ? SubscriptionPlanModel.fromJson(json['subscription_plan']) : null,
      paymentType: json['payment_type'],
      transactionId: json['transaction_id'],
      amount: json['amount']?.toString(),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'expiry_date': expiryDate,
      'createdAt': createdAt,
      'subscription_plan': subscriptionPlan?.toJson(),
      'payment_type': paymentType.toString(),
      'transaction_id': transactionId,
      'amount': amount,
      'status': status,
    };
  }
}
