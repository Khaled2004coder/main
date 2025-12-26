import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../controllers/task_controller.dart';
import '../controllers/category_controller.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TaskController taskController = Get.find();
  final CategoryController categoryController = Get.find();
  final Uuid uuid = const Uuid();
  
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  
  String? selectedCategoryId;
  int priority = 1;
  DateTime? selectedDate;
  
  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    
    if (isEditing) {
      final task = widget.task!;
      titleController.text = task.title;
      descriptionController.text = task.description ?? '';
      selectedCategoryId = task.categoryId;
      priority = task.priority;
      selectedDate = task.dueDate;
      
      if (selectedDate != null) {
        dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate!);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل المهمة' : 'إضافة مهمة جديدة'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmDelete,
              color: Colors.red,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المهمة *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال العنوان';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // الوصف
            TextFormField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'الوصف (اختياري)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            
            // الفئة
            _buildCategoryDropdown(),
            const SizedBox(height: 16),
            
            // الأولوية
            _buildPrioritySelector(),
            const SizedBox(height: 16),
            
            // التاريخ
            _buildDateSelector(),
            const SizedBox(height: 24),
            
            // زر الحفظ
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return GetBuilder<CategoryController>(
      builder: (controller) {
        final categories = controller.categories;
        
        return InputDecorator(
          decoration: const InputDecoration(
            labelText: 'الفئة',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedCategoryId,
              isExpanded: true,
              hint: const Text('اختر فئة'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('بدون فئة'),
                ),
                ...categories.map((category) {
                  return DropdownMenuItem(
                    value: category.id,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Color(category.colorValue),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(category.name),
                      ],
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) {
                setState(() {
                  selectedCategoryId = value;
                });
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الأولوية',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildPriorityChip('منخفض', 0, Colors.green),
            const SizedBox(width: 8),
            _buildPriorityChip('متوسط', 1, Colors.orange),
            const SizedBox(width: 8),
            _buildPriorityChip('عالي', 2, Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _buildPriorityChip(String label, int value, Color color) {
    return ChoiceChip(
      label: Text(label),
      selected: priority == value,
      selectedColor: color.withOpacity(0.2),
      labelStyle: TextStyle(
        color: priority == value ? color : Colors.grey[700],
      ),
      onSelected: (selected) {
        setState(() {
          priority = value;
        });
      },
    );
  }

  Widget _buildDateSelector() {
    return TextFormField(
      controller: dateController,
      decoration: const InputDecoration(
        labelText: 'تاريخ التسليم (اختياري)',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_today),
        suffixIcon: Icon(Icons.date_range),
      ),
      readOnly: true,
      onTap: () => _selectDate(context),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _saveTask,
        child: Text(
          isEditing ? 'حفظ التعديلات' : 'إضافة المهمة',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  void _saveTask() {
    if (titleController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'الرجاء إدخال عنوان المهمة',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final task = Task(
      id: isEditing ? widget.task!.id : uuid.v4(),
      title: titleController.text,
      description: descriptionController.text.isEmpty 
          ? null 
          : descriptionController.text,
      isCompleted: isEditing ? widget.task!.isCompleted : false,
      createdAt: isEditing ? widget.task!.createdAt : DateTime.now(),
      dueDate: selectedDate,
      categoryId: selectedCategoryId,
      priority: priority,
    );

    if (isEditing) {
      taskController.updateTask(task);
    } else {
      taskController.addTask(task);
    }

    Get.back();
    
    Get.snackbar(
      'نجاح',
      isEditing ? 'تم تعديل المهمة بنجاح' : 'تم إضافة المهمة بنجاح',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: const Text('هل أنت متأكد من حذف هذه المهمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              taskController.deleteTask(widget.task!.id);
              Navigator.pop(context);
              Get.back();
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}