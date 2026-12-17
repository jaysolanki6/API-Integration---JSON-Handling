
import 'product_api.dart';

Future<void> main() async {
  await searchProducts('phone');

  await searchProducts('laptop');

  await searchProducts('phone');
}
