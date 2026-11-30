// Mock backend: fixtures + a fake Socket.IO stream.
// ponytail: in-memory store; swap MockApi calls for http/socket_io_client when the backend exists.
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

const antigens = ['C', 'c', 'E', 'e', 'K'];

class Patient {
  final String id, name, nameAr, abo, homeBank, parentId;
  final int age;
  final Map<String, bool> pheno; // antigen -> present on patient's red cells
  final List<String> antibodies;
  final String tier; // low | medium | high
  final double risk;
  final List<String> reasons; // string keys
  DateTime next;
  final int early, late, volumeMl;
  int basedOn;
  final List<(DateTime, int, double)> history; // date, ml, pre-Hb
  Patient(this.id, this.name, this.nameAr, this.age, this.abo, this.pheno, this.antibodies, this.tier, this.risk,
      this.reasons, this.next, this.early, this.late, this.volumeMl, this.basedOn, this.history, this.homeBank, this.parentId);
  bool get strict => tier == 'high';
}

class Unit {
  final String id, abo, bank;
  final Map<String, bool> pheno;
  final int expiryDays;
  Unit(this.id, this.abo, this.pheno, this.bank, this.expiryDays);
}

class Allocation {
  final String patientId;
  String? unitId; // null = no compatible unit in stock
  final List<String> candidates;
  String status = 'pending'; // pending | approved | rejected | waitlist | recall
  String comment = '';
  final DateTime createdAt;
  User? decidedBy;
  DateTime? decidedAt;
  Allocation(this.patientId, this.unitId, this.candidates, this.createdAt);
}

// ponytail: mock accounts; real users/roles come from the JWT once the Node API exists.
class User {
  final String id, en, ar, role; // role: doctor | staff | parent
  const User(this.id, this.en, this.ar, this.role);
}

const users = [
  User('d1', 'Dr. Hala Mostafa', 'د. هالة مصطفى', 'doctor'),
  User('s1', 'Ahmed Saeed', 'أحمد سعيد', 'staff'),
  User('u1', 'Mariam & Salma\'s parent', 'ولي أمر مريم وسلمى', 'parent'),
];

/// One line in the audit trail: who did what, to whom, when.
class AuditEntry {
  final User who;
  final String action, patientId, detail; // action: approved | rejected | waitlist | recall | logged | registered
  final DateTime at = DateTime.now();
  AuditEntry(this.who, this.action, this.patientId, this.detail);
}

class Bank {
  final String name, nameAr;
  final int hoursSinceSync;
  final bool paper;
  Bank(this.name, this.nameAr, this.hoursSinceSync, this.paper);
  bool get stale => hoursSinceSync > 24;
}

class AppEvent {
  final String type, en, ar;
  final String? patientId; // lets parents see only their own children's events
  final DateTime at;
  AppEvent(this.type, this.en, this.ar, {this.patientId}) : at = DateTime.now();
}

Map<String, bool> ph(String s) => {for (final a in antigens) a: s.contains(a == 'K' ? 'K' : a)};
DateTime d(int days) => DateTime.now().add(Duration(days: days));

/// Antigen cell status for unit vs patient: ok, bad, na (not required).
String cellStatus(Patient p, Unit u, String ag) {
  if (!p.strict && ag != 'K' && !p.antibodies.contains(ag)) return 'na';
  final unitHas = u.pheno[ag]!, patHas = p.pheno[ag]!;
  return (!unitHas || patHas) ? 'ok' : 'bad';
}

/// Safe to give: ABO/Rh compatible and no antigen the patient must avoid.
bool compatible(Patient p, Unit u) => aboOk(p, u) && antigens.every((a) => cellStatus(p, u, a) != 'bad');

bool aboOk(Patient p, Unit u) {
  final pg = p.abo.replaceAll(RegExp(r'[+-]'), ''), ug = u.abo.replaceAll(RegExp(r'[+-]'), '');
  final rhOk = p.abo.endsWith('+') || u.abo.endsWith('-');
  final grpOk = ug == 'O' || ug == pg || (pg == 'AB');
  return rhOk && grpOk;
}

class Store extends ChangeNotifier {
  Locale locale = const Locale('ar');
  User? user;
  String get role => user?.role ?? '';
  bool get isDoctor => role == 'doctor';
  final audit = <AuditEntry>[];
  void _log(String action, String pid, [String detail = '']) => audit.insert(0, AuditEntry(user!, action, pid, detail));
  int childIndex = 0;

  final banks = {
    // Single-bank scope: stock can't be shared between banks in Egypt.
    'abu': Bank('Abu El-Reesh Bank', 'بنك أبو الريش', 2, false),
  };

  late final patients = <Patient>[
    Patient('P-1042', 'Mariam Adel', 'مريم عادل', 7, 'O+', ph('ce'), ['K', 'E'], 'high', 0.81,
        ['r_ab', 'r_many', 'r_react'], d(2), 3, 4, 220, 9,
        [(d(-19), 210, 8.1), (d(-40), 200, 7.9), (d(-62), 210, 8.3)], 'abu', 'u1'),
    Patient('P-1107', 'Youssef Hany', 'يوسف هاني', 11, 'A+', ph('Cce'), [], 'medium', 0.44,
        ['r_many', 'r_spleen'], d(4), 2, 3, 300, 7,
        [(d(-24), 300, 8.4), (d(-50), 280, 8.6)], 'abu', 'u2'),
    Patient('P-1150', 'Salma Adel', 'سلمى عادل', 4, 'O+', ph('cEe'), [], 'low', 0.12,
        ['r_few'], d(6), 5, 6, 150, 2,
        [(d(-22), 150, 8.0)], 'abu', 'u1'),
    Patient('P-1203', 'Omar Khaled', 'عمر خالد', 9, 'B-', ph('ce'), ['E'], 'high', 0.67,
        ['r_ab', 'r_rare'], d(1), 2, 2, 250, 6,
        [(d(-20), 250, 7.6), (d(-41), 240, 7.8)], 'abu', 'u3'),
  ];

  final units = {
    'U-5531': Unit('U-5531', 'O+', ph('ce'), 'abu', 9),
    'U-5532': Unit('U-5532', 'O-', ph('Cce'), 'abu', 21),
    'U-6110': Unit('U-6110', 'O+', ph('ceK'), 'abu', 6),
    'U-6112': Unit('U-6112', 'A+', ph('Cce'), 'abu', 14),
    'U-5540': Unit('U-5540', 'O+', ph('ce'), 'abu', 15),
    'U-7002': Unit('U-7002', 'O-', ph('cEe'), 'abu', 18),
  };

  late final allocations = [
    Allocation('P-1203', null, [], d(-3)), // B− E-negative: none in stock
    Allocation('P-1042', 'U-5531', ['U-5531', 'U-5540', 'U-5532', 'U-6110'], d(-1)),
    Allocation('P-1107', 'U-6112', ['U-6112', 'U-5532'], d(-5)),
  ];

  final events = <AppEvent>[
    AppEvent('shortage', 'O-negative stock low: 2 units left. Plan a donor call.', 'مخزون O سالب منخفض: وحدتان فقط. خطط لاستدعاء متبرعين.'),
  ];

  // Parent's children (account u1 has two kids).
  List<Patient> get children => patients.where((p) => p.parentId == user?.id).toList();
  Patient patient(String id) => patients.firstWhere((p) => p.id == id);
  Allocation? allocFor(String pid) => allocations.where((a) => a.patientId == pid).firstOrNull;

  void setLocale(String code) { locale = Locale(code); notifyListeners(); }
  void login(User? u) { user = u; childIndex = 0; notifyListeners(); }
  void setChild(int i) { childIndex = i; notifyListeners(); }

  void decide(Allocation a, bool approve, String comment) {
    // Never approve a unit the patient can't safely receive, whatever the UI sent.
    if (!isDoctor) return; // only doctors approve or reject
    if (approve && (a.unitId == null || !compatible(patient(a.patientId), units[a.unitId]!))) return;
    a.status = approve ? 'approved' : 'rejected';
    a.comment = comment;
    a.decidedBy = user;
    a.decidedAt = DateTime.now();
    _log(a.status, a.patientId, '${a.unitId}${comment.isEmpty ? '' : ' · “$comment”'}');
    final p = patient(a.patientId);
    _emit(approve
        ? AppEvent('approved', 'Allocation approved for ${p.name}', 'تمت الموافقة على وحدة دم لـ ${p.nameAr}', patientId: p.id)
        : AppEvent('rejected', 'Allocation rejected for ${p.name}', 'تم رفض الوحدة المقترحة لـ ${p.nameAr}', patientId: p.id));
  }

  /// No compatible unit in stock: put the patient on the waitlist or recall matched donors.
  void noMatch(Allocation a, String action) {
    a.status = action;
    _log(action, a.patientId);
    final p = patient(a.patientId);
    _emit(action == 'recall'
        ? AppEvent('shortage', 'Donor recall requested for ${p.name} (${p.abo})', 'طلب استدعاء متبرعين لـ ${p.nameAr} (${p.abo})', patientId: p.id)
        : AppEvent('shortage', '${p.name} added to the waitlist', 'أُضيف ${p.nameAr} إلى قائمة الانتظار', patientId: p.id));
  }

  /// Clinician records a completed transfusion. Feeds the scheduler and frees the unit.
  void logTransfusion(Patient p, DateTime date, int ml, double hb, String? unitId, bool reaction) {
    p.history.add((date, ml, hb));
    p.history.sort((a, b) => b.$1.compareTo(a.$1));
    if (unitId != null) {
      units.remove(unitId);
      allocations.removeWhere((a) => a.patientId == p.id && a.unitId == unitId);
    }
    if (reaction && !p.reasons.contains('r_react')) p.reasons.add('r_react');
    // ponytail: mean-interval stand-in for the ML scheduler; real date comes from the FastAPI service.
    p.next = p.history.first.$1.add(Duration(days: meanInterval(p)));
    p.basedOn = p.history.length;
    _log('logged', p.id, '$ml ml${unitId == null ? '' : ' · $unitId'}${reaction ? ' · reaction' : ''}');
    _emit(AppEvent('inventory', 'Transfusion logged for ${p.name} ($ml ml)', 'تم تسجيل نقل دم لـ ${p.nameAr} ($ml مل)', patientId: p.id));
  }

  /// Cold-start onboarding: a new patient with 2–3 past transfusions.
  void register(Patient p) {
    patients.add(p);
    _log('registered', p.id);
    _emit(AppEvent('inventory', 'New patient registered: ${p.name}', 'تم تسجيل مريض جديد: ${p.nameAr}', patientId: p.id));
  }

  void _emit(AppEvent e) { events.insert(0, e); lastEvent = e; notifyListeners(); }
  AppEvent? lastEvent;

  // Fake socket: pushes a scripted event every 40s.
  Timer? _timer;
  int _tick = 0;
  void startSocket() {
    _timer ??= Timer.periodic(const Duration(seconds: 40), (_) {
      final p = patients[2];
      final script = [
        () { p.next = p.next.add(const Duration(days: 1));
             return AppEvent('changed', 'Appointment moved for ${p.name}', 'تم تغيير موعد ${p.nameAr} إلى يوم لاحق', patientId: p.id); },
        () => AppEvent('shortage', 'Kell-negative O+ below 5 units. Recall matched donors.', 'وحدات O موجب سالبة Kell أقل من 5. استدعِ متبرعين متوافقين.'),
        () => AppEvent('inventory', 'Abu El-Reesh synced 12 new units', 'بنك أبو الريش أضاف 12 وحدة جديدة'),
      ];
      _emit(script[_tick++ % script.length]());
    });
  }
}

/// Allocation-queue priority, 0–1: urgency 50%, alloimmunization risk 30%, wait time 20%.
/// ponytail: fixed weights stand in for the matching engine's score; swap in the API value when it exists.
double priority(Store s, Allocation a) {
  final p = s.patient(a.patientId);
  final daysToDue = p.next.difference(DateTime.now()).inHours / 24;
  final urgency = (1 - daysToDue / 7).clamp(0.0, 1.0);
  final wait = (DateTime.now().difference(a.createdAt).inHours / 24 / 7).clamp(0.0, 1.0);
  return 0.5 * urgency + 0.3 * p.risk + 0.2 * wait;
}

/// Average days between past transfusions (21 if too little or implausible history).
int meanInterval(Patient p) {
  final d = p.history.map((h) => h.$1).toList()..sort();
  if (d.length < 2) return 21;
  final avg = d.last.difference(d.first).inDays ~/ (d.length - 1);
  return avg < 7 ? 21 : avg; // same-day or bad dates: fall back to a typical 3-week cycle
}

final store = Store()..startSocket();
final rnd = Random();
