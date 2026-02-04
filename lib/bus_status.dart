import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bussafety/login.dart';

class BusStatusPage extends StatefulWidget {
  final String bid;
  const BusStatusPage({Key? key, required this.bid}) : super(key: key);

  @override
  State<BusStatusPage> createState() => _BusStatusPageState();
}

class _BusStatusPageState extends State<BusStatusPage> {
  // API data
  List<dynamic> attendance = [];
  List<dynamic> busData = [];

  // Status flags
  bool busStarted = false;
  bool studentEnteredBus = false;
  String accidentStatus = "pending"; // pending / yes / no

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAll();
  }

  Future<void> fetchAll() async {
    await Future.wait([getAttendance(), getBusStatus()]);

    setState(() {
      isLoading = false;
    });
  }

  /// 👩‍🎓 Attendance API
  Future<void> getAttendance() async {
    try {
      final response = await dio.get('$baseurl/attendenceapi/${widget.bid}');
      print("Attendance: ${response.data}");

      if (response.statusCode == 200 && response.data.isNotEmpty) {
        attendance = response.data;

        studentEnteredBus = attendance[0]['Attendence'] == 'present';
      }
    } catch (e) {
      print("Attendance error: $e");
    }
  }

  /// 🚌 Bus + Accident API
  Future<void> getBusStatus() async {
    try {
      final response = await dio.get('$baseurl/accidentapi');
      print("Bus data: ${response.data}");

      if (response.statusCode == 200 && response.data.isNotEmpty) {
        // match by BUSID
        final bus = response.data.firstWhere(
          (b) => b['BUSID'].toString() == widget.bid,
          orElse: () => null,
        );

        if (bus != null) {
          busStarted = bus['status'] == 'running';
          accidentStatus = bus['Accident']; // pending / yes / no
        }
      }
    } catch (e) {
      print("Bus error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                      _glassCard(child: _mainStatusRing()),
                      const SizedBox(height: 24),
                      _glassCard(child: _journeyTimeline()),
                      const SizedBox(height: 24),
                      _glassCard(child: _statusSummary()),
                      const SizedBox(height: 24),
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

  /// 🔙 App bar
  Widget _appBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: const [
          BackButton(color: Colors.white),
          SizedBox(width: 8),
          Text(
            "Bus Status",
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

  /// 🟢 Main Ring
  Widget _mainStatusRing() {
    final color = busStarted ? Colors.greenAccent : Colors.redAccent;

    return Column(
      children: [
        Container(
          height: 140,
          width: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 6),
          ),
          child: Center(
            child: Icon(Icons.directions_bus, size: 48, color: color),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          busStarted ? "Bus Started" : "Bus Not Started",
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// 🧭 Timeline
  Widget _journeyTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Journey Status",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        _timelineStep("Bus Started", busStarted),
        _timelineStep("Student Entered Bus", studentEnteredBus),
        _timelineStep("En Route to School", false, disabled: true),
      ],
    );
  }

  /// 📊 Summary
  Widget _statusSummary() {
    return Row(
      children: [
        Expanded(
          child: _summaryTile(
            "Bus",
            busStarted ? "Running" : "Stopped",
            busStarted ? Colors.greenAccent : Colors.redAccent,
            Icons.directions_bus,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _summaryTile(
            "Student",
            studentEnteredBus ? "On Board" : "Not On Board",
            studentEnteredBus ? Colors.greenAccent : Colors.orangeAccent,
            Icons.person,
          ),
        ),
      ],
    );
  }

  Widget _timelineStep(String title, bool done, {bool disabled = false}) {
    final color = disabled
        ? Colors.white24
        : done
        ? Colors.greenAccent
        : Colors.orangeAccent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          CircleAvatar(radius: 10, backgroundColor: color),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(color: disabled ? Colors.white38 : Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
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
