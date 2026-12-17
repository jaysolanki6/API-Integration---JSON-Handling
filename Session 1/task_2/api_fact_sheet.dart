
List<Map<String, dynamic>> apiCalls = [
  {
    'method': 'GET',
    'url': 'https://dummyjson.com/products/1',
    'statusCode': 200,
  },
  {
    'method': 'GET',
    'url': 'https://dummyjson.com/products/99999',
    'statusCode': 404,
  },
  {
    'method': 'GET',
    'url': 'https://dummyjson.com/http/401',
    'statusCode': 401,
  },
];

String statusMeaning(int code) {
  switch (code) {
    case 200:
      return 'OK - Success';

    case 401:
      return 'Unauthorized';

    case 404:
      return 'Not Found';

    case 500:
      return 'Internal Server Error';

    default:
      return 'Unknown Status';
  }
}

void main() {
  print('====================================');
  print('           API REQUEST LOG');
  print('====================================');

  for (var api in apiCalls) {
    print('\n------------------------------------');

    print('Method      : ${api['method']}');
    print('URL         : ${api['url']}');
    print('Status Code : ${api['statusCode']}');
    print('Meaning     : ${statusMeaning(api['statusCode'])}');
  }

  print('\n====================================');
}
