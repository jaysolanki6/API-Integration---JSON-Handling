
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException({
    this.statusCode,
    required this.message,
  });

  @override
  String toString() => message;
}

Future<http.Response> getChecked(Uri uri) async {
  try {
    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 3));

    if (response.statusCode == 200) {
      return response;
    }

    final message = switch (response.statusCode) {
      400 => 'Bad request. Please check your request.',
      401 => 'Unauthorized. Please check your login details.',
      404 => 'Requested resource was not found.',
      500 => 'Server error. Please try again later.',
      _ => 'Request failed with status code ${response.statusCode}.',
    };

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
    );
  } on TimeoutException {
    throw ApiException(
      message: 'Request timed out. Please try again.',
    );
  } on SocketException {
    throw ApiException(
      message: 'Unable to connect to the server. Please check your internet connection or server address.',
    );
  } on http.ClientException {
    throw ApiException(
      message: 'Unable to connect to the server. Please check your internet connection or server address.',
    );
  }
}
