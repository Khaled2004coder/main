import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  String? description;
  
  @HiveField(3)
  bool isCompleted;
  
  @HiveField(4)
  DateTime createdAt;
  
  @HiveField(5)
  DateTime? dueDate;
  
  @HiveField(6)
  String? categoryId;
  
  @HiveField(7)
  int priority; // 0 = منخفض, 1 = متوسط, 2 = عالي

  Task({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.categoryId,
    this.priority = 1,
  });

  // دالة مساعدة للحصول على أولوية النص
  String get priorityText {
    switch (priority) {
      case 0:
        return 'منخفض';
      case 2:
        return 'عالي';
      default:
        return 'متوسط';
    }
  }

  // دالة مساعدة للحصول على لون الأولوية
  int get priorityColor {
    switch (priority) {
      case 0:
        return 0xFF4CAF50; // أخضر
      case 2:
        return 0xFFF44336; // أحمر
      default:
        return 0xFFFF9800; // برتقالي
    }
  }

  // تحويل التاريخ إلى نص
  String get formattedDate {
    if (dueDate == null) return 'بدون تاريخ';
    
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    
    if (dueDate!.year == now.year && 
        dueDate!.month == now.month && 
        dueDate!.day == now.day) {
      return 'اليوم';
    } else if (dueDate!.year == tomorrow.year && 
               dueDate!.month == tomorrow.month && 
               dueDate!.day == tomorrow.day) {
      return 'غداً';
    } else if (dueDate!.year == yesterday.year && 
               dueDate!.month == yesterday.month && 
               dueDate!.day == yesterday.day) {
      return 'أمس';
    } else {
      return '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}';
    }
  }

  // التحقق إذا كانت المهمة متأخرة
  bool get isOverdue {
    if (dueDate == null) return false;
    return !isCompleted && dueDate!.isBefore(DateTime.now());
  }
}