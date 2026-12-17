
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_client.dart';

class Notice {
  final int id;
  final String title;
  final String body;

  Notice({
    required this.id,
    required this.title,
    required this.body,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'],
      title: json['title'],
      body: json['body'],
    );
  }
}

Future<http.Response> postNotice(
    String title, String message) async {
  final url = Uri.https(
    'jsonplaceholder.typicode.com',
    '/posts',
  );

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode({
      'title': title,
      'body': message,
      'userId': 1,
    }),
  );

  return response;
}

Future<List<Notice>> fetchNotices(int userId) async {

  // FINAL CORRECT URL
  final url = Uri.https(
    'jsonplaceholder.typicode.com',
    '/posts',
    {'userId': userId.toString()},
  );

  final response = await getChecked(url);

  final List<dynamic> data = jsonDecode(response.body);

  return data.map((item) {
    return Notice.fromJson(item);
  }).toList();
}
