import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';

class CategoryController extends GetxController {
  late Box<Category> categoryBox;
  final Uuid uuid = const Uuid();
  
  @override
  void onInit() {
    super.onInit();
    categoryBox = Hive.box<Category>('categories');
    _initializeDefaultCategories();
  }

  List<Category> get categories => categoryBox.values.toList();

  void _initializeDefaultCategories() {
    if (categories.isEmpty) {
      final defaultCategories = [
        Category(
          id: uuid.v4(),
          name: 'العمل',
          color: '#4285F4', // أزرق
          createdAt: DateTime.now(),
        ),
        Category(
          id: uuid.v4(),
          name: 'الدراسة',
          color: '#34A853', // أخضر
          createdAt: DateTime.now(),
        ),
        Category(
          id: uuid.v4(),
          name: 'شخصي',
          color: '#FBBC05', // أصفر
          createdAt: DateTime.now(),
        ),
        Category(
          id: uuid.v4(),
          name: 'تسوق',
          color: '#EA4335', // أحمر
          createdAt: DateTime.now(),
        ),
      ];
      
      for (var category in defaultCategories) {
        addCategory(category);
      }
    }
  }

  void addCategory(Category category) {
    categoryBox.add(category);
    update();
  }

  void updateCategory(Category category) {
    final index = categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      categoryBox.putAt(index, category);
      update();
    }
  }

  void deleteCategory(String categoryId) {
    final index = categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      categoryBox.deleteAt(index);
      update();
    }
  }

  Category? getCategoryById(String? id) {
    if (id == null) return null;
    return categories.firstWhereOrNull((c) => c.id == id);
  }

  List<Category> searchCategories(String query) {
    if (query.isEmpty) return categories;
    return categories.where((category) =>
        category.name.toLowerCase().contains(query.toLowerCase())).toList();
  }

  // الحصول على لون الفئة
  String getCategoryColor(String? categoryId) {
    if (categoryId == null) return '#9E9E9E'; // رمادي
    final category = getCategoryById(categoryId);
    return category?.color ?? '#9E9E9E';
  }

  // الحصول على اسم الفئة
  String getCategoryName(String? categoryId) {
    if (categoryId == null) return 'بدون فئة';
    final category = getCategoryById(categoryId);
    return category?.name ?? 'غير معروف';
  }
} 