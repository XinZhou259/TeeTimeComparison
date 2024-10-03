class Course {
  int? id;
  String? courseName;
  String? courseURL;

  Course({this.id, this.courseName, this.courseURL});

  Course.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    courseName = json['courseName'];
    courseURL = json['courseURL'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseName': courseName,
      'courseURL': courseURL,
    };
  }
}
