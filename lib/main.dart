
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
      home: const StudyPlannerScreen(),
    );
  }
}

// STATIC: Study planner screen
class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() =>
      _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {

  // LOGIC: Store all study goals
  List<Map<String, dynamic>> goals = [
    {
      'subject': 'Mathematics',
      'hours': 3,
      'done': false,
    },
    {
      'subject': 'Mobile App Development',
      'hours': 4,
      'done': false,
    },
    {
      'subject': 'Computer Networking',
      'hours': 2,
      'done': false,
    },
  ];

  // LOGIC: Calculate total study hours
  int get totalHours {
    return goals.fold(
      0,
      (sum, goal) => sum + (goal['hours'] as int),
    );
  }

  // LOGIC: Count completed goals
  int get completedGoals {
    return goals.where((goal) => goal['done'] == true).length;
  }

  // LOGIC: Count remaining goals
  int get remainingGoals {
    return goals.length - completedGoals;
  }

  // LOGIC: Add a new sample goal
  void addGoal() {
    setState(() {
      goals.add({
        'subject': 'Database Systems',
        'hours': 2,
        'done': false,
      });
    });
  }

  // LOGIC: Change goal completion status
  void toggleGoal(int index, bool value) {
    setState(() {
      goals[index]['done'] = value;
    });
  }

  // LOGIC: Delete a study goal
  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      // CONNECTION: Main screen content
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

            // CONNECTION: Display statistics cards
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Hours',
                    value: '$totalHours',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    title: 'Completed',
                    value: '$completedGoals',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    title: 'Remaining',
                    value: '$remainingGoals',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // CONNECTION: Display study goals
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text(
                        'No study goals yet. Add a new goal!',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];

                        return Card(
                          child: CheckboxListTile(
                            title: Text(
                              goal['subject'],
                              style: TextStyle(
                                decoration: goal['done']
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              '${goal['hours']} study hours',
                            ),
                            value: goal['done'],
                            onChanged: (value) {
                              toggleGoal(index, value!);
                            },
                            secondary: TextButton(
                              onPressed: () {
                                deleteGoal(index);
                              },
                              child: const Text('Delete'),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // CONNECTION: Add a new sample goal
      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Reusable statistics card
class StatCard extends StatelessWidget {
  final String title;
  final String value;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
