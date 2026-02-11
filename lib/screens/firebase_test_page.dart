import 'package:flutter/material.dart';
import 'package:latihan/services/firebase_database_service.dart';

/// Test Page untuk verifikasi Firebase connection
class FirebaseTestPage extends StatefulWidget {
  const FirebaseTestPage({super.key});

  @override
  State<FirebaseTestPage> createState() => _FirebaseTestPageState();
}

class _FirebaseTestPageState extends State<FirebaseTestPage> {
  late FirebaseDatabaseService _dbService;
  bool _testing = false;
  String _testLog = 'Siap untuk test...\n';
  bool? _connectionStatus;

  @override
  void initState() {
    super.initState();
    _dbService = FirebaseDatabaseService();
  }

  void _addLog(String message) {
    setState(() {
      _testLog += '${DateTime.now().toString().split('.')[0]} - $message\n';
    });
  }

  Future<void> _testWrite() async {
    setState(() => _testing = true);
    _addLog('⏳ Testing WRITE to Firebase...');

    try {
      await _dbService.tambahBuku(
        idBuku: 'TEST_${DateTime.now().millisecondsSinceEpoch}',
        judul: 'Test Book',
        pengarang: 'Test Author',
        penerbit: 'Test Publisher',
        kategori: 'Test',
        stok: 1,
      );
      _addLog('✅ WRITE SUCCESS - Data berhasil disimpan ke Firebase');
      setState(() => _connectionStatus = true);
    } catch (e) {
      _addLog('❌ WRITE FAILED - Error: $e');
      setState(() => _connectionStatus = false);
    } finally {
      setState(() => _testing = false);
    }
  }

  Future<void> _testRead() async {
    setState(() => _testing = true);
    _addLog('⏳ Testing READ from Firebase...');

    try {
      final books = await _dbService.semuaBuku();
      _addLog('✅ READ SUCCESS - Berhasil baca ${books.length} data buku');
      if (books.isNotEmpty) {
        _addLog('📚 Sample data: ${books.first['judul']}');
      }
      setState(() => _connectionStatus = true);
    } catch (e) {
      _addLog('❌ READ FAILED - Error: $e');
      setState(() => _connectionStatus = false);
    } finally {
      setState(() => _testing = false);
    }
  }

  Future<void> _testStream() async {
    _addLog('⏳ Testing STREAM (Real-time) from Firebase...');

    try {
      _dbService.bukuStream().first.then((books) {
        _addLog('✅ STREAM SUCCESS - Real-time connection working!');
        _addLog('📊 Sedang mendengarkan ${books.length} buku real-time');
        setState(() => _connectionStatus = true);
      });
    } catch (e) {
      _addLog('❌ STREAM FAILED - Error: $e');
      setState(() => _connectionStatus = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Connection Test'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _connectionStatus == null
                    ? Colors.grey.shade100
                    : _connectionStatus!
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                border: Border.all(
                  color: _connectionStatus == null
                      ? Colors.grey
                      : _connectionStatus!
                          ? Colors.green
                          : Colors.red,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _connectionStatus == null
                        ? Icons.cloud_queue
                        : _connectionStatus!
                            ? Icons.cloud_done
                            : Icons.cloud_off,
                    size: 32,
                    color: _connectionStatus == null
                        ? Colors.grey
                        : _connectionStatus!
                            ? Colors.green
                            : Colors.red,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _connectionStatus == null
                              ? 'Belum di-test'
                              : _connectionStatus!
                                  ? 'Firebase Connected ✅'
                                  : 'Firebase Disconnected ❌',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _connectionStatus == null
                              ? 'Klik tombol di bawah untuk test koneksi'
                              : _connectionStatus!
                                  ? 'Aplikasi terhubung dengan Firebase'
                                  : 'Ada error, periksa logs',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Test Buttons
            const Text(
              'Test Operations',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _testing ? null : _testWrite,
                  icon: const Icon(Icons.save),
                  label: const Text('Test WRITE'),
                ),
                ElevatedButton.icon(
                  onPressed: _testing ? null : _testRead,
                  icon: const Icon(Icons.download),
                  label: const Text('Test READ'),
                ),
                ElevatedButton.icon(
                  onPressed: _testing ? null : _testStream,
                  icon: const Icon(Icons.sync),
                  label: const Text('Test STREAM'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Logs
            const Text(
              'Test Log',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _testLog,
                style: const TextStyle(
                  color: Colors.green,
                  fontFamily: 'Courier',
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ℹ️ Info',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Test WRITE: Menambah data buku ke Firebase\n'
                    '• Test READ: Membaca semua data buku dari Firebase\n'
                    '• Test STREAM: Mendengarkan perubahan real-time',
                    style: TextStyle(fontSize: 12),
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
