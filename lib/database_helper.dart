
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  static const String goalsKey = 'study_goals';

  Future<List<Map<String, dynamic>>> getGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final savedGoals = prefs.getString(goalsKey);

    if (savedGoals == null) return [];

    final List<dynamic> decodedGoals = jsonDecode(savedGoals);

    return decodedGoals.map((goal) {
      return Map<String, dynamic>.from(goal);
    }).toList();
  }

  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final prefs = await SharedPreferences.getInstance();
    final goals = await getGoals();

    int newId = 1;

    if (goals.isNotEmpty) {
      newId = goals
              .map((goal) => goal['id'] as int)
              .reduce((a, b) => a > b ? a : b) +
          1;
    }

    final newGoal = Map<String, dynamic>.from(goal);
    newGoal['id'] = newId;

    goals.add(newGoal);

    await prefs.setString(goalsKey, jsonEncode(goals));

    return newId;
  }

  Future<int> updateGoal(
    int id,
    Map<String, dynamic> updatedGoal,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final goals = await getGoals();

    final index = goals.indexWhere((goal) => goal['id'] == id);

    if (index == -1) return 0;

    goals[index] = {
      ...goals[index],
      ...updatedGoal,
      'id': id,
    };

    await prefs.setString(goalsKey, jsonEncode(goals));

    return 1;
  }

  Future<int> deleteGoal(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final goals = await getGoals();

    goals.removeWhere((goal) => goal['id'] == id);

    await prefs.setString(goalsKey, jsonEncode(goals));

    return 1;
  }
}
