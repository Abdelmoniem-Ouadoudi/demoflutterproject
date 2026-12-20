import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/student.dart';

// The Android emulator reaches the PC through 10.0.2.2.
// On a real phone, replace the host with the PC's LAN IP (e.g. 192.168.1.20).
final baseUrl = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? 'http://10.0.2.2:8080/WildflyProject'
    : 'http://localhost:8080/WildflyProject';

class StudentService {
  Future<List<Student>> getAll() async {
    final list = _check(await http.get(Uri.parse('$baseUrl/students')));
    return [for (final s in list) Student.fromJson(s)];
  }

  Future<Student> getById(int id) async =>
      Student.fromJson(_check(await http.get(Uri.parse('$baseUrl/students/$id'))));

  // POST: the server answers 201 with the new student (and its id).
  Future<Student> create(Student s) async => Student.fromJson(_check(
        await http.post(
          Uri.parse('$baseUrl/students'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(s.toJson()),
        ),
      ));

  Future<void> update(Student s) async {
    _check(await http.put(
      Uri.parse('$baseUrl/students/${s.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(s.toJson()),
    ));
  }

  // DELETE: the server answers 204 (no content).
  Future<void> delete(int id) async =>
      _check(await http.delete(Uri.parse('$baseUrl/students/$id')));

  // Returns the decoded JSON, or throws the server's error message.
  dynamic _check(http.Response res) {
    // The API sends no charset, so decode as UTF-8 to keep accents.
    final body = utf8.decode(res.bodyBytes);
    final json = body.isEmpty ? null : jsonDecode(body);
    if (res.statusCode >= 200 && res.statusCode < 300) return json; // 200, 201, 204
    if (res.statusCode == 404) throw Exception('Student not found');
    throw Exception(json is Map ? json['error'] : 'HTTP ${res.statusCode}');
  }
}
