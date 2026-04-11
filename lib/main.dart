import 'package:flutter/material.dart';
import 'package:skyverse/app.dart';
import 'package:skyverse/database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
<<<<<<< HEAD

  // Initialize database
  await DatabaseHelper().database;

  runApp(const SkyVerseApp());
}
=======
  
  // Initialize database
  await DatabaseHelper().database;
  
  runApp(const SkyVerseApp());
}
>>>>>>> c917002ae12af7f2e911fcd40fe4129349ed6076
