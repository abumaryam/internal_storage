import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      home: const SettingsPage(),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = false; // Nilai default di UI
  bool _isLoading = true; // Status loading untuk mengambil data awal

  // Definisikan kunci sebagai konstanta agar tidak salah ketik
  static const String _kThemeKey = 'isDarkMode';

  @override
  void initState() {
    super.initState();
    // Panggil method _loadPreference saat widget pertama kali dibuat
    _loadPreference();
  }

  // --- Method untuk MEMBACA data ---
  Future<void> _loadPreference() async {
    setState(() {
      _isLoading = true; // Mulai loading
    });

    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Baca data. Jika null (belum ada), default ke false
      _isDarkMode = prefs.getBool(_kThemeKey) ?? false;
      _isLoading = false; // Selesai loading
    });
  }

  // --- Method untuk MENYIMPAN data ---
  Future<void> _savePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThemeKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Tema'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator()) // Tampilkan loading
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Mode Gelap',
                    style: TextStyle(fontSize: 18),
                  ),
                  Switch(
                    value: _isDarkMode,
                    onChanged: (newValue) {
                      setState(() {
                        // 1. Update state UI secara instan
                        _isDarkMode = newValue;
                      });

                      // 2. Simpan perubahan ke storage (async)
                      _savePreference(newValue);
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
