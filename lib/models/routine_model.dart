class RoutineModel {
  final String docId;
  final String courseId;
  final String day;
  final String time;

  RoutineModel({
    required this.docId,
    required this.courseId,
    required this.day,
    required this.time,
  });

  factory RoutineModel.fromMap(
      String docId, String courseId, Map<String, dynamic> data) {
    return RoutineModel(
      docId: docId,
      courseId: courseId,
      day: data['day'] ?? '',
      time: data['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'day': day,
      'time': time,
    };
  }
}