import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bussafety/login.dart'; // dio & baseurl

class PaymentPage extends StatefulWidget {
  final double amount; // total due
  final int studentId;

  const PaymentPage({Key? key, required this.amount, required this.studentId})
      : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = "UPI";
  bool isLoading = false;

  final TextEditingController amountCtrl = TextEditingController();
  final TextEditingController upiCtrl = TextEditingController();
  final TextEditingController cardNumberCtrl = TextEditingController();
  final TextEditingController expiryCtrl = TextEditingController();
  final TextEditingController cvvCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    amountCtrl.text = widget.amount.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _appBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _glassCard(child: _amountInput()),
                      const SizedBox(height: 20),
                      _glassCard(child: _paymentOptions()),
                      const SizedBox(height: 16),
                      if (selectedMethod == "UPI") _glassCard(child: _upiForm()),
                      if (selectedMethod == "CARD") _glassCard(child: _cardForm()),
                      const SizedBox(height: 30),
                      _payButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          const Text(
            "Payment",
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
        ],
      ),
    );
  }

  Widget _amountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Enter Amount", style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 10),
        TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 20),
          decoration: _inputDecoration(
            "Max ₹${widget.amount.toInt()}",
            prefix: "₹ ",
          ),
        ),
      ],
    );
  }

  Widget _paymentOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Payment Method",
            style: TextStyle(color: Colors.white, fontSize: 18)),
        const SizedBox(height: 14),
        _methodTile("UPI", Icons.qr_code),
        const SizedBox(height: 10),
        _methodTile("CARD", Icons.credit_card),
      ],
    );
  }

  Widget _methodTile(String value, IconData icon) {
    final selected = selectedMethod == value;
    return GestureDetector(
      onTap: () => setState(() => selectedMethod = value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(selected ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFFE1B382)
                : Colors.white.withOpacity(0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (selected)
              const Icon(Icons.check_circle, color: Color(0xFFE1B382)),
          ],
        ),
      ),
    );
  }

  Widget _upiForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("UPI ID", style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        TextField(
          controller: upiCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: _inputDecoration("example@upi"),
        ),
      ],
    );
  }

  Widget _cardForm() {
    return Column(
      children: [
        _cardField("Card Number", cardNumberCtrl),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _cardField("MM/YY", expiryCtrl)),
            const SizedBox(width: 10),
            Expanded(child: _cardField("CVV", cvvCtrl, obscure: true)),
          ],
        ),
      ],
    );
  }

  Widget _cardField(String hint, TextEditingController ctrl,
      {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(hint),
    );
  }

  Widget _payButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : _onPay,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE1B382),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.black)
            : const Text("Proceed to Pay", style: TextStyle(fontSize: 16)),
      ),
    );
  }

  Future<void> _onPay() async {
    final amount = double.tryParse(amountCtrl.text) ?? 0;

    if (amount <= 0 || amount > widget.amount) {
      _error("Enter valid amount");
      return;
    }

    if (selectedMethod == "UPI" && upiCtrl.text.isEmpty) {
      _error("Enter UPI ID");
      return;
    }

    if (selectedMethod == "CARD" &&
        (cardNumberCtrl.text.isEmpty ||
            expiryCtrl.text.isEmpty ||
            cvvCtrl.text.isEmpty)) {
      _error("Enter card details");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await dio.post(
        '$baseurl/busfare/${widget.studentId}',
        data: {
          "amount": amount,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Payment successful")));
        Navigator.pop(context, true); // <--- return true on success
      }
    } catch (e) {
      _error("Payment failed");
      print(e);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _inputDecoration(String hint, {String? prefix}) {
    return InputDecoration(
      prefixText: prefix,
      prefixStyle: const TextStyle(color: Colors.white, fontSize: 20),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withOpacity(0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.25)),
          ),
          child: child,
        ),
      ),
    );
  }
}
