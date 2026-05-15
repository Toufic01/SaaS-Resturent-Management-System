import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:store/themes/app_them_data.dart';
import 'package:store/themes/round_button_fill.dart';

class SimulatedGatewayScreen extends StatefulWidget {
  final String paymentMethod;
  final String amount;

  const SimulatedGatewayScreen({super.key, required this.paymentMethod, required this.amount});

  @override
  State<SimulatedGatewayScreen> createState() => _SimulatedGatewayScreenState();
}

class _SimulatedGatewayScreenState extends State<SimulatedGatewayScreen> {
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  int _step = 0; // 0: Number, 1: OTP
  bool _isLoading = false;

  String _generateTransactionId() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return 'TRX-${List.generate(10, (index) => chars[Random().nextInt(chars.length)]).join()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.paymentMethod.capitalizeFirst} Gateway"),
        backgroundColor: widget.paymentMethod == "bkash" ? const Color(0xFFD12053) : (widget.paymentMethod == "nagad" ? const Color(0xFFED1C24) : AppThemeData.secondary300),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            _buildLogo(),
            const SizedBox(height: 40),
            Text(
              "Pay ${widget.amount} BDT",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              _step == 0 ? "Enter your ${widget.paymentMethod} number" : "Enter the OTP sent to your phone",
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),
            _step == 0 ? _buildNumberInput() : _buildOTPInput(),
            const Spacer(),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              RoundedButtonFill(
                title: _step == 0 ? "Send OTP" : "Confirm Payment",
                onPress: _handleAction,
                color: widget.paymentMethod == "bkash" ? const Color(0xFFD12053) : (widget.paymentMethod == "nagad" ? const Color(0xFFED1C24) : AppThemeData.secondary300),
                textColor: Colors.white,
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.payment,
        size: 50,
        color: widget.paymentMethod == "bkash" ? const Color(0xFFD12053) : (widget.paymentMethod == "nagad" ? const Color(0xFFED1C24) : AppThemeData.secondary300),
      ),
    );
  }

  Widget _buildNumberInput() {
    return TextField(
      controller: _numberController,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.phone_android),
        hintText: "01XXXXXXXXX",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildOTPInput() {
    return TextField(
      controller: _otpController,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 6,
      style: const TextStyle(fontSize: 24, letterSpacing: 10),
      decoration: InputDecoration(
        hintText: "000000",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _completePayment() {
    // -------------------------------------------------------------------------
    // REAL GATEWAY INTEGRATION POINT:
    // When you have the real API (e.g., bKash/Nagad SDK), you should trigger it here.
    // The real API will usually return a transaction ID and status.
    // -------------------------------------------------------------------------
    Get.back(result: {
      "status": "success",
      "transactionId": _generateTransactionId(),
      "method": widget.paymentMethod,
    });
  }

  void _handleAction() async {
    if (_step == 0) {
      // DEVELOPER CHEAT: Entering '123456789' will bypass the OTP step and finish the payment immediately for testing purposes.
      if (_numberController.text == "123456789") {
        setState(() => _isLoading = true);
        await Future.delayed(const Duration(milliseconds: 500));
        _completePayment();
        return;
      }

      if (_numberController.text.length < 11) {
        Get.snackbar("Error", "Please enter a valid number");
        return;
      }
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _isLoading = false;
        _step = 1;
      });
    } else {
      if (_otpController.text.length < 6) {
        Get.snackbar("Error", "Please enter 6-digit OTP");
        return;
      }
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));

      _completePayment();
    }
  }
}
