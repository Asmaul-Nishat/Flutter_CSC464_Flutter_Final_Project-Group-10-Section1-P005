import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../providers/course_provider.dart';
import '../models/routine_model.dart';
import '../models/course_model.dart';
import 'login_page.dart';

class WeeklyRoutinePage extends StatefulWidget {
  const WeeklyRoutinePage({super.key});

  @override
  State<WeeklyRoutinePage> createState() => _WeeklyRoutinePageState();
}

class _WeeklyRoutinePageState extends State<WeeklyRoutinePage> {
  String? selectedCourseId;

  final List<String> days = [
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


  void showEditDialog(RoutineModel r) {
    final timeController = TextEditingController(text: r.time);
    String selectedDay = r.day;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setStateDialog) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text("Edit Routine"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedDay,
                  items: days
                      .map((d) => DropdownMenuItem(
                    value: d,
                    child: Text(d),
                  ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setStateDialog(() => selectedDay = v);
                    }
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(
                    hintText: "Time",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  context.read<RoutineProvider>().updateRoutine(
                    r.courseId,
                    r.docId,
                    selectedDay,
                    timeController.text.trim(),
                  );

                  Navigator.pop(dialogContext);
                },
                child: const Text("Save"),
              ),
            ],
          );
        },
      ),
    );
  }


  void confirmDelete(RoutineModel r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Delete Routine"),
        content: const Text("Are you sure you want to delete this routine?"),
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
              context
                  .read<RoutineProvider>()
                  .deleteRoutine(r.courseId, r.docId);
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.read<CourseProvider>();
    final routineProvider = context.read<RoutineProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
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
                      "Weekly Routine",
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

          const SizedBox(height: 12),


          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: StreamBuilder<List<CourseModel>>(
              stream: courseProvider.getCourses(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final courses = snapshot.data!;

                if (selectedCourseId == null && courses.isNotEmpty) {
                  selectedCourseId = courses.first.id;
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonFormField<String>(
                    dropdownColor: Colors.white,
                    value: selectedCourseId,
                    decoration: const InputDecoration(border: InputBorder.none),
                    items: courses.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text("${c.name} (${c.code})"),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() => selectedCourseId = v);
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),


          Expanded(
            child: selectedCourseId == null
                ? const Center(child: Text("Select a course"))
                : StreamBuilder<List<RoutineModel>>(
              stream: routineProvider.getRoutine(selectedCourseId!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final routines = snapshot.data!;

                if (routines.isEmpty) {
                  return const Center(child: Text("No routine added"));
                }

                final Map<String, List<RoutineModel>> grouped = {
                  for (var d in days) d: []
                };

                for (var r in routines) {
                  grouped[r.day]?.add(r);
                }

                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: days.map((day) {
                    final dayRoutines = grouped[day]!;

                    if (dayRoutines.isEmpty) return const SizedBox();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                          const SizedBox(height: 10),

                          ...dayRoutines.map((r) {
                            return Row(
                              children: [
                                const Icon(Icons.schedule,
                                    color: Colors.indigo, size: 18),
                                const SizedBox(width: 10),
                                Expanded(child: Text(r.time)),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.indigo),
                                  onPressed: () => showEditDialog(r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.indigo),
                                  onPressed: () => confirmDelete(r),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}