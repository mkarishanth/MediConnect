import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(dbPath, 'mediconnect.db'),
      version: 1,
      onCreate: _create,
    );
    return _database!;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT NOT NULL,
        password TEXT NOT NULL,
        date_of_birth TEXT,
        gender TEXT,
        medical_history TEXT,
        allergies TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE hospitals(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        city TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE doctors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        specialization TEXT NOT NULL,
        hospital_id INTEGER NOT NULL,
        fee REAL NOT NULL,
        experience INTEGER NOT NULL,
        available_days TEXT NOT NULL,
        consultation_types TEXT NOT NULL,
        FOREIGN KEY(hospital_id) REFERENCES hospitals(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE appointments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        hospital_id INTEGER NOT NULL,
        appointment_date TEXT NOT NULL,
        appointment_time TEXT NOT NULL,
        consultation_type TEXT NOT NULL,
        status TEXT NOT NULL,
        fee REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id),
        FOREIGN KEY(doctor_id) REFERENCES doctors(id),
        FOREIGN KEY(hospital_id) REFERENCES hospitals(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE lab_tests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE health_packages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        duration TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE service_bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        service_type TEXT NOT NULL,
        service_name TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        status TEXT NOT NULL,
        price REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE notifications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE health_tips(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        content TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE faqs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question TEXT NOT NULL,
        answer TEXT NOT NULL
      )
    ''');

    await db.insert('hospitals', {'name':'Northern Medical Centre','city':'Jaffna','address':'Hospital Road, Jaffna','phone':'021 222 1000'});
    await db.insert('hospitals', {'name':'Asiri Hospital','city':'Colombo','address':'Kirula Road, Colombo 05','phone':'011 452 3300'});
    await db.insert('hospitals', {'name':'Kandy Care Hospital','city':'Kandy','address':'Peradeniya Road, Kandy','phone':'081 222 4000'});

    final doctors = [
      ['Dr. N. Arul','General Physician',1,2500.0,12,'Mon,Tue,Wed,Fri','In-person,Online'],
      ['Dr. S. Tharmika','Cardiologist',1,4500.0,15,'Mon,Wed,Sat','In-person,Online'],
      ['Dr. R. Perera','Dermatologist',2,4000.0,10,'Tue,Thu,Fri','In-person,Online'],
      ['Dr. M. Fernando','Pediatrician',2,3500.0,9,'Mon,Tue,Thu','In-person'],
      ['Dr. K. Silva','Neurologist',3,5000.0,18,'Wed,Thu,Sat','In-person,Online'],
      ['Dr. P. Kumar','Diabetologist',1,3000.0,8,'Mon,Fri,Sat','In-person,Online'],
    ];
    for (final d in doctors) {
      await db.insert('doctors', {
        'name':d[0], 'specialization':d[1], 'hospital_id':d[2], 'fee':d[3],
        'experience':d[4], 'available_days':d[5], 'consultation_types':d[6],
      });
    }
    final tests = [
      ['Full Blood Count (FBC)','Checks red cells, white cells and platelets.',1800.0],
      ['Fasting Blood Sugar','Measures blood glucose after fasting.',1200.0],
      ['Lipid Profile','Measures cholesterol and triglycerides.',3200.0],
      ['Urine Full Report','Screens common urinary conditions.',1000.0],
    ];
    for (final t in tests) {
      await db.insert('lab_tests', {'name':t[0],'description':t[1],'price':t[2]});
    }
    final packages = [
      ['Basic Health Check-up','General consultation, FBC and urine test.',6500.0,'Half day'],
      ['Heart Health Package','ECG, lipid profile and physician review.',12500.0,'Half day'],
      ['Diabetes Screening','Blood sugar, HbA1c and doctor review.',7800.0,'2 hours'],
    ];
    for (final x in packages) {
      await db.insert('health_packages', {'name':x[0],'description':x[1],'price':x[2],'duration':x[3]});
    }
    final tips = [
      ['Stay hydrated','Daily wellness','Drink water regularly throughout the day. Needs vary with activity, climate and health conditions.'],
      ['Move every day','Fitness','Aim for regular physical activity. Start gently and choose activities that are safe for you.'],
      ['Eat a balanced diet','Nutrition','Include vegetables, fruits, whole grains and suitable protein sources in your meals.'],
      ['Know your numbers','Prevention','Ask a qualified healthcare professional how often you should check blood pressure, blood sugar and cholesterol.'],
    ];
    for (final t in tips) {
      await db.insert('health_tips', {'title':t[0],'category':t[1],'content':t[2]});
    }
    final faqs = [
      ['How do I book a doctor appointment?','Open Doctors, choose a doctor, select a date and available time, then confirm your booking.'],
      ['Can I change an appointment?','Open My Bookings and choose Reschedule on an upcoming appointment. Select a new date and time.'],
      ['How do I cancel a booking?','Open My Bookings and choose Cancel. The booking status will change to Cancelled.'],
      ['Can I use this app for emergencies?','No. MediConnect is not an emergency service. Contact your local emergency service or visit the nearest emergency department.'],
    ];
    for (final f in faqs) {
      await db.insert('faqs', {'question':f[0],'answer':f[1]});
    }
  }

  Future<int> registerUser(Map<String, Object?> user) async {
    final db = await database;
    return db.insert('users', user, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<Map<String, Object?>?> login(String identity, String password) async {
    final db = await database;
    final rows = await db.query('users',
      where: '(email = ? OR phone = ?) AND password = ?',
      whereArgs: [identity.trim().toLowerCase(), identity.trim(), password],
      limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> getUser(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> updateUser(int id, Map<String, Object?> values) async {
    final db = await database;
    await db.update('users', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getDoctors({String query = '', String city = 'All', String specialization = 'All'}) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (query.trim().isNotEmpty) {
      where.add('(d.name LIKE ? OR d.specialization LIKE ? OR h.name LIKE ?)');
      args.addAll(['%$query%','%$query%','%$query%']);
    }
    if (city != 'All') { where.add('h.city = ?'); args.add(city); }
    if (specialization != 'All') { where.add('d.specialization = ?'); args.add(specialization); }
    return db.rawQuery('''
      SELECT d.*, h.name AS hospital_name, h.city AS city, h.address AS hospital_address
      FROM doctors d JOIN hospitals h ON h.id = d.hospital_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY d.name
    ''', args);
  }

  Future<List<Map<String, Object?>>> getHospitals() async {
    final db = await database;
    return db.query('hospitals', orderBy: 'city, name');
  }

  Future<List<Map<String, Object?>>> getDoctorsAll() async => getDoctors();

  Future<bool> isSlotTaken(int doctorId, String date, String time, {int? excludeId}) async {
    final db = await database;
    final rows = await db.query('appointments',
      where: 'doctor_id = ? AND appointment_date = ? AND appointment_time = ? AND status = ?${excludeId == null ? '' : ' AND id != ?'}',
      whereArgs: [doctorId, date, time, 'Confirmed', if (excludeId != null) excludeId],
      limit: 1);
    return rows.isNotEmpty;
  }

  Future<int> createAppointment(Map<String, Object?> values) async {
    final db = await database;
    return db.insert('appointments', values);
  }

  Future<void> updateAppointment(int id, Map<String, Object?> values) async {
    final db = await database;
    await db.update('appointments', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, Object?>>> getAppointments(int userId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT a.*, d.name AS doctor_name, d.specialization, h.name AS hospital_name, h.city
      FROM appointments a
      JOIN doctors d ON d.id = a.doctor_id
      JOIN hospitals h ON h.id = a.hospital_id
      WHERE a.user_id = ?
      ORDER BY a.appointment_date DESC, a.appointment_time DESC
    ''', [userId]);
  }

  Future<List<Map<String, Object?>>> getServices(String table) async {
    final db = await database;
    if (table != 'lab_tests' && table != 'health_packages') return [];
    return db.query(table, orderBy: 'name');
  }

  Future<int> bookService(Map<String, Object?> values) async {
    final db = await database;
    return db.insert('service_bookings', values);
  }

  Future<List<Map<String, Object?>>> getServiceBookings(int userId) async {
    final db = await database;
    return db.query('service_bookings', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
  }

  Future<void> addNotification(int userId, String title, String message) async {
    final db = await database;
    await db.insert('notifications', {'user_id':userId,'title':title,'message':message,'created_at':DateTime.now().toIso8601String(),'is_read':0});
  }

  Future<List<Map<String, Object?>>> getNotifications(int userId) async {
    final db = await database;
    return db.query('notifications', where: 'user_id = ?', whereArgs: [userId], orderBy: 'created_at DESC');
  }

  Future<void> markNotificationRead(int id) async {
    final db = await database;
    await db.update('notifications', {'is_read':1}, where:'id = ?', whereArgs:[id]);
  }

  Future<List<Map<String, Object?>>> getTips() async {
    final db = await database;
    return db.query('health_tips', orderBy: 'title');
  }

  Future<List<Map<String, Object?>>> getFaqs() async {
    final db = await database;
    return db.query('faqs', orderBy: 'id');
  }
}
