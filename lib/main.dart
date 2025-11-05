import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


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
      home: const SimpleLoginPage(),
    );
  }
}


class SimpleLoginPage extends StatefulWidget {
  const SimpleLoginPage({super.key});
  @override
  State<SimpleLoginPage> createState() => _SimpleLoginPageState();
}

class _SimpleLoginPageState extends State<SimpleLoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // Buat instance storage
  final _storage = const FlutterSecureStorage();
  
  // Kunci untuk menyimpan data
  final String _kUsernameKey = 'saved_username';
  final String _kPasswordKey = 'saved_password'; // Sebaiknya simpan token, bukan password
  
  String _status = 'Silakan masukkan data login';

  @override
  void initState() {
    super.initState();
    _loadCredentials(); // Coba baca data saat halaman dibuka
  }

  // --- Method untuk MEMBACA data ---
  Future<void> _loadCredentials() async {
    try {
      // Baca data untuk kedua key
      final String? username = await _storage.read(key: _kUsernameKey);
      final String? password = await _storage.read(key: _kPasswordKey);

      if (username != null && password != null) {
        setState(() {
          _usernameController.text = username;
          _passwordController.text = password;
          _status = 'Data login berhasil dimuat dari Secure Storage!';
        });
      } else {
        setState(() {
          _status = 'Tidak ada data tersimpan.';
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error membaca data: $e';
      });
    }
  }

  // --- Method untuk MENYIMPAN data ---
  Future<void> _saveCredentials() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan Password tidak boleh kosong!')),
      );
      return;
    }
    
    try {
      // Tulis data
      await _storage.write(key: _kUsernameKey, value: _usernameController.text);
      await _storage.write(key: _kPasswordKey, value: _passwordController.text);
      
      setState(() {
        _status = 'Data login berhasil disimpan dengan aman!';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data Disimpan!')),
      );
    } catch (e) {
      setState(() {
        _status = 'Error menyimpan data: $e';
      });
    }
  }
  
  // --- Method untuk MENGHAPUS data ---
  Future<void> _deleteCredentials() async {
    try {
      // Hapus data
      await _storage.delete(key: _kUsernameKey);
      await _storage.delete(key: _kPasswordKey);
      
      // Bisa juga pakai: await _storage.deleteAll();
      
      setState(() {
        _usernameController.clear();
        _passwordController.clear();
        _status = 'Data berhasil dihapus.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data Dihapus!')),
      );
    } catch (e) {
      setState(() {
        _status = 'Error menghapus data: $e';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Storage Login'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_status), // Tampilkan status
            const SizedBox(height: 20),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true, // Sembunyikan password
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _saveCredentials,
                  child: const Text('Simpan'),
                ),
                ElevatedButton(
                  onPressed: _deleteCredentials,
                  child: Text('Hapus Data'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
            TextButton(
              onPressed: _loadCredentials,
              child: const Text('Muat Ulang Data (Refresh)'),
            )
          ],
        ),
      ),
    );
  }
}

