
import 'api_client.dart';

Future<void> main() async {
  final urls = [
    'https://dummyjson.com/http/400',
    'https://dummyjson.com/http/401',
    'https://dummyjson.com/http/404',
    'https://dummyjson.com/http/500',
  ];

  for (final url in urls) {
    try {
      final response = await getChecked(Uri.parse(url));

      print('Success: ${response.statusCode}');
    } on ApiException catch (e) {
      print('Status Code: ${e.statusCode}');
      print('Message: ${e.message}');
      print('-------------------------');
    }
  }
}
    