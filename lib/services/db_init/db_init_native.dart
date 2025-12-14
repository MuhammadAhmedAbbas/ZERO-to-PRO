import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> initializeDatabase() async {
  print("DEBUG: Executing initializeDatabase() in NATIVE mode");
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    print("DEBUG: Platform is Desktop (${Platform.operatingSystem}). Initializing sqflite_ffi...");
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    print("DEBUG: sqflite_ffi initialized successfully.");
  } else {
    print("DEBUG: Platform is NOT Desktop (${Platform.operatingSystem}). Skipping sqflite_ffi init.");
  }
}
