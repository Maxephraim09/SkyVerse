import 'package:flutter/material.dart';
import 'package:skyverse/app.dart';
import 'package:skyverse/database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await DatabaseHelper().database;
  
  runApp(const SkyVerseApp());
}