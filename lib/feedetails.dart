import 'dart:ui';
import 'package:bussafety/payment.dart';
import 'package:flutter/material.dart';
import 'package:bussafety/login.dart'; // dio & baseurl

class PaymentModel {
  final int fair;
  final double amount; 
  final String studentName;
  final String status;
  final String date;

  PaymentModel({
    required this.fair,
    required this.amount,
    required this.studentName,
    required this.status,
    required this.date,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      fair: json['fair'],
      amount: (json['amount'] ?? 0).toDouble(),
      studentName: json['student_name'],
      status: json['status'],
      date: json['date'],
    );
  }

  double get due => fair - amount;
  bool get isPaid => amount >= fair;
}

class FeeDetailsPage extends StatefulWidget {
  final int? sid;
  const FeeDetailsPage({Key? key, required this.sid}) : super(key: key);

  @override
  State<FeeDetailsPage> createState() => _FeeDetailsPageState();
}

class _FeeDetailsPageState extends State<FeeDetailsPage> {
  List<PaymentModel> payment = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getPayment();
  }

  Future<void> getPayment() async {
    try {
      final response = await dio.get('$baseurl/busfare/${widget.sid}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        payment = (response.data as List)
            .map((e) => PaymentModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error fetching payment data')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  double get totalFee => payment.fold(0, (sum, e) => sum + e.fair);
  double get totalPaid => payment.fold(0, (sum, e) => sum + e.amount);
  double get totalDue => totalFee - totalPaid;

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
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Column(
                  children: [
                    _appBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _glassCard(child: _studentHeader()),
                            const SizedBox(height: 20),
                            _glassCard(child: _feeSummary()),
                            const SizedBox(height: 20),
                            _glassCard(child: _installmentList()),
                            const SizedBox(height: 30),
                            if (totalDue > 0) _payNowButton(),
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
            "Fee Details",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentHeader() {
    if (payment.isEmpty) return const SizedBox();
    return Row(
      children: [
        const CircleAvatar(
          radius: 36,
          backgroundColor: Color(0xFFE1B382),
          child: Icon(Icons.person, size: 38, color: Colors.black),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              payment.first.studentName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text("Bus Fee", style: TextStyle(color: Colors.white70)),
          ],
        ),
      ],
    );
  }

  Widget _feeSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Fee Summary",
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        _summaryRow("Total Fee", "₹ ${totalFee.toInt()}"),
        _summaryRow("Paid Amount", "₹ ${totalPaid.toInt()}",
            valueColor: Colors.greenAccent),
        _summaryRow("Due Amount", "₹ ${totalDue.toInt()}",
            valueColor: Colors.orangeAccent),
      ],
    );
  }

  Widget _installmentList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Installments",
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payment.length,
          itemBuilder: (context, index) {
            final item = payment[index];
            return _installmentTile(
              title: "Bus Fare",
              amount: "Paid: ₹${item.amount.toInt()}  |  Due: ₹${item.due.toInt()}",
              dueDate: item.date,
              status: item.isPaid ? "PAID" : "PENDING",
              statusColor: item.isPaid ? Colors.greenAccent : Colors.orangeAccent,
            );
          },
        ),
      ],
    );
  }

  Widget _payNowButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => _onPayNow(totalDue),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE1B382),
          foregroundColor: Colors.black,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(
          "Pay ₹${totalDue.toInt()}",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _onPayNow(double amount) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          amount: totalDue,
          studentId: widget.sid!,
        ),
      ),
    );

    // Refresh after successful payment
    if (result == true) {
      setState(() => isLoading = true);
      await getPayment();
    }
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

  Widget _summaryRow(String title, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _installmentTile({
    required String title,
    required String amount,
    required String dueDate,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text("Date: $dueDate", style: const TextStyle(color: Colors.white70)),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(status,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
