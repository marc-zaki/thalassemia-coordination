// Clinician data entry: log a transfusion, and register a new patient (cold-start onboarding).
import 'package:flutter/material.dart';
import 'data.dart';
import 'ui.dart';

InputDecoration _dec(String label, {String? error}) =>
    InputDecoration(labelText: label, errorText: error, filled: true, fillColor: Colors.white, border: const OutlineInputBorder());

Future<DateTime?> _pickDate(BuildContext c, DateTime initial) =>
    showDatePicker(context: c, initialDate: initial, firstDate: DateTime(2015), lastDate: DateTime.now());

class _DateField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onPick;
  const _DateField(this.value, this.onPick);
  @override
  Widget build(BuildContext c) => InkWell(
        onTap: () async {
          final d = await _pickDate(c, value ?? DateTime.now());
          if (d != null) onPick(d);
        },
        child: InputDecorator(
          decoration: _dec(t(c, 'tx_date')),
          child: Text(value == null ? t(c, 'pick_date') : fdate(c, value!, day: true),
              style: TextStyle(color: value == null ? C.mute : C.ink)),
        ),
      );
}

int? _int(String s) => int.tryParse(s.trim());
double? _num(String s) => double.tryParse(s.trim());
bool _okMl(int? v) => v != null && v >= 50 && v <= 600;
bool _okHb(double? v) => v != null && v >= 3 && v <= 15;

// ---------------------------------------------------------------- Log transfusion

class LogTransfusionScreen extends StatefulWidget {
  final Patient p;
  const LogTransfusionScreen(this.p, {super.key});
  @override
  State<LogTransfusionScreen> createState() => _LogState();
}

class _LogState extends State<LogTransfusionScreen> {
  DateTime date = DateTime.now();
  late final ml = TextEditingController(text: '${widget.p.volumeMl}');
  final hb = TextEditingController();
  String? unitId;
  bool reaction = false, tried = false;

  @override
  void initState() {
    super.initState();
    final a = store.allocFor(widget.p.id);
    if (a != null && a.status == 'approved') unitId = a.unitId; // the reserved unit, if any
  }

  @override
  Widget build(BuildContext c) {
    final p = widget.p;
    // Only units this patient can safely receive.
    // Skip units already reserved for another patient.
    final heldByOthers = {for (final a in store.allocations) if (a.patientId != p.id && a.unitId != null) a.unitId};
    final safe = store.units.values.where((u) => compatible(p, u) && !heldByOthers.contains(u.id)).toList();
    final mlErr = tried && !_okMl(_int(ml.text)) ? t(c, 'bad_volume') : null;
    final hbErr = tried && !_okHb(_num(hb.text)) ? t(c, 'bad_hb') : null;
    return Scaffold(
      appBar: AppBar(title: Text(t(c, 'log_tx'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 56), children: [
        Row(children: [Blood(p.abo, size: 22), const SizedBox(width: 10), Text(pname(c, p), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))]),
        const SizedBox(height: 20),
        _DateField(date, (d) => setState(() => date = d)),
        const SizedBox(height: 14),
        TextField(controller: ml, keyboardType: TextInputType.number, decoration: _dec(t(c, 'volume_ml'), error: mlErr), onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        TextField(controller: hb, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec(t(c, 'pre_hb'), error: hbErr), onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        DropdownButtonFormField<String?>(
          initialValue: unitId,
          decoration: _dec(t(c, 'unit_used')),
          items: [
            DropdownMenuItem(value: null, child: Text(t(c, 'no_unit_used'))),
            for (final u in safe) DropdownMenuItem(value: u.id, child: Directionality(textDirection: TextDirection.ltr, child: Text('${u.id} · ${u.abo}'))),
          ],
          onChanged: (v) => setState(() => unitId = v),
        ),
        const SizedBox(height: 6),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: reaction, onChanged: (v) => setState(() => reaction = v), title: Text(t(c, 'reaction'))),
        const SizedBox(height: 16),
        FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 52)), onPressed: _save, child: Text(t(c, 'save'))),
      ]),
    );
  }

  void _save() {
    final v = _int(ml.text), h = _num(hb.text);
    if (!_okMl(v) || !_okHb(h)) return setState(() => tried = true);
    store.logTransfusion(widget.p, date, v!, h!, unitId, reaction);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(context, 'saved_tx'))));
  }
}

// ---------------------------------------------------------------- Register patient

class _PastRow {
  DateTime? date;
  final ml = TextEditingController(), hb = TextEditingController();
  bool get valid => date != null && _okMl(_int(ml.text)) && _okHb(_num(hb.text));
}

class RegisterPatientScreen extends StatefulWidget {
  const RegisterPatientScreen({super.key});
  @override
  State<RegisterPatientScreen> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterPatientScreen> {
  static const groups = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'];
  final name = TextEditingController(), age = TextEditingController(), phone = TextEditingController();
  String? abo;
  final pheno = <String, bool?>{for (final a in antigens) a: null}; // null = not set yet
  final antibodies = <String>{};
  bool reaction = false, tried = false;
  final rows = [_PastRow(), _PastRow()];

  @override
  Widget build(BuildContext c) {
    String? req(bool ok) => tried && !ok ? t(c, 'required') : null;
    final phenoOk = pheno.values.every((v) => v != null);
    final rowsOk = rows.where((r) => r.valid).length >= 2;
    return Scaffold(
      appBar: AppBar(title: Text(t(c, 'add_patient'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 56), children: [
        TextField(controller: name, decoration: _dec(t(c, 'full_name'), error: req(name.text.trim().isNotEmpty)), onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: TextField(controller: age, keyboardType: TextInputType.number,
              decoration: _dec(t(c, 'age_years'), error: req((_int(age.text) ?? -1) >= 0 && (_int(age.text) ?? 99) < 19)), onChanged: (_) => setState(() {}))),
          const SizedBox(width: 12),
          Expanded(child: DropdownButtonFormField<String>(
            initialValue: abo,
            decoration: _dec(t(c, 'blood_group'), error: req(abo != null)),
            items: [for (final g in groups) DropdownMenuItem(value: g, child: Directionality(textDirection: TextDirection.ltr, child: Text(g)))],
            onChanged: (v) => setState(() => abo = v),
          )),
        ]),
        SectionLabel(t(c, 'phenotype'), error: tried && !phenoOk ? t(c, 'need_pheno') : null),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [
            for (final a in antigens)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  SizedBox(width: 36, child: Text(a, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                  Expanded(child: SegmentedButton<bool>(
                    emptySelectionAllowed: true,
                    showSelectedIcon: false,
                    segments: [ButtonSegment(value: true, label: Text('$a+')), ButtonSegment(value: false, label: Text('$a−'))],
                    selected: {if (pheno[a] != null) pheno[a]!},
                    onSelectionChanged: (s) => setState(() => pheno[a] = s.isEmpty ? null : s.first),
                  )),
                ]),
              ),
          ]),
        ),
        SectionLabel(t(c, 'known_ab')),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(spacing: 8, children: [
            for (final a in antigens)
              FilterChip(label: Text('anti-$a'), selected: antibodies.contains(a),
                  onSelected: (on) => setState(() => on ? antibodies.add(a) : antibodies.remove(a))),
          ]),
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: reaction, onChanged: (v) => setState(() => reaction = v), title: Text(t(c, 'had_reaction'))),
        SectionLabel(t(c, 'past_tx'), error: tried && !rowsOk ? t(c, 'need_two') : null),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(children: [
              _DateField(r.date, (d) => setState(() => r.date = d)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: r.ml, keyboardType: TextInputType.number, decoration: _dec(t(c, 'volume_ml')), onChanged: (_) => setState(() {}))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: r.hb, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec(t(c, 'pre_hb')), onChanged: (_) => setState(() {}))),
              ]),
            ]),
          ),
        if (rows.length < 3)
          Align(alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(onPressed: () => setState(() => rows.add(_PastRow())), icon: const Icon(Icons.add), label: Text(t(c, 'add_row')))),
        const SizedBox(height: 8),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: _dec(t(c, 'parent_phone'), error: req(phone.text.trim().length >= 10)), onChanged: (_) => setState(() {})),
        const SizedBox(height: 12),
        Text(t(c, 'estimate_note'), style: const TextStyle(fontSize: 12, color: C.mute)),
        const SizedBox(height: 12),
        FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(0, 52)), onPressed: _save, child: Text(t(c, 'register'))),
      ]),
    );
  }

  void _save() {
    final a = _int(age.text);
    final valid = rows.where((r) => r.valid).toList();
    final ok = name.text.trim().isNotEmpty && a != null && a >= 0 && a < 19 && abo != null &&
        pheno.values.every((v) => v != null) && valid.length >= 2 && phone.text.trim().length >= 10;
    if (!ok) return setState(() => tried = true);

    final history = [for (final r in valid) (r.date!, _int(r.ml.text)!, _num(r.hb.text)!)]..sort((x, y) => y.$1.compareTo(x.$1));
    // ponytail: rule-of-thumb risk until the alloimmunization model scores the new patient.
    final high = antibodies.isNotEmpty || reaction;
    final reasons = [if (antibodies.isNotEmpty) 'r_ab', if (reaction) 'r_react', if (!high) 'r_few'];
    final p = Patient(
      'P-${2000 + store.patients.length}', name.text.trim(), name.text.trim(), a, abo!,
      {for (final e in pheno.entries) e.key: e.value!}, antibodies.toList(),
      high ? 'high' : 'low', high ? 0.6 : 0.15, reasons,
      DateTime.now(), 4, 4,
      history.map((h) => h.$2).reduce((x, y) => x + y) ~/ history.length, history.length, history,
      'abu', 'new',
    );
    p.next = history.first.$1.add(Duration(days: meanInterval(p)));
    store.register(p);
    Navigator.pop(context);
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final String? error;
  const SectionLabel(this.text, {this.error, super.key});
  @override
  Widget build(BuildContext c) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          if (error != null) Text(error!, style: const TextStyle(color: C.crimson, fontSize: 13)),
        ]),
      );
}
