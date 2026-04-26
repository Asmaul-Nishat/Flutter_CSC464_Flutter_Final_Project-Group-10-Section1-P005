import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';

class AttendanceProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveAttendance(AttendanceModel model) async {
    try {
      if (model.courseId.isEmpty) {
        print("ERROR: courseId is empty");
        return;
      }

      await _firestore
          .collection('courses')
          .doc(model.courseId)
          .collection('attendance')
          .add(model.toMap());

      print("Attendance saved successfully");
    }
    catch (e) {
      print("Save attendance error: $e");
    }
  }

  Stream<List<AttendanceModel>> getAttendance(String courseId) {
    return _firestore
        .collection('courses')
        .doc(courseId)
        .collection('attendance')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        AttendanceModel.fromMap(doc.data(), courseId))
        .toList());
  }
}