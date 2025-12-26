import 'package:get/get.dart';
import 'screens/home_screen.dart';
import 'screens/add_task_screen.dart';
import 'screens/categories_screen.dart';

class Routes {
  static final routes = [
    GetPage(
      name: '/',
      page: () => HomeScreen(),
    ),
    GetPage(
      name: '/add-task',
      page: () => AddTaskScreen(),
    ),
    GetPage(
      name: '/edit-task',
      page: () => AddTaskScreen(task: Get.arguments),
    ),
    GetPage(
      name: '/categories',
      page: () => const CategoriesScreen(),
    ),
  ];
}