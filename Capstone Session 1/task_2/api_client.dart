
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

Future<http.Response> getChecked(Uri uri) async {
  try {
    final response = await http.get(uri).timeout(
      const Duration(seconds: 3),
    );

    if (response.statusCode == 200) {
      return response;
    }

    if (response.statusCode == 404) {
      throw ApiException(
        'Not found. Please check the URL.',
        statusCode: 404,
      );
    }

    throw ApiException(
      'Server error. Please try again.',
      statusCode: response.statusCode,
    );
  } on ApiException {
    rethrow;
  } on TimeoutException {
    throw ApiException('Request timed out. Please try again.');
  } on SocketException {
    throw ApiException(
      'No internet connection. Please check your internet.',
    );
  } on http.ClientException {
    throw ApiException(
      'No internet connection. Please check your internet.',
    );
  }
}
