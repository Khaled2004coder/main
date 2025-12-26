import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/category.dart';

class HiveHelper {
  static Future<void> init() async {
    // Initialize Hive with Flutter
    await Hive.initFlutter();
    
    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }
    
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CategoryAdapter());
    }
    
    // Open boxes
    await _openBoxes();
  }

  static Future<void> _openBoxes() async {
    try {
      // Try to open boxes with type
      await Hive.openBox<Task>('tasks');
    } catch (e) {
      // If fails, clear and reopen
      print('Error opening tasks box: $e');
      await Hive.deleteBoxFromDisk('tasks');
      await Hive.openBox<Task>('tasks');
    }

    try {
      await Hive.openBox<Category>('categories');
    } catch (e) {
      print('Error opening categories box: $e');
      await Hive.deleteBoxFromDisk('categories');
      await Hive.openBox<Category>('categories');
    }
  }

  static Future<void> clearAll() async {
    await Hive.box<Task>('tasks').clear();
    await Hive.box<Category>('categories').clear();
  }

  static Future<void> close() async {
    await Hive.close();
  }

  // Backup data (optional)
  static Future<void> backupData() async {
    final taskBox = Hive.box<Task>('tasks');
    final categoryBox = Hive.box<Category>('categories');
    
    // يمكن هنا حفظ البيانات في ملف أو سحابة
    print('Tasks: ${taskBox.length} items');
    print('Categories: ${categoryBox.length} items');
  }
}