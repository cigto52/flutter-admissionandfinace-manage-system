class Course {
  final String id;
  final String title;
  final double fee;

  Course({required this.id, required this.title, required this.fee});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'fee': fee,
    };
  }

  factory Course.fromMap(String id, Map<String, dynamic> map) {
    return Course(
      id: id,
      title: map['title'],
      fee: (map['fee'] as num).toDouble(),
    );
  }
}
