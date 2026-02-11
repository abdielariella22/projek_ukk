import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

/// Test Firebase Connection
/// Jalankan di main() atau di screen tertentu untuk verify koneksi
class FirebaseConnectionTest {
  static Future<bool> testConnection() async {
    try {
      print('⏳ Testing Firebase connection...');
      
      // Test 1: Check if Firebase initialized
      if (Firebase.apps.isEmpty) {
        print('❌ Firebase not initialized');
        return false;
      }
      print('✅ Firebase initialized');

      // Test 2: Get Realtime Database instance
      final database = FirebaseDatabase.instance;
      print('✅ Realtime Database instance created');

      // Test 3: Write test data
      final testRef = database.ref('test_connection');
      await testRef.set({
        'message': 'Firebase connection test',
        'timestamp': DateTime.now().toIso8601String(),
      });
      print('✅ Write test successful');

      // Test 4: Read test data
      final snapshot = await testRef.get();
      if (snapshot.exists) {
        print('✅ Read test successful');
        print('Data: ${snapshot.value}');
        
        // Clean up test data
        await testRef.remove();
        print('✅ Test data cleaned up');
        
        return true;
      } else {
        print('❌ No data read');
        return false;
      }
    } catch (e) {
      print('❌ Firebase connection error: $e');
      return false;
    }
  }
}
