import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class MoodStorage {
  static const String _moodEntriesKey = 'mood_entries';
  static const String _dailyGoalKey = 'daily_goal';
  static const String _firstTimeKey = 'first_time';

  static Future<List<MoodEntry>> getMoodEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final entriesJson = prefs.getStringList(_moodEntriesKey) ?? [];
    
    return entriesJson
        .map((json) => MoodEntry.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static Future<void> saveMoodEntry(MoodEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = await getMoodEntries();
    
    // Remove existing entry with same ID if it exists
    entries.removeWhere((e) => e.id == entry.id);
    
    // Add new entry
    entries.add(entry);
    
    // Save back to storage
    final entriesJson = entries
        .map((entry) => jsonEncode(entry.toJson()))
        .toList();
    
    await prefs.setStringList(_moodEntriesKey, entriesJson);
  }

  static Future<void> deleteMoodEntry(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = await getMoodEntries();
    
    entries.removeWhere((entry) => entry.id == id);
    
    final entriesJson = entries
        .map((entry) => jsonEncode(entry.toJson()))
        .toList();
    
    await prefs.setStringList(_moodEntriesKey, entriesJson);
  }

  static Future<bool> getDailyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_dailyGoalKey) ?? false;
  }

  static Future<void> setDailyGoal(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dailyGoalKey, enabled);
  }

  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstTimeKey) ?? true;
  }

  static Future<void> setFirstTimeCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstTimeKey, false);
  }

  static Future<bool> hasEntryToday() async {
    final entries = await getMoodEntries();
    final today = DateTime.now();
    
    return entries.any((entry) {
      final entryDate = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      final todayDate = DateTime(today.year, today.month, today.day);
      return entryDate.isAtSameMomentAs(todayDate);
    });
  }

  static Future<List<MoodEntry>> getEntriesForDate(DateTime date) async {
    final entries = await getMoodEntries();
    
    return entries.where((entry) {
      final entryDate = DateTime(
        entry.timestamp.year,
        entry.timestamp.month,
        entry.timestamp.day,
      );
      final targetDate = DateTime(date.year, date.month, date.day);
      return entryDate.isAtSameMomentAs(targetDate);
    }).toList();
  }
}

