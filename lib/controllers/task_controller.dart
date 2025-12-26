import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';

class TaskController extends GetxController {
  late Box<Task> taskBox;
  String? selectedCategoryId;
  int selectedTab = 0; // 0 = الكل, 1 = المكتملة, 2 = المعلقة

  @override
  void onInit() {
    super.onInit();
    taskBox = Hive.box<Task>('tasks');
  }

  List<Task> get tasks => taskBox.values.toList();

  List<Task> get filteredTasks {
    if (selectedCategoryId == null) {
      return tasks;
    }
    return tasks.where((task) => task.categoryId == selectedCategoryId).toList();
  }

  List<Task> get completedTasks =>
      filteredTasks.where((task) => task.isCompleted).toList();

  List<Task> get pendingTasks =>
      filteredTasks.where((task) => !task.isCompleted).toList();

  void addTask(Task task) {
    taskBox.add(task);
    update();
  }

  void updateTask(Task task) {
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      taskBox.putAt(index, task);
      update();
    }
  }

  void deleteTask(String taskId) {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      taskBox.deleteAt(index);
      update();
    }
  }

  void toggleTaskCompletion(String taskId) {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = tasks[index];
      task.isCompleted = !task.isCompleted;
      taskBox.putAt(index, task);
      update();
    }
  }

  void filterByCategory(String? categoryId) {
    selectedCategoryId = categoryId;
    update();
  }

  void clearFilter() {
    selectedCategoryId = null;
    update();
  }

  void changeTab(int index) {
    selectedTab = index;
    update();
  }

  // إحصائيات
  int get totalTasks => tasks.length;
  int get completedCount => tasks.where((t) => t.isCompleted).length;
  int get pendingCount => tasks.where((t) => !t.isCompleted).length;
  
  // البحث
  List<Task> searchTasks(String query) {
    if (query.isEmpty) return filteredTasks;
    return filteredTasks.where((task) =>
        task.title.toLowerCase().contains(query.toLowerCase()) ||
        (task.description?.toLowerCase().contains(query.toLowerCase()) ?? false)).toList();
  }
}