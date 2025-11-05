import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task_model.dart'; // Impor model


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  // Registrasi Adapter
  // Pastikan nama Adapter (TaskAdapter) sesuai dengan yang di-generate
  Hive.registerAdapter(TaskAdapter()); 
  
  // Buka Box
  await Hive.openBox<Task>('tasks'); // Box untuk menyimpan Task

  runApp(const MyApp());
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learn Storage',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TodoListPage(),
    );
  }
}

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
  
}

class _TodoListPageState extends State<TodoListPage> {
  final TextEditingController _textController = TextEditingController();
  
  // Dapatkan referensi ke box yang sudah dibuka
  final Box<Task> _taskBox = Hive.box('tasks');

  // 1. CREATE (Tambah Data)
  void _addTask() {
    if (_textController.text.isEmpty) return;
    
    final newTask = Task(title: _textController.text);
    _taskBox.add(newTask); // Gunakan .add() untuk auto-key
    
    _textController.clear();
    Navigator.of(context).pop(); // Tutup dialog
  }

  // 2. UPDATE (Ubah Status)
  // Karena kita 'extends HiveObject', kita bisa panggil .save()
  void _updateTaskStatus(Task task) {
    task.isDone = !task.isDone;
    task.save(); // Ajaib! Cukup panggil save() pada objectnya.
  }

  // 3. DELETE (Hapus Data)
  // Kita juga bisa panggil .delete()
  void _deleteTask(Task task) {
    task.delete(); // Ajaib! Cukup panggil delete() pada objectnya.
  }

  // Menampilkan dialog untuk menambah Todo
  void _showForm() {
    _textController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Todo Baru'),
          content: TextField(
            controller: _textController,
            decoration: const InputDecoration(hintText: 'Tulis tugas...'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Simpan'),
              onPressed: _addTask,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List (Hive)'),
      ),
      // 4. READ (Membaca Data & Auto-Update UI)
      // Gunakan ValueListenableBuilder untuk "mendengarkan" perubahan di Box
      // UI akan otomatis rebuild saat ada data baru, update, atau delete!
      body: ValueListenableBuilder(
        valueListenable: _taskBox.listenable(),
        builder: (context, Box<Task> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('Tidak ada tugas.'));
          }

          // .values mengembalikan Iterable<Task>
          List<Task> tasks = box.values.toList().cast<Task>();

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return CheckboxListTile(
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                value: task.isDone,
                onChanged: (bool? value) {
                  _updateTaskStatus(task); // Panggil UPDATE
                },
                secondary: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteTask(task), // Panggil DELETE
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: _showForm,
      ),
    );
  }
}
