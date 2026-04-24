class StudentModel {
  final String docId;
  final String name;
  final String studentId;
  final String courseId;

  StudentModel({
    required this.docId,
    required this.name,
    required this.studentId,
    required this.courseId,
  });

  factory StudentModel.fromMap(
      String docId, String courseId, Map<String, dynamic> data) {
    return StudentModel(
      docId: docId,
      name: data['name'] ?? '',
      studentId: data['studentId'] ?? '',
      courseId: courseId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'studentId': studentId,
    };
  }
}