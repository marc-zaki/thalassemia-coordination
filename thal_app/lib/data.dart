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
  final int early, late, volumeMl, basedOn;
  final List<(DateTime, int, double)> history; // date, ml, pre-Hb
  Patient(this.id, this.name, this.nameAr, this.age, this.abo, this.pheno, this.antibodies, this.tier, this.risk,
      this.reasons, this.next, this.early, this.late, this.volumeMl, this.basedOn, this.history, this.homeBank, this.parentId);
  bool get strict => tier == 'high';
}

class Unit {
  final String id, abo, bank;
  final Map<String, bool> pheno;
  final double km;
  final int expiryDays;
  Unit(this.id, this.abo, this.pheno, this.bank, this.km, this.expiryDays);
}

class Allocation {
  final String patientId;
  String unitId;
  final List<String> candidates;
  String status = 'pending'; // pending | approved | rejected
  String comment = '';
  Allocation(this.patientId, this.unitId, this.candidates);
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
  final DateTime at;
  AppEvent(this.type, this.en, this.ar) : at = DateTime.now();
}

Map<String, bool> ph(String s) => {for (final a in antigens) a: s.contains(a == 'K' ? 'K' : a)};
DateTime d(int days) => DateTime.now().add(Duration(days: days));

/// Antigen cell status for unit vs patient: ok, bad, na (not required).
String cellStatus(Patient p, Unit u, String ag) {
  if (!p.strict && ag != 'K' && !p.antibodies.contains(ag)) return 'na';
  final unitHas = u.pheno[ag]!, patHas = p.pheno[ag]!;
  return (!unitHas || patHas) ? 'ok' : 'bad';
}

bool aboOk(Patient p, Unit u) {
  final pg = p.abo.replaceAll(RegExp(r'[+-]'), ''), ug = u.abo.replaceAll(RegExp(r'[+-]'), '');
  final rhOk = p.abo.endsWith('+') || u.abo.endsWith('-');
  final grpOk = ug == 'O' || ug == pg || (pg == 'AB');
  return rhOk && grpOk;
}

class Store extends ChangeNotifier {
  Locale locale = const Locale('ar');
  String role = ''; // clinician | parent
  int childIndex = 0;

  final banks = {
    'abu': Bank('Abu El-Reesh Bank', 'بنك أبو الريش', 2, false),
    'nbts': Bank('NBTS Cairo', 'المركز القومي - القاهرة', 5, false),
    'giza': Bank('Giza Regional', 'بنك الجيزة الإقليمي', 52, true),
    'alex': Bank('Alexandria Center', 'مركز الإسكندرية', 30, true),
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
        [(d(-22), 150, 8.0)], 'nbts', 'u1'),
    Patient('P-1203', 'Omar Khaled', 'عمر خالد', 9, 'B-', ph('ce'), ['E'], 'high', 0.67,
        ['r_ab', 'r_rare'], d(1), 2, 2, 250, 6,
        [(d(-20), 250, 7.6), (d(-41), 240, 7.8)], 'giza', 'u3'),
  ];

  final units = {
    'U-5531': Unit('U-5531', 'O+', ph('ce'), 'abu', 0, 9),
    'U-5532': Unit('U-5532', 'O-', ph('Cce'), 'abu', 0, 21),
    'U-6110': Unit('U-6110', 'O+', ph('ceK'), 'nbts', 4.2, 6),
    'U-6112': Unit('U-6112', 'A+', ph('Cce'), 'abu', 0, 14),
    'U-7001': Unit('U-7001', 'B-', ph('ce'), 'nbts', 11.5, 12),
    'U-7002': Unit('U-7002', 'O-', ph('cEe'), 'abu', 0, 18),
  };

  late final allocations = [
    Allocation('P-1203', 'U-7001', ['U-7001', 'U-5532']),
    Allocation('P-1042', 'U-5531', ['U-5531', 'U-5532', 'U-6110']),
    Allocation('P-1107', 'U-6112', ['U-6112', 'U-5532']),
  ];

  final events = <AppEvent>[
    AppEvent('shortage', 'O-negative stock low at Giza Regional', 'نقص فصيلة O سالب في بنك الجيزة'),
  ];

  // Parent's children (account u1 has two kids).
  List<Patient> get children => patients.where((p) => p.parentId == 'u1').toList();
  Patient patient(String id) => patients.firstWhere((p) => p.id == id);
  Allocation? allocFor(String pid) => allocations.where((a) => a.patientId == pid).firstOrNull;

  void setLocale(String code) { locale = Locale(code); notifyListeners(); }
  void setRole(String r) { role = r; notifyListeners(); }
  void setChild(int i) { childIndex = i; notifyListeners(); }

  void decide(Allocation a, bool approve, String comment) {
    a.status = approve ? 'approved' : 'rejected';
    a.comment = comment;
    final p = patient(a.patientId);
    _emit(approve
        ? AppEvent('approved', 'Allocation approved for ${p.name}', 'تمت الموافقة على وحدة دم لـ ${p.nameAr}')
        : AppEvent('rejected', 'Allocation rejected for ${p.name}', 'تم رفض الوحدة المقترحة لـ ${p.nameAr}'));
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
             return AppEvent('changed', 'Appointment moved for ${p.name}', 'تم تغيير موعد ${p.nameAr} إلى يوم لاحق'); },
        () => AppEvent('shortage', 'Kell-negative O+ below 5 units at NBTS', 'وحدات O موجب سالبة Kell أقل من 5 في المركز القومي'),
        () => AppEvent('inventory', 'Abu El-Reesh synced 12 new units', 'بنك أبو الريش أضاف 12 وحدة جديدة'),
      ];
      _emit(script[_tick++ % script.length]());
    });
  }
}

final store = Store()..startSocket();
final rnd = Random();
