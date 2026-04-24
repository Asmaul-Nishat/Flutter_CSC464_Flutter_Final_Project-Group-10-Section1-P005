import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Stream<List<CourseModel>> getCourses() {
    return _firestore.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CourseModel.fromMap(doc.id, doc.data());
      }).toList();
    });
  }


  Future<void> addCourse(String name, String code) async {
    final doc = FirebaseFirestore.instance.collection('courses').doc();

    await doc.set({
      'name': name,
      'code': code,
    });
  }


  Future<void> updateCourse(String id, String name, String code) async {
    if (name.trim().isEmpty || code.trim().isEmpty) return;

    await _firestore.collection('courses').doc(id).update({
      'name': name,
      'code': code,
    });
  }


  Future<void> deleteCourse(String id) async {
    await _firestore.collection('courses').doc(id).delete();
  }
}