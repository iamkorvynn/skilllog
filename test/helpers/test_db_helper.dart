import 'package:skilllog/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool _ffiInitialized = false;

/// Initializes sqflite FFI once and opens a fresh in-memory [DatabaseHelper].
Future<DatabaseHelper> createTestDatabaseHelper() async {
  if (!_ffiInitialized) {
    sqfliteFfiInit();
    _ffiInitialized = true;
  }
  final helper = DatabaseHelper(
    factory: databaseFactoryFfiNoIsolate,
    dbPathOverride: inMemoryDatabasePath,
  );
  await helper.database;
  return helper;
}
