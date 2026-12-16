class Student {
  final int id;
  final String name;
  final String email;
  final String phone;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: int.parse(json['id'].toString()),
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
    );
  }
}