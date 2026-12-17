
import 'package:flutter/material.dart';
import 'api_fact_sheet.dart' show apiCalls, statusMeaning;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Request Log',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ApiRequestLog(),
    );
  }
}

class ApiRequestLog extends StatelessWidget {
  const ApiRequestLog({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Request Log'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: apiCalls.length,
        itemBuilder: (context, index) {
          final api = apiCalls[index];

          final method = api['method'];
          final url = api['url'];
          final code = api['statusCode'];

          final meaning = statusMeaning(code);

          final chipColor = code >= 200 && code < 300
              ? Colors.green
              : code >= 400 && code < 500
                  ? Colors.orange
                  : Colors.grey;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        method,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(
                          '$code - $meaning',
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: chipColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Request URL:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    url,
                    style: const TextStyle(
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
