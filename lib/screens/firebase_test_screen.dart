import 'package:flutter/material.dart';
import 'package:latihan/services/firebase_connection_test.dart';

/// Screen untuk testing Firebase Connection
/// Gunakan ini untuk verify bahwa Firebase sudah terhubung dengan baik
class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  bool _testing = false;
  bool? _testResult;
  String _testMessage = '';

  void _runTest() async {
    setState(() {
      _testing = true;
      _testMessage = 'Testing Firebase connection...';
    });

    try {
      final result = await FirebaseConnectionTest.testConnection();
      setState(() {
        _testResult = result;
        _testMessage = result
            ? '✅ Firebase connection SUCCESS!\nAnda sudah siap menggunakan Firebase.'
            : '❌ Firebase connection FAILED\nPeriksa konfigurasi Firebase Anda.';
      });
    } catch (e) {
      setState(() {
        _testResult = false;
        _testMessage = '❌ Error: $e';
      });
    } finally {
      setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Connection Test'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo/Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.cloud_done,
                size: 60,
                color: Colors.blue.shade600,
              ),
            ),
            const SizedBox(height: 32),

            // Title
            const Text(
              'Firebase Connection Test',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              'Klik tombol di bawah untuk mengecek apakah aplikasi sudah terhubung dengan Firebase Realtime Database',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Test Button
            ElevatedButton.icon(
              onPressed: _testing ? null : _runTest,
              icon: _testing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_testing ? 'Testing...' : 'Start Test'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Result Box
            if (_testResult != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _testResult! ? Colors.green.shade50 : Colors.red.shade50,
                  border: Border.all(
                    color: _testResult! ? Colors.green : Colors.red,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _testResult! ? 'Connection Success ✅' : 'Connection Failed ❌',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _testResult! ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _testMessage,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 32),

            // Checklist
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pastikan sudah melakukan:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ChecklistItem(
                    title: 'Download google-services.json dari Firebase Console',
                    hint: 'Letakkan di: android/app/',
                  ),
                  _ChecklistItem(
                    title: 'Download GoogleService-Info.plist dari Firebase Console',
                    hint: 'Letakkan di: ios/Runner/',
                  ),
                  _ChecklistItem(
                    title: 'Setup Firebase Realtime Database Rules',
                    hint: 'Publish rules yang sudah dikonfigurasi',
                  ),
                  _ChecklistItem(
                    title: 'flutter pub get',
                    hint: 'Sudah dijalankan',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final String title;
  final String hint;

  const _ChecklistItem({
    required this.title,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  hint,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
