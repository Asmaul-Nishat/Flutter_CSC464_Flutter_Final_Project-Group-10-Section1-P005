import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/routine_model.dart';

class RoutineProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<void> addRoutine(String courseId, String day, String time) async {
    if (courseId.isEmpty || day.isEmpty || time.isEmpty) return;

    await _firestore
        .collection('courses')
        .doc(courseId)
        .collection('routine')
        .add({
      'courseId': courseId,
      'day': day,
      'time': time,
    });
  }


  Stream<List<RoutineModel>> getRoutine(String courseId) {
    return _firestore
        .collection('courses')
        .doc(courseId)
        .collection('routine')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return RoutineModel.fromMap(
          doc.id,
          courseId,
          doc.data(),
        );
      }).toList();
    });
  }


  Future<void> updateRoutine(
      String courseId,
      String docId,
      String day,
      String time,
      ) async {
    await _firestore
        .collection('courses')
        .doc(courseId)
        .collection('routine')
        .doc(docId)
        .update({
      'day': day,
      'time': time,
    });
  }


  Future<void> deleteRoutine(String courseId, String docId) async {
    await _firestore
        .collection('courses')
        .doc(courseId)
        .collection('routine')
        .doc(docId)
        .delete();
  }
}