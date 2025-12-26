import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 1)
class Category extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  String color; // Hex color code مثل #4285F4
  
  @HiveField(3)
  DateTime createdAt;
  
  @HiveField(4)
  String? icon; // اسم الأيقونة (اختياري)

  Category({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
    this.icon,
  });

  // تحويل كود اللون إلى Color
  int get colorValue {
    try {
      return int.parse(color.replaceAll('#', '0xFF'));
    } catch (e) {
      return 0xFF4285F4; // أزرق افتراضي
    }
  }

  // الحصول على الأيقونة
  String get iconName {
    return icon ?? _getDefaultIcon();
  }

  String _getDefaultIcon() {
    switch (name.toLowerCase()) {
      case 'العمل':
        return 'work';
      case 'الدراسة':
        return 'school';
      case 'شخصي':
        return 'person';
      case 'تسوق':
        return 'shopping_cart';
      default:
        return 'category';
    }
  }

  // إحصائيات الفئة (سنتصلها بالكونترولر لاحقاً)
  int taskCount(List tasks) {
    return tasks.where((task) => task.categoryId == id).length;
  }
  
  int completedTaskCount(List tasks) {
    return tasks.where((task) => task.categoryId == id && task.isCompleted).length;
  }
}