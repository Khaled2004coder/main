import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// ملاحظة: تأكد أن المسارات (imports) صحيحة في مشروعك
import '../controllers/task_controller.dart';
import '../controllers/category_controller.dart';
import '../widgets/task_item.dart';
import '../widgets/category_chip.dart';
import 'add_task_screen.dart';
import 'categories_screen.dart';

// تعريف كلاس Task (يجب أن يكون مطابقاً لما هو موجود في الـ Controller)
// إذا كان لديك ملف موديل، قم باستيراده بدلاً من كتابته هنا
class Task {
  final String id;
  final String title;
  final String? categoryId;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.categoryId,
    this.isCompleted = false,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskController taskController = Get.find();
  final CategoryController categoryController = Get.find();
  final TextEditingController searchController = TextEditingController();
  bool showSearch = false;

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: showSearch ? _buildSearchField() : const Text('المهام'),
      actions: [
        if (!showSearch) ...[
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                showSearch = true;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: () => Get.to(() => const CategoriesScreen()),
          ),
        ] else ...[
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() {
                showSearch = false;
                searchController.clear();
              });
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'ابحث عن مهام...',
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildStatsCard(),
        _buildCategoryChips(),
        _buildStatusTabs(),
        Expanded(child: _buildTasksList()),
      ],
    );
  }

  Widget _buildStatsCard() {
    return GetBuilder<TaskController>(
      builder: (controller) {
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue[100]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('الكل', '${controller.totalTasks}', Icons.list, Colors.blue),
              _buildStatItem('المكتملة', '${controller.completedCount}', Icons.check_circle, Colors.green),
              _buildStatItem('المعلقة', '${controller.pendingCount}', Icons.schedule, Colors.orange),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return GetBuilder<CategoryController>(
      builder: (categoryCtrl) {
        return GetBuilder<TaskController>(
          builder: (taskCtrl) {
            final categories = categoryCtrl.categories;
            return SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  CategoryChip(
                    category: null,
                    isSelected: taskCtrl.selectedCategoryId == null,
                    taskCount: taskCtrl.totalTasks,
                    onTap: () => taskCtrl.filterByCategory(null),
                  ),
                  ...categories.map((category) {
                    final tasksInCategory = taskCtrl.tasks
                        .where((task) => task.categoryId == category.id)
                        .length;
                    return CategoryChip(
                      category: category,
                      isSelected: taskCtrl.selectedCategoryId == category.id,
                      taskCount: tasksInCategory,
                      onTap: () => taskCtrl.filterByCategory(category.id),
                    );
                  }).toList(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusTabs() {
    return GetBuilder<TaskController>(
      builder: (controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _buildStatusTab('الكل', 0, controller),
              _buildStatusTab('المكتملة', 1, controller),
              _buildStatusTab('المعلقة', 2, controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusTab(String title, int index, TaskController controller) {
    final isSelected = controller.selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => controller.changeTab(index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? Colors.blue : Colors.grey[300]!),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTasksList() {
    return GetBuilder<TaskController>(
      builder: (controller) {
        List<dynamic> tasks; // استخدمنا dynamic ليتوافق مع النوع القادم من الكنترولر

        if (searchController.text.isNotEmpty) {
          tasks = controller.searchTasks(searchController.text);
        } else {
          switch (controller.selectedTab) {
            case 1: tasks = controller.completedTasks; break;
            case 2: tasks = controller.pendingTasks; break;
            default: tasks = controller.filteredTasks;
          }
        }

        if (tasks.isEmpty) return _buildEmptyState();

        return RefreshIndicator(
          onRefresh: () async => controller.update(),
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              final category = categoryController.getCategoryById(task.categoryId);

              return TaskItem(
                task: task,
                category: category,
                onToggle: () => controller.toggleTaskCompletion(task.id),
                onEdit: () => _editTask(task),
                onDelete: () => _confirmDeleteTask(task),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            searchController.text.isNotEmpty ? Icons.search_off : Icons.list_outlined,
            size: 80, color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          const Text('لا توجد مهام حالياً', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () => Get.to(() => const AddTaskScreen()),
      child: const Icon(Icons.add),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(icon: const Icon(Icons.home), onPressed: () {}, color: Colors.blue),
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: () {}),
          IconButton(icon: const Icon(Icons.bar_chart), onPressed: () {}),
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فلترة المهام'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: const Text('جميع المهام'),
                leading: Radio(
                  value: null,
                  groupValue: taskController.selectedCategoryId,
                  onChanged: (value) {
                    taskController.filterByCategory(value);
                    Navigator.pop(context);
                  },
                ),
              ),
              ...categoryController.categories.map((category) {
                return ListTile(
                  title: Text(category.name),
                  leading: Radio(
                    value: category.id,
                    groupValue: taskController.selectedCategoryId,
                    onChanged: (value) {
                      taskController.filterByCategory(value);
                      Navigator.pop(context);
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  void _editTask(dynamic task) {
    Get.to(() => AddTaskScreen(task: task));
  }

  void _confirmDeleteTask(dynamic task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: Text('هل أنت متأكد من حذف "${task.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              taskController.deleteTask(task.id);
              Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}