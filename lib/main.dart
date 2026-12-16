
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// STATIC: Main application widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Study Planner',

      // STATIC: Home screen
      home: const StudyPlannerScreen(),
    );
  }
}

// STATIC: Study planner screen
class StudyPlannerScreen extends StatelessWidget {
  const StudyPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      // STATIC: Main screen content
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Study Goals',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // STATIC: First goal card
            const Card(
              child: ListTile(
                leading: Icon(Icons.book, color: Colors.blue),
                title: Text('Mathematics'),
                subtitle: Text('3 study hours'),
              ),
            ),

            // STATIC: Second goal card
            const Card(
              child: ListTile(
                leading: Icon(Icons.computer, color: Colors.green),
                title: Text('Mobile App Development'),
                subtitle: Text('4 study hours'),
              ),
            ),

            // STATIC: Third goal card
            const Card(
              child: ListTile(
                leading: Icon(Icons.network_check, color: Colors.orange),
                title: Text('Computer Networking'),
                subtitle: Text('2 study hours'),
              ),
            ),
          ],
        ),
      ),

      // STATIC: Floating action button
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
