import 'package:hive/hive.dart';

// 1. Tambahkan 'part' untuk file yang akan di-generate
part 'task_model.g.dart';

// 2. Anotasi class dengan @HiveType
@HiveType(typeId: 0) // typeId harus unik untuk setiap model
class Task extends HiveObject { // 'extends HiveObject' itu penting!
  
  // 3. Anotasi field dengan @HiveField
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isDone;

  Task({required this.title, this.isDone = false});
}