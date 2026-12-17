class SubscriptionPlan {
  final String id;
  final String name;
  final int maxComputers;
  final int visitsPerMonth;
  final int monthlyPriceSom;
  final String badgeText;
  final List<String> features;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.maxComputers,
    required this.visitsPerMonth,
    required this.monthlyPriceSom,
    required this.badgeText,
    required this.features,
  });

  static const List<SubscriptionPlan> catalog = [
    SubscriptionPlan(
      id: 'start',
      name: 'Start',
      maxComputers: 5,
      visitsPerMonth: 1,
      monthlyPriceSom: 1000000,
      badgeText: 'Kichik jamoalar uchun',
      features: [
        '5 tagacha kompyuter texnik nazorati',
        'Oyiga 1 marta joyida rejali profilaktika',
        'Cheksiz masofaviy yordam (15 daqiqada javob)',
        'Printer va lokal tarmoq sozlash',
      ],
    ),
    SubscriptionPlan(
      id: 'standart',
      name: 'Standart',
      maxComputers: 10,
      visitsPerMonth: 2,
      monthlyPriceSom: 2000000,
      badgeText: 'Eng ommabop tanlov',
      features: [
        '10 tagacha kompyuter texnik nazorati',
        'Oyiga 2 marta (har 15 kunda) joyida ko‘rik',
        'Cheksiz masofaviy yordam (15 daqiqada javob)',
        'Antivirus, zaxira nusxa va printer sozlash',
      ],
    ),
    SubscriptionPlan(
      id: 'biznes',
      name: 'Biznes',
      maxComputers: 20,
      visitsPerMonth: 4,
      monthlyPriceSom: 3500000,
      badgeText: 'Klinikalar va o‘quv markazlari',
      features: [
        '20 tagacha kompyuter texnik nazorati',
        'Oyiga 4 marta (har haftada) joyida ko‘rik',
        'Ustuvor 15 daqiqalik masofaviy yordam',
        'Kassa, shtrix-skaner, server va printerlar',
      ],
    ),
  ];

  static SubscriptionPlan byId(String id) {
    return catalog.firstWhere(
      (p) => p.id == id,
      orElse: () => catalog[1],
    );
  }
}

class Organization {
  final int id;
  final String name;
  final String segment;
  final String planId;
  final int computerCount;
  final String contactPhone;
  final String address;
  final int auditStage; // 1..4 matching PDF slide 7

  const Organization({
    required this.id,
    required this.name,
    required this.segment,
    required this.planId,
    required this.computerCount,
    required this.contactPhone,
    required this.address,
    required this.auditStage,
  });

  SubscriptionPlan get plan => SubscriptionPlan.byId(planId);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'segment': segment,
        'plan_id': planId,
        'computer_count': computerCount,
        'contact_phone': contactPhone,
        'address': address,
        'audit_stage': auditStage,
      };

  factory Organization.fromMap(Map<String, dynamic> map) => Organization(
        id: map['id'] as int,
        name: map['name'] as String,
        segment: map['segment'] as String,
        planId: map['plan_id'] as String,
        computerCount: map['computer_count'] as int,
        contactPhone: map['contact_phone'] as String,
        address: map['address'] as String,
        auditStage: map['audit_stage'] as int,
      );

  Organization copyWith({
    String? planId,
    int? computerCount,
    int? auditStage,
  }) {
    return Organization(
      id: id,
      name: name,
      segment: segment,
      planId: planId ?? this.planId,
      computerCount: computerCount ?? this.computerCount,
      contactPhone: contactPhone,
      address: address,
      auditStage: auditStage ?? this.auditStage,
    );
  }
}

class DeviceItem {
  final int? id;
  final int orgId;
  final String name;
  final String type; // Kompyuter, Printer, Kassa, Shtrix-skaner, Router
  final String location;
  final String status; // Soz, Profilaktika kerak, Ta'mirda
  final String lastChecked;

  const DeviceItem({
    this.id,
    required this.orgId,
    required this.name,
    required this.type,
    required this.location,
    required this.status,
    required this.lastChecked,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'org_id': orgId,
        'name': name,
        'type': type,
        'location': location,
        'status': status,
        'last_checked': lastChecked,
      };

  factory DeviceItem.fromMap(Map<String, dynamic> map) => DeviceItem(
        id: map['id'] as int?,
        orgId: map['org_id'] as int,
        name: map['name'] as String,
        type: map['type'] as String,
        location: map['location'] as String,
        status: map['status'] as String,
        lastChecked: map['last_checked'] as String,
      );
}

class SupportTicket {
  final int? id;
  final int orgId;
  final String orgName;
  final int? deviceId;
  final String deviceName;
  final String category;
  final String urgency; // Shoshilinch, O'rta, Rejali
  final String description;
  final String status; // Yangi, Jarayonda, Hal qilindi
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? resolvedAt;
  final String technicianNote;
  final bool telegramSent;

  const SupportTicket({
    this.id,
    required this.orgId,
    required this.orgName,
    this.deviceId,
    required this.deviceName,
    required this.category,
    required this.urgency,
    required this.description,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.resolvedAt,
    this.technicianNote = '',
    this.telegramSent = false,
  });

  Duration get slaRemaining {
    if (status == 'Hal qilindi') return Duration.zero;
    final deadline = createdAt.add(const Duration(minutes: 15));
    final diff = deadline.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isSlaExpired {
    if (status != 'Yangi') return false;
    return DateTime.now().isAfter(createdAt.add(const Duration(minutes: 15)));
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'org_id': orgId,
        'org_name': orgName,
        'device_id': deviceId,
        'device_name': deviceName,
        'category': category,
        'urgency': urgency,
        'description': description,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'accepted_at': acceptedAt?.toIso8601String(),
        'resolved_at': resolvedAt?.toIso8601String(),
        'technician_note': technicianNote,
        'telegram_sent': telegramSent ? 1 : 0,
      };

  factory SupportTicket.fromMap(Map<String, dynamic> map) => SupportTicket(
        id: map['id'] as int?,
        orgId: map['org_id'] as int,
        orgName: map['org_name'] as String,
        deviceId: map['device_id'] as int?,
        deviceName: map['device_name'] as String,
        category: map['category'] as String,
        urgency: map['urgency'] as String,
        description: map['description'] as String,
        status: map['status'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        acceptedAt: map['accepted_at'] != null
            ? DateTime.parse(map['accepted_at'] as String)
            : null,
        resolvedAt: map['resolved_at'] != null
            ? DateTime.parse(map['resolved_at'] as String)
            : null,
        technicianNote: (map['technician_note'] as String?) ?? '',
        telegramSent: (map['telegram_sent'] as int? ?? 0) == 1,
      );
}

class PreventiveVisit {
  final int? id;
  final int orgId;
  final String orgName;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String status; // Rejalashtirilgan, Bajarildi
  final String technicianName;
  final String checklistSummary;
  final String notes;

  const PreventiveVisit({
    this.id,
    required this.orgId,
    required this.orgName,
    required this.scheduledDate,
    this.completedDate,
    required this.status,
    required this.technicianName,
    required this.checklistSummary,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'org_id': orgId,
        'org_name': orgName,
        'scheduled_date': scheduledDate.toIso8601String(),
        'completed_date': completedDate?.toIso8601String(),
        'status': status,
        'technician_name': technicianName,
        'checklist_summary': checklistSummary,
        'notes': notes,
      };

  factory PreventiveVisit.fromMap(Map<String, dynamic> map) => PreventiveVisit(
        id: map['id'] as int?,
        orgId: map['org_id'] as int,
        orgName: map['org_name'] as String,
        scheduledDate: DateTime.parse(map['scheduled_date'] as String),
        completedDate: map['completed_date'] != null
            ? DateTime.parse(map['completed_date'] as String)
            : null,
        status: map['status'] as String,
        technicianName: map['technician_name'] as String,
        checklistSummary: map['checklist_summary'] as String,
        notes: (map['notes'] as String?) ?? '',
      );
}
