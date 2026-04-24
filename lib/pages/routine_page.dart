import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../providers/course_provider.dart';
import '../models/course_model.dart';
import 'weekly_routine_page.dart';
import 'login_page.dart';

class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  String? selectedCourseId;
  String? selectedDay;

  final timeController = TextEditingController();

  final days = [
    "Saturday",
    "Sunday",
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday"
  ];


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

  void addRoutine() {
    if (selectedCourseId == null ||
        selectedDay == null ||
        timeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    context.read<RoutineProvider>().addRoutine(
      selectedCourseId!,
      selectedDay!,
      timeController.text.trim(),
    );

    timeController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Routine added")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.read<CourseProvider>();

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
                    const Text(
                      "Routine",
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

          const SizedBox(height: 20),


          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [


                  StreamBuilder<List<CourseModel>>(
                    stream: courseProvider.getCourses(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final courses = snapshot.data!;

                      if (selectedCourseId == null && courses.isNotEmpty) {
                        selectedCourseId = courses.first.id;
                      }

                      return DropdownButtonFormField<String>(
                        dropdownColor: Colors.white,
                        value: selectedCourseId,
                        decoration: const InputDecoration(
                          hintText: "Select Course",
                          border: InputBorder.none,
                        ),
                        items: courses
                            .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text("${c.name} (${c.code})"),
                        ))
                            .toList(),
                        onChanged: (v) {
                          setState(() => selectedCourseId = v);
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 10),


                  DropdownButtonFormField<String>(
                    dropdownColor: Colors.white,
                    value: selectedDay,
                    decoration: const InputDecoration(
                      hintText: "Select Day",
                      border: InputBorder.none,
                    ),
                    items: days
                        .map((d) => DropdownMenuItem(
                      value: d,
                      child: Text(d),
                    ))
                        .toList(),
                    onChanged: (v) {
                      setState(() => selectedDay = v);
                    },
                  ),

                  const SizedBox(height: 10),


                  TextField(
                    controller: timeController,
                    decoration: const InputDecoration(
                      hintText: "Enter Time",
                      border: InputBorder.none,
                    ),
                  ),

                  const SizedBox(height: 15),


                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: addRoutine,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Add Routine"),
                    ),
                  ),

                  const SizedBox(height: 10),


                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WeeklyRoutinePage(),
                          ),
                        );
                      },
                      child: const Text("View Weekly Routine"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}