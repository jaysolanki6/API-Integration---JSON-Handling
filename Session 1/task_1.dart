
void main() {
  Map<String, dynamic> apiFactSheet = {
    'request': {
      'method': 'GET',
      'fullUrl': 'https://dummyjson.com/products/1',
      'host': 'dummyjson.com',
      'path': '/products/1',
    },
    'response': {
      'statusCode': 200,
      'contentType': 'application/json',
      'id': 1,
      'title': 'Essence Mascara Lash Princess',
      'price': 9.99,
      'category': 'beauty',
    }
  };

  void printRow(String key, dynamic value) {
    print('${key.padRight(16)} : $value');
  }

  print('========================================');
  print('             API FACT SHEET');
  print('========================================');

  print('\nREQUEST DETAILS');
  print('----------------------------------------');

  apiFactSheet['request'].forEach((key, value) {
    printRow(key, value);
  });

  print('\nRESPONSE DETAILS');
  print('----------------------------------------');

  apiFactSheet['response'].forEach((key, value) {
    printRow(key, value);
  });

  print('========================================');
}
