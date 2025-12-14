Future<void> initializeDatabase() async {
  // Web doesn't use sqflite_ffi or dart:io, so this is a no-op
  // or we could init a web-specific adapter here in the future
  print("DEBUG: Web Database Init (No-op)");
}
