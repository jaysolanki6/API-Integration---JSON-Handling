
import 'package:http/http.dart' as http;

Future<void> fetchAndPrintProducts() async {
  final response = await http.get(
    Uri.parse('https://dummyjson.com/products?limit=10'),
  );

  print('Status Code: ${response.statusCode}');
  print('Body Length: ${response.body.length}');
  print('First 150 Characters:');
  print(response.body.substring(
    0,
    response.body.length > 150 ? 150 : response.body.length,
  ));
}
