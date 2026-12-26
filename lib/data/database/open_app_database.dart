import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

const _keyName = 'samay360_database_key';

/// Opens the app's database, creating its random key on first launch.
Future<AppDatabase> openAppDatabase() async {
  final directory = await getApplicationSupportDirectory();
  final path = p.join(directory.path, 'samay360.db');

  // resetOnError must stay false: the default would silently erase the key,
  // making all saved data unreadable.
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  var key = await storage.read(key: _keyName);
  if (key == null) {
    if (File(path).existsSync()) {
      throw const DatabaseOpenException('the database key is missing');
    }
    key = generateDatabaseKey();
    await storage.write(key: _keyName, value: key);
  }
  return AppDatabase.open(path, hexKey: key);
}

/// 256 random bits as 64 hexadecimal characters.
String generateDatabaseKey([Random? random]) {
  final source = random ?? Random.secure();
  return List.generate(
    32,
    (_) => source.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
