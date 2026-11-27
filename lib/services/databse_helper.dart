import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/event_model.dart';
import '../models/guru_model.dart'; // Pastikan path model guru Anda sesuai

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sekolah.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version:
          2, // Naikkan versi database jika sebelumnya sudah terlanjur terinstall di device
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Handle upgrade jika tabel guru lama belum ada kolom password
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS guru');
          await _createDB(db, newVersion);
        }
      },
    );
  }

  // Fungsi Pembuatan Tabel-Tabel
  Future _createDB(Database db, int version) async {
    // 1. Tabel Guru (Ditambahkan kolom password untuk validasi login)
    await db.execute('''
      CREATE TABLE guru (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nip TEXT NOT NULL UNIQUE,
        nama TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // 2. Tabel KBM
    await db.execute('''
      CREATE TABLE kbm (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kelas TEXT NOT NULL,
        mata_pelajaran TEXT NOT NULL,
        jam TEXT NOT NULL
      )
    ''');

    // 3. Tabel Lab
    await db.execute('''
      CREATE TABLE lab (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_lab TEXT NOT NULL,
        jam_masuk TEXT NOT NULL,
        jam_keluar TEXT NOT NULL
      )
    ''');

    // 4. Tabel Event
    await db.execute('''
      CREATE TABLE event (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        generatedAT TEXT
      )
    ''');

    // Mengisi data dummy default awal saat database pertama kali dibuat
    await _insertInitialData(db);
  }

  // Data Awal (Dummy Data Seed termasuk Data Guru & Event)
  Future<void> _insertInitialData(Database db) async {
    // Data Guru (Berdasarkan daftar NIP dan nama yang Anda miliki)
    List<Map<String, String>> daftarGuru = [
      {
        'nip': '211007',
        'nama': 'DANDI KARIM',
        'password': '211007',

        ///199401112024
        ///110007
      },
      {
        'nip': '011002',
        'nama': 'Darmin Umar',
        'password': '011002',

        ///198601132011
        ///
      },
      {
        'nip': '012018',
        'nama': 'Fahria Kasim',
        'password': '012018',

        ///197809082008
        ///
      },
      {
        'nip': '212084',
        'nama': 'Marlia Mahmud',
        'password': '212084',
        //198904102025
      },
      {
        'nip': '212012',
        'nama': 'MARYANI ALBUGIS',
        'password': '212012',

        ///198012182023
        ///321012
      },
      {
        'nip': '212008',
        'nama': 'Nurdiana Mahmud, SH',
        'password': '212008',

        ///198205072024
        ///
      },
      {
        'nip': '022006',
        'nama': 'Raisanti Baradi',
        'password': '022006',

        ///199207172019
        ///
      },
      {
        'nip': '212061',
        'nama': 'SARINA ABUBAKAR',
        'password': '212061',

        ///199110242025
      },
      {
        'nip': '212097',
        'nama': 'ULIYANTI ROBO',
        'password': '212097',

        ///199305242025
      },
      {
        'nip': '012022',
        'nama': 'Yenny Masud',
        'password': '012022',

        ///197806092008
        ///
      },
      {
        'nip': '011007',
        'nama': 'Abd. Rahim Rajak',
        'password': '011007',

        ///198306062010
        ///
      },
      {
        'nip': '212054',
        'nama': 'HILDA RAJAK',
        'password': '212054',

        ///198603132025
        ///
      },
      {
        'nip': '012003', 'nama': 'Mimi Hadin', 'password': '012003',

        ///198510082010
      },
      {
        'nip': '022007',
        'nama': 'Nurdalifah Daofa',
        'password': '022007',

        ///197202211998
        ///802007
      },
      {
        'nip': '211090',
        'nama': 'Risal A. Kun',
        'password': '211090',

        ///199008072025
        ///
      },
      {
        'nip': '211005',
        'nama': 'Subanji Haiyun',
        'password': '211005',

        ///197211062025
        ///
      },
      {
        'nip': '041013',
        'nama': 'Tamrin K. Radjilun',
        'password': '041013',

        ///198007162006
      },
    ];

    for (var guru in daftarGuru) {
      await db.insert('guru', guru);
    }

    // Data Event Awal
    await db.insert('event', {
      'judul': 'Ujian Praktikum Jaringan',
      'deskripsi': 'Wajib membawa kabel UTP dan Tang Crimp masing-masing.',
      'tanggal': '30 Juli 2026',
      'lokasi': 'Lab Jaringan',
    });

    await db.insert('event', {
      'judul': 'Maintenance Perangkat Lab',
      'deskripsi': 'Lab Komputer 1 ditutup sementara untuk maintenance PC.',
      'tanggal': '01 Agustus 2026',
      'lokasi': 'Lab Komputer 1',
    });
  }

  // ================= VALIDASI LOGIN GURU =================
  Future<GuruModel?> loginGuru(String nip, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'guru',
      where: 'nip = ? AND password = ?',
      whereArgs: [nip, password],
    );

    if (result.isNotEmpty) {
      return GuruModel.fromJson(result.first);
    }
    return null; // Login gagal
  }

  // ================= CRUD UNTUK EVENT =================

  // Create (Tambah Event)
  Future<int> insertEvent(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('event', row);
  }

  // Read (Ambil Semua Event)
  Future<List<EventModel>> getAllEvents() async {
    final db = await instance.database;
    final result = await db.query('event', orderBy: 'id DESC');

    return result
        .map(
          (json) => EventModel(
            id: json['id'].toString(),
            judul: json['judul'] as String,
            deskripsi: json['deskripsi'] as String,
            tanggal: json['tanggal'] as String,
            lokasi: json['lokasi'] as String,
          ),
        )
        .toList();
  }

  // Delete (Hapus Event)
  Future<int> deleteEvent(int id) async {
    final db = await instance.database;
    return await db.delete('event', where: 'id = ?', whereArgs: [id]);
  }
}
