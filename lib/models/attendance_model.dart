class AttendanceModel {
  final String courseId;
  final DateTime date;
  final Map<String, String> records;

  AttendanceModel({
    required this.courseId,
    required this.date,
    required this.records,
  });

  factory AttendanceModel.fromMap(
      Map<String, dynamic> map, String courseId) {
    return AttendanceModel(
      courseId: courseId,
      date: DateTime.parse(map['date']),
      records: Map<String, String>.from(map['records']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'records': records,
    };
  }

}