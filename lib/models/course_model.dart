class CourseModel {
  final String id;
  final String name;
  final String code;

  CourseModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory CourseModel.fromMap(String id, Map<String, dynamic> data) {
    return CourseModel(
      id: id,
      name: data['name'] ?? '',
      code: data['code'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
    };
  }
}