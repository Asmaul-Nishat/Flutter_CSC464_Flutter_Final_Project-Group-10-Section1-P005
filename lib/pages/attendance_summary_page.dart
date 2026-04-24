import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/course_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/attendance_model.dart';
import '../models/course_model.dart';
import 'login_page.dart';

class StudentAttendanceSummaryPage extends StatefulWidget {
  const StudentAttendanceSummaryPage({super.key});

  @override
  State<StudentAttendanceSummaryPage> createState() =>
      _StudentAttendanceSummaryPageState();
}

class _StudentAttendanceSummaryPageState
    extends State<StudentAttendanceSummaryPage> {
  String? selectedCourse;
  String? selectedDate;

  Future<void> pickDate() async {
    if (selectedCourse == null) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),

      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.indigo,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked.toString().split(' ')[0];
      });
    }
  }


  void logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
              );
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseStream =
    context.read<CourseProvider>().getCourses();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      body: Column(
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 25),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Attendance Summary",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Performance report",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: logout,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),


          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: StreamBuilder<List<CourseModel>>(
                stream: courseStream,
                builder: (context, courseSnap) {
                  if (!courseSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final courses = courseSnap.data!;

                  return Column(
                    children: [

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: DropdownButtonFormField<String>(
                          dropdownColor: Colors.white,
                          value: selectedCourse,
                          decoration: const InputDecoration(
                            hintText: "Select Course",
                            border: InputBorder.none,
                          ),
                          items: courses.map((c) {
                            return DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setState(() {
                              selectedCourse = v;
                              selectedDate = null;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 10),


                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: selectedCourse == null
                                  ? null
                                  : pickDate,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.calendar_today, size: 18),
                              label: Text(selectedDate ?? "Filter by Date"),
                            ),
                          ),
                          if (selectedDate != null)
                            IconButton(
                              icon: const Icon(Icons.clear, color: Colors.indigo),
                              onPressed: () =>
                                  setState(() => selectedDate = null),
                            ),
                        ],
                      ),

                      const SizedBox(height: 14),


                      Expanded(
                        child: selectedCourse == null
                            ? const Center(child: Text("Select a course to view report"))
                            : StreamBuilder<List<AttendanceModel>>(
                          stream: context
                              .read<AttendanceProvider>()
                              .getAttendance(selectedCourse!),
                          builder: (context, snap) {
                            if (!snap.hasData) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            final allData = snap.data!;

                            final history = selectedDate == null
                                ? allData
                                : allData.where((e) {
                              final d = e.date.toString().split(' ')[0];
                              return d == selectedDate;
                            }).toList();

                            Map<String, int> total = {};
                            Map<String, int> present = {};

                            for (var record in allData) {
                              record.records.forEach((student, status) {
                                total[student] = (total[student] ?? 0) + 1;

                                if (status == "Present") {
                                  present[student] =
                                      (present[student] ?? 0) + 1;
                                }
                              });
                            }

                            return ListView(
                              children: [
                                const Text(
                                  "Attendance History",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                if (history.isEmpty)
                                  const Text("No records found")
                                else
                                  ...history.map((e) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Date: ${e.date.toString().split(' ')[0]}",
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 6),
                                          ...e.records.entries.map(
                                                (s) => Text("${s.key} : ${s.value}"),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),

                                const SizedBox(height: 20),

                                const Text(
                                  "Attendance Summary (%)",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                if (total.isEmpty)
                                  const Text("No summary data")
                                else
                                  ...total.entries.map((e) {
                                    final student = e.key;
                                    final t = e.value;
                                    final p = present[student] ?? 0;
                                    final percent = (p / t) * 100;

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(student,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                      FontWeight.w600)),
                                              Text(
                                                "$p / $t classes",
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "${percent.toStringAsFixed(1)}%",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: percent >= 75
                                                  ? Colors.green
                                                  : Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}