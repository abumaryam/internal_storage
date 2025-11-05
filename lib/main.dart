import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io'; // Untuk File, Directory
import 'package:path_provider/path_provider.dart'; // Untuk getApplicationDocumentsDirectory


class FileStorageService {
  Future<File> _getLocalFile(String filename) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = directory.path;
    return File('$path/$filename');
  }

  Future<File> writeData(String data, String filename) async {
    final file = await _getLocalFile(filename);
    return file.writeAsString(data, mode: FileMode.write);
  }

  Future<String> readData(String filename) async {
    try {
      final file = await _getLocalFile(filename);
      if (await file.exists()) {
        return await file.readAsString();
      } else {
        return ''; 
      }
    } catch (e) {
      return '';
    }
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
      home: SimpleNotePage(),
    );
  }
}




class SimpleNotePage extends StatefulWidget {
  const SimpleNotePage({super.key});

  @override
  _SimpleNotePageState createState() => _SimpleNotePageState();
}

class _SimpleNotePageState extends State<SimpleNotePage> {
  final TextEditingController _textController = TextEditingController();
  final FileStorageService _storageService = FileStorageService();
  final String _filename = 'catatan_harian.txt';
  
  String _status = 'Belum ada data';

  @override
  void initState() {
    super.initState();
    _loadData(); // Langsung load data saat halaman dibuka
  }

  void _loadData() async {
    // Baca data dari file
    final data = await _storageService.readData(_filename);
    setState(() {
      _textController.text = data; // Masukkan ke text field
      _status = data.isEmpty ? 'File kosong, silakan tulis.' : 'Data berhasil dimuat.';
    });
  }

  void _saveData() async {
    // Simpan data dari text field ke file
    await _storageService.writeData(_textController.text, _filename);
    setState(() {
      _status = 'Data berhasil disimpan!';
    });
    // Tampilkan snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Catatan disimpan!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catatan (File Storage)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(_status), // Tampilkan status
            SizedBox(height: 10),
            TextField(
              controller: _textController,
              maxLines: 10, // Biar bisa nulis banyak
              decoration: InputDecoration(
                hintText: 'Tulis catatan Anda di sini...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveData, // Panggil fungsi simpan
              child: Text('Simpan Catatan'),
            )
          ],
        ),
      ),
    );
  }
}
