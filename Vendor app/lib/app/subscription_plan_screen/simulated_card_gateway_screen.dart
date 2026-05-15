import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:store/themes/app_them_data.dart';
import 'package:store/themes/round_button_fill.dart';

class SimulatedCardGatewayScreen extends StatefulWidget {
  final String amount;

  const SimulatedCardGatewayScreen({super.key, required this.amount});

  @override
  State<SimulatedCardGatewayScreen> createState() => _SimulatedCardGatewayScreenState();
}

class _SimulatedCardGatewayScreenState extends State<SimulatedCardGatewayScreen> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  int _step = 0; // 0: Card Details, 1: 3D Secure OTP
  bool _isLoading = false;

  String _generateTransactionId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return 'TRX-CARD-${List.generate(10, (index) => chars[Random().nextInt(chars.length)]).join()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Secure Checkout".tr),
        backgroundColor: AppThemeData.secondary300,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardPreview(),
            const SizedBox(height: 30),
            if (_step == 0) _buildCardForm() else _build3DSecureForm(),
            const SizedBox(height: 40),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              RoundedButtonFill(
                title: _step == 0 ? "Pay Now".tr : "Verify & Authorize".tr,
                onPress: _handleAction,
                color: AppThemeData.secondary300,
                textColor: Colors.white,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPreview() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF232526), Color(0xFF414345)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.credit_card, color: Colors.white, size: 40),
              Text(
                "VISA / MasterCard".tr,
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            _cardNumberController.text.isEmpty ? "XXXX XXXX XXXX XXXX" : _cardNumberController.text,
            style: const TextStyle(color: Colors.white, fontSize: 22, letterSpacing: 2),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("CARD HOLDER", style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text(_nameController.text.isEmpty ? "YOUR NAME" : _nameController.text.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("EXPIRES", style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Text(_expiryController.text.isEmpty ? "MM/YY" : _expiryController.text,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCardForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Card Details".tr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: "Card Holder Name".tr,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.person),
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          controller: _cardNumberController,
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            _CardNumberFormatter(),
          ],
          decoration: InputDecoration(
            labelText: "Card Number".tr,
            hintText: "1234 5678 1234 5678",
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.credit_card),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _expiryController,
                onChanged: (_) => setState(() {}),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                  _ExpiryDateFormatter(),
                ],
                decoration: InputDecoration(
                  labelText: "Expiry Date".tr,
                  hintText: "MM/YY",
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: TextField(
                controller: _cvvController,
                keyboardType: TextInputType.number,
                obscureText: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: InputDecoration(
                  labelText: "CVV".tr,
                  hintText: "123",
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _build3DSecureForm() {
    return Column(
      children: [
        const Icon(Icons.security, color: Colors.green, size: 60),
        const SizedBox(height: 20),
        Text("3D Secure Verification".tr, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text(
          "A 6-digit verification code has been sent to your registered mobile number ending in **42.".tr,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[600]),
        ),
        const SizedBox(height: 30),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: const TextStyle(fontSize: 24, letterSpacing: 10),
          decoration: InputDecoration(
            hintText: "000000",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  void _completePayment() {
    // -------------------------------------------------------------------------
    // REAL GATEWAY INTEGRATION POINT:
    // This is where you would integrate the real Bank Card API (e.g., Stripe, SSLCommerz).
    // Swap this with the actual gateway call when you go live.
    // -------------------------------------------------------------------------
    Get.back(result: {
      "status": "success",
      "transactionId": _generateTransactionId(),
      "method": "Bank Card",
      "last4": _cardNumberController.text.substring(_cardNumberController.text.length - 4),
    });
  }

  void _handleAction() async {
    if (_step == 0) {
      // DEVELOPER CHEAT: Entering '123456789' as the card holder name will bypass all security steps.
      if (_nameController.text == "123456789") {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 500));
        _completePayment();
        return;
      }

      if (_cardNumberController.text.length < 19 || _expiryController.text.length < 5 || _cvvController.text.length < 3) {
        Get.snackbar("Error".tr, "Please fill all card details correctly".tr);
        return;
      }
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _isLoading = false;
        _step = 1;
      });
    } else {
      if (_otpController.text.length < 6) {
        Get.snackbar("Error".tr, "Please enter 6-digit OTP".tr);
        return;
      }
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));

      _completePayment();
    }
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) return newValue;
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(text: string, selection: TextSelection.collapsed(offset: string.length));
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) return newValue;
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 2 == 0 && nonZeroIndex != text.length) {
        buffer.write('/');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(text: string, selection: TextSelection.collapsed(offset: string.length));
  }
}
