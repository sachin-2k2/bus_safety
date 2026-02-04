import 'dart:ui';
import 'package:bussafety/bus_status.dart';
import 'package:bussafety/feedetails.dart';
import 'package:bussafety/login.dart';
import 'package:flutter/material.dart';

class StudentDetailsPage extends StatefulWidget {
  const StudentDetailsPage({Key? key}) : super(key: key);

  @override
  State<StudentDetailsPage> createState() => _StudentDetailsPageState();
}

class _StudentDetailsPageState extends State<StudentDetailsPage> {
  List<dynamic> stud = [];
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    getstud();
  }

  Future<void> getstud() async {
    try {
      final response = await dio.get('$baseurl/studentapi/$lid');
      print(response.data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          stud = response.data;
          selectedIndex = 0;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error fetching student data')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedStudent =
        stud.isNotEmpty ? stud[selectedIndex] : null;

    return Scaffold(
      body: stud.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F2027),
                    Color(0xFF203A43),
                    Color(0xFF2C5364),
                  ],
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _glassCard(child: _studentSelector()),
                      const SizedBox(height: 20),
                      _glassCard(child: _studentProfile(selectedStudent)),
                      const SizedBox(height: 20),
                      _glassCard(child: _studentDetails(selectedStudent)),
                      const SizedBox(height: 26),
                      _navigationButtons(context, selectedStudent),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// 🔽 Student Dropdown
  Widget _studentSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Select Student",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: selectedIndex,
          dropdownColor: const Color(0xFF203A43),
          iconEnabledColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          items: List.generate(stud.length, (index) {
            return DropdownMenuItem<int>(
              value: index,
              child: Text(stud[index]['student']['name']),
            );
          }),
          onChanged: (value) {
            setState(() {
              selectedIndex = value!;
            });
          },
        ),
      ],
    );
  }

  /// 👤 Student Profile
  Widget _studentProfile(dynamic studentData) {
    var student = studentData['student'];

    return Row(
      children: [
        const CircleAvatar(
          radius: 40,
          backgroundColor: Color(0xFFE1B382),
          child: Icon(Icons.person, size: 42, color: Colors.black),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              student['name'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Student ID: ${student['admissno']}",
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }

  /// 📄 Student Details
  Widget _studentDetails(dynamic studentData) {
    var student = studentData['student'];
    var parent = studentData['parent'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Student Information",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        _infoRow("Class", student['classs']),
        _infoRow("Admission No", student['admissno'].toString()),
        _infoRow("Age", student['age'].toString()),
        _infoRow("Student Email", student['Email']),
        _infoRow("Guardian Name", parent['name']),
        _infoRow("Guardian Email", parent['Email']),
        _infoRow("Guardian Mobile", parent['mobileneno'].toString()),
      ],
    );
  }

  /// 🔘 Navigation Buttons
  Widget _navigationButtons(BuildContext context, dynamic selectedStudent) {
    return Column(
      children: [
        _navButton(
          "Fee Details",
          Icons.account_balance_wallet_outlined,
          const Color(0xFFE1B382),
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FeeDetailsPage(
                  sid: selectedStudent['student']['id'],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _navButton(
          "Bus Status",
          Icons.directions_bus_outlined,
          Colors.lightBlueAccent,
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BusStatusPage(
                  bid: selectedStudent['busid'],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _navButton(
          "Logout",
          Icons.logout,
          Colors.redAccent,
          () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => ParentLoginPage()),
              (route) => false,
            );
          },
        ),
      ],
    );
  }

  /// 🧩 UI Helpers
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

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navButton(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: color.withOpacity(0.18),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
