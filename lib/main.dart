import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:project_intana_skom/firebase_option.dart';
import 'package:project_intana_skom/views/login_page.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // 1. Tambahkan import dart:io

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 3. Wajib ditambahkan agar sqflite bisa berjalan di Windows / Desktop
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Inisialisasi Firebase & Format Tanggal
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portal KBM Guru',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        primaryColor: const Color(0xFF1D4ED8),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4ED8)),
      ),
      home: const LoginPage(),
    );
  }
}
