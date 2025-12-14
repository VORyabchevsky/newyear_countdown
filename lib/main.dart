import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Новый Год',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CountdownScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  late Timer _timer;
  Duration _duration = const Duration();
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      final nextYear = now.year + 1;
      final newYear = DateTime(nextYear, 1, 1);
      setState(() {
        _duration = newYear.difference(now);
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays <= 0 &&
        duration.inHours <= 0 &&
        duration.inMinutes <= 0 &&
        duration.inSeconds <= 0) {
      return "С новым годом!";
    }
    return "${duration.inDays} дней "
        "${duration.inHours.remainder(24).toString().padLeft(2, '0')} ч "
        "${duration.inMinutes.remainder(60).toString().padLeft(2, '0')} мин "
        "${duration.inSeconds.remainder(60).toString().padLeft(2, '0')} сек";
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isNewYear =
        _duration.inDays <= 0 &&
        _duration.inHours <= 0 &&
        _duration.inMinutes <= 0 &&
        _duration.inSeconds <= 0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image:
                _selectedImageBytes != null
                    ? MemoryImage(_selectedImageBytes!)
                    : AssetImage('assets/background.png') as ImageProvider,
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.5),
              BlendMode.lighten,
            ),
          ),
        ),
        child: Center(
          // <-- Добавлено для гарантированного центрирования
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                margin: EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: Colors.white70,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isNewYear) ...[
                      Text(
                        "До нового года осталось:",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                    ],
                    Text(
                      _formatDuration(_duration),
                      style: TextStyle(
                        fontSize: isNewYear ? 32 : 24,
                        fontWeight:
                            isNewYear ? FontWeight.bold : FontWeight.w500,
                        color: isNewYear ? Colors.red : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (!isNewYear) ...[
                SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: Icon(Icons.image),
                  label: Text("Сменить фон"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white70,
                    foregroundColor: Colors.black87,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
