import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DashboardPage extends StatefulWidget {
  final String token; // The token we got from login
  const DashboardPage({super.key, required this.token});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Logic to get exams from Laravel
  Future<List<dynamic>> fetchExams() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/api/exams'),
      headers: {'Authorization': 'Bearer ${widget.token}'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load exams');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Student Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E3A8A), // Figma Blue
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchExams(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else {
            final exams = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exams.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: const Icon(
                      Icons.assignment,
                      color: Color(0xFF1E3A8A),
                    ),
                    title: Text(
                      exams[index]['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Course: ${exams[index]['course_id']} | Duration: ${exams[index]['duration']} mins",
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        // This will start the actual exam later
                      },
                      child: const Text("Start"),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
