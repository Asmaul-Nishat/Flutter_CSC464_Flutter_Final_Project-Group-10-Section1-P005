import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../providers/student_provider.dart';
import 'student_list_page.dart';
import 'login_page.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String? selectedCourseId;

  final nameController = TextEditingController();
  final idController = TextEditingController();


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

  void addStudent() {
    final name = nameController.text.trim();
    final id = idController.text.trim();

    if (selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select a course first")),
      );
      return;
    }

    if (name.isEmpty || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    context.read<StudentProvider>().addStudent(
      selectedCourseId!,
      name,
      id,
    );

    nameController.clear();
    idController.clear();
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
                      "Students",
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

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [


                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [


                        StreamBuilder(
                          stream: courseProvider.getCourses(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const CircularProgressIndicator();
                            }

                            final courses = snapshot.data!;

                            return DropdownButtonFormField<String>(
                              dropdownColor: Colors.white,
                              value: selectedCourseId,
                              hint: const Text("Select Course"),
                              items: courses.map<DropdownMenuItem<String>>((c) {
                                return DropdownMenuItem(
                                  value: c.id,
                                  child: Text("${c.name} (${c.code})"),
                                );
                              }).toList(),
                              onChanged: (v) {
                                setState(() {
                                  selectedCourseId = v;
                                });
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 10),

                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            hintText: "Student Name",
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextField(
                          controller: idController,
                          decoration: const InputDecoration(
                            hintText: "Student ID",
                          ),
                        ),

                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: addStudent,
                            child: const Text("Add Student"),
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
                            onPressed: selectedCourseId == null
                                ? null
                                : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => StudentListPage(
                                    courseId: selectedCourseId!,
                                  ),
                                ),
                              );
                            },
                            child: const Text("View Students"),
                          ),
                        ),
                      ],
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