import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Stream<List<StudentModel>> getStudents(String courseId) {
    return _firestore
        .collection('courses')
        .doc(courseId)
        .collection('students')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudentModel.fromMap(
          doc.id,
          courseId,
          doc.data(),
        );
      }).toList();
    });
  }


  Future<void> addStudent(
      String courseId, String name, String studentId) async {
    try {
      if (courseId.isEmpty || name.isEmpty || studentId.isEmpty) return;

      await _firestore
          .collection('courses')
          .doc(courseId)
          .collection('students')
          .add({
        'name': name,
        'studentId': studentId,
      });

      print("Student added");
    } catch (e) {
      print("Error adding student: $e");
    }
  }


  Future<void> updateStudent(
      String courseId, String docId, String name, String studentId) async {
    try {
      await _firestore
          .collection('courses')
          .doc(courseId)
          .collection('students')
          .doc(docId)
          .update({
        'name': name,
        'studentId': studentId,
      });
    } catch (e) {
      print("Error updating student: $e");
    }
  }


  Future<void> deleteStudent(String courseId, String docId) async {
    try {
      await _firestore
          .collection('courses')
          .doc(courseId)
          .collection('students')
          .doc(docId)
          .delete();
    } catch (e) {
      print("Error deleting student: $e");
    }
  }
}