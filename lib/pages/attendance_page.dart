import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../providers/student_provider.dart';
import '../providers/attendance_provider.dart';
import '../models/attendance_model.dart';
import '../models/student_model.dart';
import '../models/course_model.dart';
import 'login_page.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String? selectedCourse;
  Map<String, String> status = {};

  void loadStudents(List<StudentModel> students) {
    status = {
      for (var s in students) s.studentId: "Absent",
    };
  }

  void markAllPresent(List<StudentModel> students) {
    setState(() {
      for (var s in students) {
        status[s.studentId] = "Present";
      }
    });
  }

  void resetAll(List<StudentModel> students) {
    setState(() {
      for (var s in students) {
        status[s.studentId] = "Absent";
      }
    });
  }

  void showMessage(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    );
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
    context.watch<CourseProvider>().getCourses();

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
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      "Attendance",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final courses = courseSnap.data!;

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(14),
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
                              status = {};
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      if (selectedCourse != null)
                        Expanded(
                          child: StreamBuilder<List<StudentModel>>(
                            stream: context
                                .read<StudentProvider>()
                                .getStudents(selectedCourse!),
                            builder: (context, snap) {
                              if (!snap.hasData) {
                                return const Center(
                                    child:
                                    CircularProgressIndicator());
                              }

                              final students = snap.data!;

                              if (status.isEmpty) {
                                loadStudents(students);
                              }

                              return Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Quick Actions"),
                                      Row(
                                        children: [
                                          TextButton(
                                            onPressed: () =>
                                                markAllPresent(
                                                    students),
                                            child: const Text(
                                                "All Present"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                resetAll(students),
                                            child:
                                            const Text("Reset"),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: students.length,
                                      itemBuilder: (_, i) {
                                        final s = students[i];
                                        final isPresent =
                                            status[s.studentId] ==
                                                "Present";

                                        return Card(
                                          color: Colors.white,
                                          child: ListTile(
                                            title: Text(s.name),
                                            subtitle: Text(
                                                "ID: ${s.studentId}"),
                                            trailing: Checkbox(
                                              value: isPresent,
                                              activeColor:
                                              Colors.indigo,
                                              onChanged: (v) {
                                                setState(() {
                                                  status[s.studentId] =
                                                  v == true
                                                      ? "Present"
                                                      : "Absent";
                                                });
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            foregroundColor: Colors.white,
                            padding:
                            const EdgeInsets.all(14),
                          ),
                          onPressed: selectedCourse == null
                              ? null
                              : () async {
                            final model =
                            AttendanceModel(
                              courseId: selectedCourse!,
                              date: DateTime.now(),
                              records: status,
                            );

                            await context
                                .read<AttendanceProvider>()
                                .saveAttendance(model);

                            showMessage(
                                "Attendance Saved",
                                Colors.indigo);
                          },
                          child:
                          const Text("Save Attendance"),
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