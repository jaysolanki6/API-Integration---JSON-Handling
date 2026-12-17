
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<http.Response> postNotice(String title, String message) {
  return http.post(
    Uri.parse('https://jsonplaceholder.typicode.com/posts'),
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode({
      'title': title,
      'body': message,
      'userId': 1,
    }),
  );
}
