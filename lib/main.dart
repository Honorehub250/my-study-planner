
import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      home: const StudyPlannerScreen(),
    );
  }
}

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() =>
      _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  List<Map<String, dynamic>> goals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  // Load saved goals and add default courses if storage is empty.
  Future<void> loadGoals() async {
    List<Map<String, dynamic>> savedGoals =
        await DatabaseHelper.instance.getGoals();

    if (savedGoals.isEmpty) {
      final defaultGoals = [
        {
          'subject': 'Mathematics',
          'hours': 3,
          'done': 0,
        },
        {
          'subject': 'Mobile App Development',
          'hours': 4,
          'done': 0,
        },
        {
          'subject': 'Computer Networking',
          'hours': 2,
          'done': 0,
        },
      ];

      for (final goal in defaultGoals) {
        final id =
            await DatabaseHelper.instance.insertGoal(goal);

        savedGoals.add({
          ...goal,
          'id': id,
        });
      }
    }

    if (!mounted) return;

    setState(() {
      goals = savedGoals;
      isLoading = false;
    });
  }

  // Calculate total study hours.
  int get totalHours {
    return goals.fold<int>(
      0,
      (sum, goal) => sum + (goal['hours'] as int),
    );
  }

  // Count completed courses.
  int get completedGoals {
    return goals.where((goal) => goal['done'] == 1).length;
  }

  // Count remaining courses.
  int get remainingGoals {
    return goals.length - completedGoals;
  }

  // Open the screen for adding a new course.
  Future<void> addGoal() async {
    final newGoal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    if (newGoal == null) return;

    final id =
        await DatabaseHelper.instance.insertGoal(newGoal);

    if (!mounted) return;

    setState(() {
      goals.add({
        ...newGoal,
        'id': id,
      });
    });
  }

  // Change completion status and save it.
  Future<void> toggleGoal(int index) async {
    final goal = goals[index];
    final newStatus = goal['done'] == 1 ? 0 : 1;

    await DatabaseHelper.instance.updateGoal(
      goal['id'],
      {'done': newStatus},
    );

    if (!mounted) return;

    setState(() {
      goals[index]['done'] = newStatus;
    });
  }

  // Delete a course from storage and the screen.
  Future<void> deleteGoal(int id) async {
    await DatabaseHelper.instance.deleteGoal(id);

    if (!mounted) return;

    setState(() {
      goals.removeWhere((goal) => goal['id'] == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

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

            const SizedBox(height: 16),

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

            const SizedBox(height: 20),

            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (goals.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'No study goals yet. Add a new goal!',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: goals.length,
                  itemBuilder: (context, index) {
                    final goal = goals[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),

                      child: CheckboxListTile(
                        value: goal['done'] == 1,
                        onChanged: (value) {
                          toggleGoal(index);
                        },

                        title: Text(
                          goal['subject'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: goal['done'] == 1
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),

                        subtitle: Text(
                          '${goal['hours']} study hours',
                        ),

                        secondary: TextButton(
                          onPressed: () {
                            deleteGoal(goal['id']);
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

      floatingActionButton: FloatingActionButton(
        onPressed: addGoal,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Reusable statistics card.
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
        padding: const EdgeInsets.all(12),

        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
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

// Screen for adding a new course.
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController subjectController =
      TextEditingController();

  final TextEditingController hoursController =
      TextEditingController();

  // Check the input before saving a new course.
  void saveGoal() {
    final subject = subjectController.text.trim();
    final hours = int.tryParse(hoursController.text.trim());

    if (subject.isEmpty || hours == null || hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a subject and valid study hours.',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      {
        'subject': subject,
        'hours': hours,
        'done': 0,
      },
    );
  }

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Study Goal'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Study Hours',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveGoal,
                child: const Text('Save Goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
