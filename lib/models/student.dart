class Student {
  const Student({
    this.id, // null for a new student (the server gives it)
    required this.firstName,
    required this.lastName,
    required this.dateBirth,
  });

  final int? id;
  final String firstName;
  final String lastName;
  final DateTime dateBirth;

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'],
        firstName: json['firstName'],
        lastName: json['lastName'],
        dateBirth: DateTime.parse(json['dateBirth']),
      );

  // Body of the POST/PUT request (the id is never sent in the body).
  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'dateBirth': formatDate(dateBirth),
      };
}

// "yyyy-MM-dd", the format the API uses.
String formatDate(DateTime d) => d.toIso8601String().substring(0, 10);
