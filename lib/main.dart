import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'dart:async';

class Todo {
  final int? id;
  final String title;
  bool isDone;

  Todo({this.id, required this.title, this.isDone = false});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1,
    );
  }
}

class DatabaseHelper {
  static const _databaseName = "MyTodoDatabase.db";
  static const _databaseVersion = 1;
  static const table = 'todos';
  static const columnId = 'id';
  static const columnTitle = 'title';
  static const columnIsDone = 'isDone';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnTitle TEXT NOT NULL,
        $columnIsDone INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insert(Todo todo) async {
    Database db = await instance.database;
    return await db.insert(table, todo.toMap()..remove('id'));
  }

  Future<List<Todo>> queryAllTodos() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(table);
    return List.generate(maps.length, (i) {
      return Todo.fromMap(maps[i]);
    });
  }

  Future<int> update(Todo todo) async {
    Database db = await instance.database;
    int id = todo.id!;
    return await db
        .update(table, todo.toMap(), where: '$columnId = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    Database db = await instance.database;
    return await db.delete(table, where: '$columnId = ?', whereArgs: [id]);
  }
}

void main() {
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
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Todo> _todos = [];
  bool _isLoading = true;
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshTodoList();
  }

  void _refreshTodoList() async {
    setState(() {
      _isLoading = true;
    });
    final data = await _dbHelper.queryAllTodos();
    setState(() {
      _todos = data;
      _isLoading = false;
    });
  }

  void _addTodo() async {
    if (_textController.text.isEmpty) return;
    final newTodo = Todo(title: _textController.text);
    await _dbHelper.insert(newTodo);
    _textController.clear();
    _refreshTodoList();
    Navigator.of(this.context).pop(); // Tutup dialog
  }

  void _updateTodoStatus(Todo todo) async {
    todo.isDone = !todo.isDone; // Ubah status
    await _dbHelper.update(todo);
    _refreshTodoList();
  }

  void _deleteTodo(int id) async {
    await _dbHelper.delete(id);
    _refreshTodoList();
  }

  // Menampilkan dialog untuk menambah Todo
  void _showForm() {
    _textController.clear();
    showDialog(
      context: this.context, // Use the correct BuildContext from State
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
              child: Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Simpan'),
              onPressed: _addTodo,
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
        title: const Text('Todo List (sqflite)'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _todos.length,
              itemBuilder: (context, index) {
                final todo = _todos[index];
                return CheckboxListTile(
                  title: Text(
                    todo.title,
                    style: TextStyle(
                      decoration: todo.isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  value: todo.isDone,
                  onChanged: (bool? value) {
                    _updateTodoStatus(todo);
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteTodo(todo.id!),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showForm,
        child: const Icon(Icons.add), // Panggil dialog
      ),
    );
  }
}
