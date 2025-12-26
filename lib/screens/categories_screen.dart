import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart'; // أضف هذا السطر
import 'package:uuid/uuid.dart';
import '../controllers/category_controller.dart';
import '../models/category.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final CategoryController controller = Get.find();
  final Uuid uuid = const Uuid();
  
  final TextEditingController nameController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  
  List<String> colors = [
    '#4285F4', // أزرق
    '#34A853', // أخضر
    '#FBBC05', // أصفر
    '#EA4335', // أحمر
    '#673AB7', // بنفسجي
    '#FF5722', // برتقالي
    '#009688', // تركواز
    '#795548', // بني
    '#607D8B', // أزرق رمادي
    '#9C27B0', // بنفسجي فاتح
  ];

  @override
  void initState() {
    super.initState();
    searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    colorController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = controller.searchCategories(searchController.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الفئات'),
      ),
      body: Column(
        children: [
          // حقل البحث
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'بحث عن فئة',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => searchController.clear(),
                      )
                    : null,
              ),
            ),
          ),
          
          // قائمة الفئات
          Expanded(
            child: categories.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _buildCategoryCard(category);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryCard(Category category) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(category.colorValue),
          child: const Icon(Icons.category, color: Colors.white),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'تم الإنشاء: ${DateFormat('yyyy-MM-dd').format(category.createdAt)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditCategoryDialog(category),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDeleteCategory(category),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            searchController.text.isNotEmpty 
                ? Icons.search_off 
                : Icons.category_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            searchController.text.isNotEmpty
                ? 'لا توجد نتائج بحث'
                : 'لا توجد فئات',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _showAddCategoryDialog,
            child: const Text('إضافة فئة جديدة'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    nameController.clear();
    colorController.text = colors[0];
    
    showDialog(
      context: context,
      builder: (context) => _buildCategoryDialog(false),
    );
  }

  void _showEditCategoryDialog(Category category) {
    nameController.text = category.name;
    colorController.text = category.color;
    
    showDialog(
      context: context,
      builder: (context) => _buildCategoryDialog(true, category: category),
    );
  }

  AlertDialog _buildCategoryDialog(bool isEditing, {Category? category}) {
    return AlertDialog(
      title: Text(isEditing ? 'تعديل الفئة' : 'إضافة فئة جديدة'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الفئة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('اختر اللون:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: colors.map((color) {
                return GestureDetector(
                  onTap: () {
                    colorController.text = color;
                    setState(() {});
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(int.parse(color.replaceAll('#', '0xFF'))),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorController.text == color 
                            ? Colors.black 
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            _saveCategory(isEditing, category);
            Navigator.pop(context);
          },
          child: Text(isEditing ? 'حفظ' : 'إضافة'),
        ),
      ],
    );
  }

  void _saveCategory(bool isEditing, Category? category) {
    if (nameController.text.isEmpty) {
      Get.snackbar('خطأ', 'الرجاء إدخال اسم الفئة');
      return;
    }

    final newCategory = Category(
      id: isEditing ? category!.id : uuid.v4(),
      name: nameController.text,
      color: colorController.text,
      createdAt: isEditing ? category!.createdAt : DateTime.now(),
    );

    if (isEditing) {
      controller.updateCategory(newCategory);
    } else {
      controller.addCategory(newCategory);
    }

    Get.snackbar(
      'نجاح',
      isEditing ? 'تم تعديل الفئة بنجاح' : 'تم إضافة الفئة بنجاح',
    );
  }

  void _confirmDeleteCategory(Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الفئة'),
        content: Text('هل أنت متأكد من حذف فئة "${category.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteCategory(category.id);
              Navigator.pop(context);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}