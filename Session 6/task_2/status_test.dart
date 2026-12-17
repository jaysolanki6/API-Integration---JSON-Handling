import 'package:http/http.dart' as http;

Future<void> main() async {
  final response = await http.get(
    Uri.parse('https://dummyjson.invalid/products'),
  );

  print(response.statusCode);
}