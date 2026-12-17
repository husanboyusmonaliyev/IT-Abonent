import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'it_abonent.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: _onCreate,
    );
    return _db!;
  }

  /// Allows automated tests to inject an isolated in-memory database.
  Future<void> initForTest(Database testDb) async {
    _db = testDb;
    await _onCreate(testDb, 1);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS organizations (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        segment TEXT NOT NULL,
        plan_id TEXT NOT NULL,
        computer_count INTEGER NOT NULL,
        contact_phone TEXT NOT NULL,
        address TEXT NOT NULL,
        audit_stage INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS devices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        org_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        location TEXT NOT NULL,
        status TEXT NOT NULL,
        last_checked TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tickets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        org_id INTEGER NOT NULL,
        org_name TEXT NOT NULL,
        device_id INTEGER,
        device_name TEXT NOT NULL,
        category TEXT NOT NULL,
        urgency TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        accepted_at TEXT,
        resolved_at TEXT,
        technician_note TEXT,
        telegram_sent INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS visits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        org_id INTEGER NOT NULL,
        org_name TEXT NOT NULL,
        scheduled_date TEXT NOT NULL,
        completed_date TEXT,
        status TEXT NOT NULL,
        technician_name TEXT NOT NULL,
        checklist_summary TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await _seedIfEmpty(db);
  }

  Future<void> _seedIfEmpty(Database db) async {
    final existing = await db.query('organizations', limit: 1);
    if (existing.isNotEmpty) return;

    final now = DateTime.now();

    // 4 target customer segments from PDF Slide 5
    final orgs = [
      const Organization(
        id: 1,
        name: 'Bilim Plus o‘quv markazi',
        segment: 'O‘quv markazlari',
        planId: 'standart',
        computerCount: 10,
        contactPhone: '+998 90 123 45 67',
        address: 'Chilonzor tumani, Bunyodkor ko‘chasi 14',
        auditStage: 4,
      ),
      const Organization(
        id: 2,
        name: 'Shifo Med xususiy klinikasi',
        segment: 'Xususiy klinikalar',
        planId: 'biznes',
        computerCount: 18,
        contactPhone: '+998 91 234 56 78',
        address: 'Yunusobod tumani, Amir Temur shoh ko‘chasi 88',
        auditStage: 3,
      ),
      const Organization(
        id: 3,
        name: 'Salomatlik dorixonasi',
        segment: 'Dorixona va do‘konlar',
        planId: 'start',
        computerCount: 4,
        contactPhone: '+998 93 345 67 89',
        address: 'Mirzo Ulug‘bek tumani, Buyuk Ipak Yo‘li 42',
        auditStage: 4,
      ),
      const Organization(
        id: 4,
        name: 'Navro‘z Konsalt ofisi',
        segment: 'Kichik ofislar',
        planId: 'standart',
        computerCount: 8,
        contactPhone: '+998 97 456 78 90',
        address: 'Shayxontohur tumani, Navoiy ko‘chasi 21',
        auditStage: 2,
      ),
    ];

    for (final org in orgs) {
      await db.insert('organizations', org.toMap());
    }

    final devices = [
      const DeviceItem(
        orgId: 1,
        name: 'O‘quv sinf #1 — Kompyuter 01',
        type: 'Kompyuter',
        location: '2-qavat, 201-xona',
        status: 'Soz',
        lastChecked: '3 kun oldin',
      ),
      const DeviceItem(
        orgId: 1,
        name: 'HP LaserJet Pro MFP M428',
        type: 'Printer',
        location: 'Administratsiya',
        status: 'Profilaktika kerak',
        lastChecked: '14 kun oldin',
      ),
      const DeviceItem(
        orgId: 1,
        name: 'MikroTik hAP ac2 Router',
        type: 'Router',
        location: 'Server shkafi',
        status: 'Soz',
        lastChecked: '3 kun oldin',
      ),
      const DeviceItem(
        orgId: 2,
        name: 'Registratura PC #1',
        type: 'Kompyuter',
        location: 'Qabulxona',
        status: 'Soz',
        lastChecked: '2 kun oldin',
      ),
      const DeviceItem(
        orgId: 2,
        name: 'Laboratoriya analizator PC',
        type: 'Kompyuter',
        location: '104-kabinet',
        status: 'Soz',
        lastChecked: '2 kun oldin',
      ),
      const DeviceItem(
        orgId: 3,
        name: 'Kassa apparati + Fiskal modul',
        type: 'Kassa',
        location: 'Savdo zali #1',
        status: 'Soz',
        lastChecked: '5 kun oldin',
      ),
      const DeviceItem(
        orgId: 3,
        name: 'Honeywell Shtrix-skaner',
        type: 'Shtrix-skaner',
        location: 'Savdo zali #1',
        status: 'Profilaktika kerak',
        lastChecked: '16 kun oldin',
      ),
      const DeviceItem(
        orgId: 4,
        name: 'Buxgalteriya PC (1C)',
        type: 'Kompyuter',
        location: '305-xona',
        status: 'Soz',
        lastChecked: '4 kun oldin',
      ),
    ];

    for (final d in devices) {
      await db.insert('devices', d.toMap());
    }

    final tickets = [
      SupportTicket(
        orgId: 1,
        orgName: 'Bilim Plus o‘quv markazi',
        deviceId: 2,
        deviceName: 'HP LaserJet Pro MFP M428',
        category: 'Printer/Skaner sozlash',
        urgency: 'Shoshilinch',
        description:
            'Administratsiyadagi tarmoq printeri test varaqasini chiqarmayapti, navbatda xatolik turibdi.',
        status: 'Yangi',
        createdAt: now.subtract(const Duration(minutes: 4)),
      ),
      SupportTicket(
        orgId: 1,
        orgName: 'Bilim Plus o‘quv markazi',
        deviceId: 1,
        deviceName: 'O‘quv sinf #1 — Kompyuter 01',
        category: 'Antivirus va xavfsizlik',
        urgency: 'O‘rta',
        description: 'Talabalar fleshkasidan so‘ng tizim sekinlashdi, antivirus tekshiruvi kerak.',
        status: 'Hal qilindi',
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
        acceptedAt: now.subtract(const Duration(days: 2, hours: 2, minutes: 53)),
        resolvedAt: now.subtract(const Duration(days: 2, hours: 2, minutes: 20)),
        technicianNote: 'Masofadan ulanib antivirus bazasi yangilandi va xavfli fayllar tozalandi.',
      ),
      SupportTicket(
        orgId: 2,
        orgName: 'Shifo Med xususiy klinikasi',
        deviceId: 4,
        deviceName: 'Registratura PC #1',
        category: 'Kassa/Registratura dasturi',
        urgency: 'Shoshilinch',
        description: 'Bemorlarni ro‘yxatga olish dasturida chop etish oynasi ochilmayapti.',
        status: 'Jarayonda',
        createdAt: now.subtract(const Duration(minutes: 9)),
        acceptedAt: now.subtract(const Duration(minutes: 6)),
        technicianNote: 'Usta masofaviy ulanish orqali spooler xizmatini qayta sozlamoqda.',
      ),
      SupportTicket(
        orgId: 3,
        orgName: 'Salomatlik dorixonasi',
        deviceId: 7,
        deviceName: 'Honeywell Shtrix-skaner',
        category: 'Kassa/Registratura dasturi',
        urgency: 'O‘rta',
        description: 'Skaner ba’zi dori qutilaridagi kodni ikki marta o‘qib yuboryapti.',
        status: 'Yangi',
        createdAt: now.subtract(const Duration(minutes: 7)),
      ),
    ];

    for (final t in tickets) {
      await db.insert('tickets', t.toMap());
    }

    final visits = [
      PreventiveVisit(
        orgId: 1,
        orgName: 'Bilim Plus o‘quv markazi',
        scheduledDate: now.add(const Duration(days: 3)),
        status: 'Rejalashtirilgan',
        technicianName: 'Sardorbek Alimov',
        checklistSummary: '10 ta PC chang tozalash, antivirus, HP printer profilaktikasi',
      ),
      PreventiveVisit(
        orgId: 1,
        orgName: 'Bilim Plus o‘quv markazi',
        scheduledDate: now.subtract(const Duration(days: 12)),
        completedDate: now.subtract(const Duration(days: 12)),
        status: 'Bajarildi',
        technicianName: 'Sardorbek Alimov',
        checklistSummary: 'Barcha kompyuterlar tekshirildi, Router firmware yangilandi',
        notes: 'O‘quv sinfdagi 2 ta klaviatura tozalandi, zaxira nusxa sozlandi.',
      ),
      PreventiveVisit(
        orgId: 2,
        orgName: 'Shifo Med xususiy klinikasi',
        scheduledDate: now.add(const Duration(days: 2)),
        status: 'Rejalashtirilgan',
        technicianName: 'Jasur Karimov',
        checklistSummary: 'Registratura va laboratoriya bazasi zaxira nusxasi, tarmoq testi',
      ),
      PreventiveVisit(
        orgId: 3,
        orgName: 'Salomatlik dorixonasi',
        scheduledDate: now.add(const Duration(days: 5)),
        status: 'Rejalashtirilgan',
        technicianName: 'Sardorbek Alimov',
        checklistSummary: 'Kassa apparati, shtrix-skaner kalibrlash, SSD holati',
      ),
    ];

    for (final v in visits) {
      await db.insert('visits', v.toMap());
    }
  }

  Future<List<Organization>> getOrganizations() async {
    final db = await database;
    final rows = await db.query('organizations', orderBy: 'id ASC');
    return rows.map(Organization.fromMap).toList();
  }

  Future<Organization> getOrganization(int id) async {
    final db = await database;
    final rows = await db.query('organizations', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) {
      final all = await getOrganizations();
      return all.first;
    }
    return Organization.fromMap(rows.first);
  }

  Future<void> updateOrganizationPlan(int orgId, String planId) async {
    final db = await database;
    await db.update(
      'organizations',
      {'plan_id': planId, 'audit_stage': 2},
      where: 'id = ?',
      whereArgs: [orgId],
    );
  }

  Future<void> updateOrganizationAuditStage(int orgId, int stage) async {
    final db = await database;
    await db.update(
      'organizations',
      {'audit_stage': stage.clamp(1, 4)},
      where: 'id = ?',
      whereArgs: [orgId],
    );
  }

  Future<List<DeviceItem>> getDevices({int? orgId}) async {
    final db = await database;
    final rows = await db.query(
      'devices',
      where: orgId != null ? 'org_id = ?' : null,
      whereArgs: orgId != null ? [orgId] : null,
      orderBy: 'id DESC',
    );
    return rows.map(DeviceItem.fromMap).toList();
  }

  Future<int> insertDevice(DeviceItem device) async {
    final db = await database;
    return db.insert('devices', device.toMap());
  }

  Future<void> updateDeviceStatus(int deviceId, String status) async {
    final db = await database;
    await db.update(
      'devices',
      {'status': status, 'last_checked': 'Bugun'},
      where: 'id = ?',
      whereArgs: [deviceId],
    );
  }

  Future<void> deleteDevice(int deviceId) async {
    final db = await database;
    await db.delete('devices', where: 'id = ?', whereArgs: [deviceId]);
  }

  Future<List<SupportTicket>> getTickets({int? orgId}) async {
    final db = await database;
    final rows = await db.query(
      'tickets',
      where: orgId != null ? 'org_id = ?' : null,
      whereArgs: orgId != null ? [orgId] : null,
      orderBy: 'created_at DESC',
    );
    return rows.map(SupportTicket.fromMap).toList();
  }

  Future<int> insertTicket(SupportTicket ticket) async {
    final db = await database;
    return db.insert('tickets', ticket.toMap());
  }

  Future<void> acceptTicket(int ticketId, {String note = ''}) async {
    final db = await database;
    await db.update(
      'tickets',
      {
        'status': 'Jarayonda',
        'accepted_at': DateTime.now().toIso8601String(),
        if (note.isNotEmpty) 'technician_note': note,
      },
      where: 'id = ?',
      whereArgs: [ticketId],
    );
  }

  Future<void> resolveTicket(int ticketId, String technicianNote) async {
    final db = await database;
    await db.update(
      'tickets',
      {
        'status': 'Hal qilindi',
        'resolved_at': DateTime.now().toIso8601String(),
        'technician_note': technicianNote,
      },
      where: 'id = ?',
      whereArgs: [ticketId],
    );
  }

  Future<List<PreventiveVisit>> getVisits({int? orgId}) async {
    final db = await database;
    final rows = await db.query(
      'visits',
      where: orgId != null ? 'org_id = ?' : null,
      whereArgs: orgId != null ? [orgId] : null,
      orderBy: 'scheduled_date ASC',
    );
    return rows.map(PreventiveVisit.fromMap).toList();
  }

  Future<void> completeVisit(int visitId, String notes, {int? orgId, String? orgName}) async {
    final db = await database;
    final now = DateTime.now();
    await db.update(
      'visits',
      {
        'status': 'Bajarildi',
        'completed_date': now.toIso8601String(),
        'notes': notes,
      },
      where: 'id = ?',
      whereArgs: [visitId],
    );

    // Automatically schedule next bi-weekly preventive visit (15 days later)
    if (orgId != null && orgName != null) {
      await db.insert(
        'visits',
        PreventiveVisit(
          orgId: orgId,
          orgName: orgName,
          scheduledDate: now.add(const Duration(days: 15)),
          status: 'Rejalashtirilgan',
          technicianName: 'Sardorbek Alimov',
          checklistSummary: 'Rejali 15 kunlik joyida profilaktika va tizim tekshiruvi',
        ).toMap(),
      );
    }
  }
}
