import 'package:flutter/material.dart';
import 'data.dart';
import 'forms.dart';
import 'ui.dart';

class ClinicianShell extends StatefulWidget {
  const ClinicianShell({super.key});
  @override
  State<ClinicianShell> createState() => _ClinicianShellState();
}

class _ClinicianShellState extends State<ClinicianShell> {
  int tab = 0;
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: store, builder: (c, _) => _build(c));

  Widget _build(BuildContext c) {
    final pending = store.allocations.where((a) => a.status == 'pending').length;
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text([t(c, 'worklist'), t(c, 'inventory'), t(c, 'alerts')][tab], style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('${isAr(c) ? store.user!.ar : store.user!.en} · ${t(c, store.role)}', style: const TextStyle(fontSize: 13, color: C.mute)),
        ]),
        actions: [LangButton(), IconButton(onPressed: () => store.login(null), icon: const Icon(Icons.logout), tooltip: t(c, 'logout'))],
      ),
      body: [Worklist(), InventoryScreen(), AlertsScreen()][tab],
      floatingActionButton: tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: C.ink, foregroundColor: Colors.white,
              onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const RegisterPatientScreen())),
              icon: const Icon(Icons.person_add_alt), label: Text(t(c, 'add_patient')))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: Badge(isLabelVisible: pending > 0, label: Text('$pending'), child: const Icon(Icons.list_alt)), label: t(c, 'worklist')),
          NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), label: t(c, 'inventory')),
          NavigationDestination(icon: const Icon(Icons.notifications_none), label: t(c, 'alerts')),
        ],
      ),
    );
  }
}

class Worklist extends StatelessWidget {
  const Worklist({super.key});
  @override
  Widget build(BuildContext c) {
    final waiting = store.allocations.where((a) => a.status == 'pending').map((a) => store.patient(a.patientId)).toList()
      ..sort((a, b) => priority(store, store.allocFor(b.id)!).compareTo(priority(store, store.allocFor(a.id)!)));
    final due = [...store.patients]..sort((a, b) => a.next.compareTo(b.next));
    return ListView(padding: const EdgeInsets.only(bottom: 96), children: [
      if (waiting.isNotEmpty) SectionTitle('${t(c, store.isDoctor ? 'awaiting' : 'awaiting_doctor')} (${waiting.length})'),
      for (final p in waiting) _Row(p, review: true),
      SectionTitle(t(c, 'due7')),
      for (final p in due) _Row(p),
    ]);
  }
}

String _waited(BuildContext c, int d) => d == 0 ? t(c, 'waiting_0') : d == 1 ? t(c, 'waiting_1') : t(c, 'waiting_days', [d]);

class _Row extends StatelessWidget {
  final Patient p;
  final bool review;
  const _Row(this.p, {this.review = false});
  @override
  Widget build(BuildContext c) {
    final a = store.allocFor(p.id);
    final urgent = p.next.difference(DateTime.now()).inDays < 2;
    return InkWell(
      onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => review ? ReviewScreen(a!) : PatientScreen(p))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: BorderDirectional(
            start: BorderSide(color: urgent ? C.crimson : Colors.transparent, width: 4),
            bottom: const BorderSide(color: C.line),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
        child: Row(children: [
          SizedBox(width: 48, child: Center(child: Blood(p.abo, size: 17))),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pname(c, p), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${t(c, 'next_tx')} ${relDays(c, p.next)} · ${p.volumeMl} ml',
                  style: TextStyle(fontSize: 13, color: urgent ? C.crimson : C.mute)),
              if (review) Text(
                  '${t(c, 'priority', [(priority(store, a!) * 100).round()])} · ${t(c, 'risk_${p.tier}')} · ${_waited(c, DateTime.now().difference(a.createdAt).inDays)}',
                  style: const TextStyle(fontSize: 12, color: C.mute)),
              if (review && a!.unitId == null) Text(t(c, 'no_unit'), style: const TextStyle(fontSize: 13, color: C.crimson, fontWeight: FontWeight.w600)),
              if (store.banks[p.homeBank]!.stale) ...[const SizedBox(height: 4), Freshness(p.homeBank)],
            ]),
          ),
          if (review) const Icon(Icons.chevron_right, color: C.mute) else if (a != null && a.status != 'pending')
            Icon(switch (a.status) { 'approved' => Icons.check_circle, 'rejected' => Icons.cancel, _ => Icons.hourglass_top },
                color: switch (a.status) { 'approved' => C.green, 'rejected' => C.crimson, _ => C.amber }, size: 20)
          else
            TierChip(p.tier),
        ]),
      ),
    );
  }
}

class PatientScreen extends StatelessWidget {
  final Patient p;
  const PatientScreen(this.p, {super.key});
  @override
  Widget build(BuildContext c) {
    final a = store.allocFor(p.id);
    return ListenableBuilder(
      listenable: store,
      builder: (c, _) => Scaffold(
        appBar: AppBar(title: Text(pname(c, p))),
        body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Blood(p.abo, size: 28),
              const SizedBox(width: 12),
              Text('${t(c, 'age', [p.age])} · ${p.id}', style: const TextStyle(color: C.mute)),
              const Spacer(),
              TierChip(p.tier),
            ]),
          ),
          if (p.strict) _Banner(t(c, 'strict')),
          SectionTitle(t(c, 'next_tx')),
          PredictionCard(p),
          SectionTitle(t(c, 'why_risk')),
          _Box(children: [
            Row(children: [
              Text('${(p.risk * 100).round()}%', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: tierColor(p.tier))),
              const SizedBox(width: 12),
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: p.risk, minHeight: 6, color: tierColor(p.tier), backgroundColor: C.line))),
            ]),
            const SizedBox(height: 12),
            for (final r in p.reasons)
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
                const Icon(Icons.circle, size: 6, color: C.mute), const SizedBox(width: 10), Text(t(c, r)),
              ])),
            const Divider(height: 20),
            Row(children: [
              Text('${t(c, 'antibodies')}: ', style: const TextStyle(color: C.mute)),
              p.antibodies.isEmpty ? Text(t(c, 'none')) : Blood('anti-${p.antibodies.join(', anti-')}', size: 14),
            ]),
          ]),
          if (a != null) ...[
            SectionTitle(t(c, 'proposed')),
            _Box(children: [
              if (a.unitId == null)
                Text(t(c, 'no_unit'), style: const TextStyle(color: C.crimson, fontWeight: FontWeight.w600))
              else
                MatchStrip(p, store.units[a.unitId]!),
              const SizedBox(height: 12),
              Row(children: [
                Blood(a.unitId ?? '—', size: 14),
                const Spacer(),
                Text(t(c, a.status), style: TextStyle(color: {'pending': C.amber, 'approved': C.green, 'rejected': C.crimson}[a.status] ?? C.amber, fontWeight: FontWeight.w600)),
              ]),
              if (a.decidedBy != null) Padding(padding: const EdgeInsets.only(top: 6),
                  child: Text(t(c, 'by', [t(c, a.status), isAr(c) ? a.decidedBy!.ar : a.decidedBy!.en, ftime(a.decidedAt!)]), style: const TextStyle(color: C.mute, fontSize: 13))),
              if (a.comment.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('“${a.comment}”', style: const TextStyle(color: C.mute))),
              if (a.status == 'pending') ...[
                const SizedBox(height: 12),
                FilledButton(onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ReviewScreen(a))), child: Text(t(c, 'review'))),
              ],
            ]),
          ],
          SectionTitle(t(c, 'history')),
          _Box(children: [
            HbChart(p), const SizedBox(height: 8), for (final h in p.history) _hist(c, h),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => LogTransfusionScreen(p))),
              icon: const Icon(Icons.water_drop_outlined), label: Text(t(c, 'log_tx'))),
          ]),
        ]),
      ),
    );
  }

  Widget _hist(BuildContext c, (DateTime, int, double) h) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Text(fdate(c, h.$1)), const Spacer(), Text('${h.$2} ml   ·   Hb ${h.$3}', style: const TextStyle(color: C.mute))]),
      );
}

class PredictionCard extends StatelessWidget {
  final Patient p;
  const PredictionCard(this.p, {super.key});
  @override
  Widget build(BuildContext c) {
    final from = p.next.subtract(Duration(days: p.early)), to = p.next.add(Duration(days: p.late));
    final total = (p.early + p.late).toDouble();
    return _Box(children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(fdate(c, p.next, day: true), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const Spacer(),
        Text('${t(c, 'volume')} ${p.volumeMl} ml', style: const TextStyle(color: C.mute)),
      ]),
      const SizedBox(height: 14),
      // Range bar with predicted dot
      LayoutBuilder(builder: (c, box) => SizedBox(height: 14, child: Stack(children: [
            Positioned.fill(top: 5, bottom: 5, child: Container(decoration: BoxDecoration(color: C.ink.withValues(alpha: .12), borderRadius: BorderRadius.circular(4)))),
            PositionedDirectional(start: box.maxWidth * p.early / total - 7, child: Container(width: 14, height: 14,
                decoration: BoxDecoration(color: C.ink, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
          ]))),
      const SizedBox(height: 6),
      Row(children: [Text(fdate(c, from), style: const TextStyle(fontSize: 12, color: C.mute)), const Spacer(), Text(fdate(c, to), style: const TextStyle(fontSize: 12, color: C.mute))]),
      const SizedBox(height: 10),
      Text(t(c, 'range', [fdate(c, from), fdate(c, to)])),
      Text(t(c, 'based_on', [p.basedOn]), style: const TextStyle(color: C.mute, fontSize: 13)),
      if (p.basedOn < 3) Padding(padding: const EdgeInsets.only(top: 6),
          child: Row(children: [const Icon(Icons.info_outline, size: 16, color: C.amber), const SizedBox(width: 6), Text(t(c, 'low_conf'), style: const TextStyle(color: C.amber, fontSize: 13))])),
    ]);
  }
}

class HbChart extends StatelessWidget {
  final Patient p;
  const HbChart(this.p, {super.key});
  @override
  Widget build(BuildContext c) => SizedBox(height: 70, child: CustomPaint(size: Size.infinite, painter: _HbPainter(p.history.reversed.map((h) => h.$3).toList())));
}

class _HbPainter extends CustomPainter {
  final List<double> v;
  _HbPainter(this.v);
  @override
  void paint(Canvas cv, Size s) {
    if (v.length < 2) return;
    double y(double x) => s.height - (x - 7) / 2.5 * s.height;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final pt = Offset(s.width * i / (v.length - 1), y(v[i]));
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      cv.drawCircle(pt, 3.5, Paint()..color = C.ink);
    }
    cv.drawPath(path, Paint()..color = C.ink..style = PaintingStyle.stroke..strokeWidth = 2);
    cv.drawLine(Offset(0, y(9)), Offset(s.width, y(9)), Paint()..color = C.green.withValues(alpha: .5)..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_) => true;
}

class ReviewScreen extends StatefulWidget {
  final Allocation a;
  const ReviewScreen(this.a, {super.key});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final comment = TextEditingController();
  String? error;

  @override
  Widget build(BuildContext c) {
    final a = widget.a, p = store.patient(a.patientId);
    if (a.unitId == null) return _noMatch(c, a, p);
    final u = store.units[a.unitId]!;
    // Only offer units that are actually safe; never trust the candidate list blindly.
    final others = a.candidates.where((id) => id != a.unitId).map((id) => store.units[id]!).where((o) => compatible(p, o));
    return Scaffold(
      appBar: AppBar(title: Text(t(c, 'review'))),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [
          Blood(p.abo, size: 22), const SizedBox(width: 10),
          Expanded(child: Text(pname(c, p), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
          TierChip(p.tier),
        ])),
        if (p.strict) _Banner(t(c, 'strict')),
        SectionTitle(t(c, 'proposed')),
        _Box(children: [
          MatchStrip(p, u),
          const SizedBox(height: 14),
          Text(t(c, 'why_unit'), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          _why(Icons.verified_outlined, p.strict ? t(c, 'strict') : 'ABO / Rh / K', C.green),
          _why(Icons.place_outlined, t(c, 'home_bank'), C.ink),
          _why(Icons.schedule, t(c, 'expires', [u.expiryDays]), u.expiryDays < 7 ? C.amber : C.ink),
          const SizedBox(height: 4),
          Row(children: [Blood(u.id, size: 13), const SizedBox(width: 8), Text(bname(c, u.bank), style: const TextStyle(color: C.mute, fontSize: 13))]),
          const SizedBox(height: 4),
          Freshness(u.bank),
        ]),
        if (others.isNotEmpty) ...[
          SectionTitle(t(c, 'others')),
          for (final o in others)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Column(children: [
                MatchStrip(p, o),
                Row(children: [
                  Text('${bname(c, o.bank)} · ${t(c, 'expires', [o.expiryDays])}', style: const TextStyle(fontSize: 12, color: C.mute)),
                  const Spacer(),
                  TextButton(onPressed: store.isDoctor ? () => setState(() => a.unitId = o.id) : null, child: Text(t(c, 'use_this'))),
                ]),
              ]),
            ),
        ],
        if (!store.isDoctor)
          _Banner(t(c, 'only_doctor'))
        else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: TextField(
            controller: comment,
            maxLines: 2,
            onChanged: (_) { if (error != null) setState(() => error = null); },
            decoration: InputDecoration(labelText: t(c, 'comment'), errorText: error, filled: true, fillColor: Colors.white, border: const OutlineInputBorder()),
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 0), child: Text(t(c, 'suggestion'), style: const TextStyle(fontSize: 12, color: C.mute))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(children: [
            Expanded(child: OutlinedButton(
              style: OutlinedButton.styleFrom(foregroundColor: C.crimson, minimumSize: const Size(0, 50)),
              onPressed: () => _decide(false), child: Text(t(c, 'reject')))),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.crimson, minimumSize: const Size(0, 50)),
              onPressed: () => _decide(true), child: Text(t(c, 'approve')))),
          ]),
        ),
        ],
        const SizedBox(height: 40),
      ]),
    );
  }

  Widget _noMatch(BuildContext c, Allocation a, Patient p) {
    final avoid = antigens.where((ag) => !p.pheno[ag]! && (p.strict || ag == 'K' || p.antibodies.contains(ag))).map((ag) => '$ag−');
    final need = '${p.abo} ${avoid.join(' ')}';
    Widget action(String key, IconData icon, bool primary) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: (primary ? FilledButton.icon : OutlinedButton.icon)(
          style: primary ? FilledButton.styleFrom(backgroundColor: C.crimson, minimumSize: const Size(0, 50)) : OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
          onPressed: () { store.noMatch(a, key == 'request_recall' ? 'recall' : 'waitlist'); Navigator.pop(c); },
          icon: Icon(icon), label: Text(t(c, key))));
    return Scaffold(
      appBar: AppBar(title: Text(t(c, 'review'))),
      body: ListView(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [
          Blood(p.abo, size: 22), const SizedBox(width: 10),
          Expanded(child: Text(pname(c, p), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
          TierChip(p.tier),
        ])),
        if (p.strict) _Banner(t(c, 'strict')),
        _Box(children: [
          const Icon(Icons.inventory_2_outlined, color: C.crimson, size: 32),
          const SizedBox(height: 8),
          Text(t(c, 'no_unit'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: C.crimson)),
          const SizedBox(height: 6),
          Text(t(c, 'no_unit_body')),
          const SizedBox(height: 10),
          Row(children: [Text('${t(c, 'needed')}: ', style: const TextStyle(color: C.mute)), Blood(need, size: 17)]),
          const SizedBox(height: 6),
          Text('${t(c, 'next_tx')} ${relDays(c, p.next)}', style: const TextStyle(color: C.mute)),
        ]),
        action('request_recall', Icons.campaign_outlined, true),
        action('add_waitlist', Icons.playlist_add, false),
      ]),
    );
  }

  Widget _why(IconData i, String s, Color col) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [Icon(i, size: 18, color: col), const SizedBox(width: 8), Expanded(child: Text(s))]));

  Future<void> _decide(bool approve) async {
    if (!approve && comment.text.trim().isEmpty) {
      setState(() => error = t(context, 'need_comment'));
      return;
    }
    if (approve) {
      // Explicit confirmation: the doctor sees exactly which unit gets reserved for whom.
      final p = store.patient(widget.a.patientId);
      final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
        title: Text(t(c, 'confirm_title')),
        content: Text(t(c, 'confirm_body', [widget.a.unitId!, pname(c, p)])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t(c, 'cancel'))),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: C.crimson), onPressed: () => Navigator.pop(c, true), child: Text(t(c, 'approve'))),
        ],
      ));
      if (ok != true || !mounted) return;
    }
    store.decide(widget.a, approve, comment.text.trim());
    if (mounted) Navigator.pop(context);
  }
}

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});
  @override
  Widget build(BuildContext c) => ListView(children: [
        for (final e in store.banks.entries) ...[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 6),
            child: Row(children: [
              Expanded(child: Text(isAr(c) ? e.value.nameAr : e.value.name, style: const TextStyle(fontWeight: FontWeight.w600))),
              Freshness(e.key),
            ]),
          ),
          for (final u in store.units.values.where((u) => u.bank == e.key))
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(children: [
                SizedBox(width: 48, child: Center(child: Blood(u.abo))),
                Directionality(textDirection: TextDirection.ltr, child: Text(
                    antigens.map((a) => u.pheno[a]! ? a : '').where((s) => s.isNotEmpty).join(' '),
                    style: const TextStyle(color: C.mute))),
                const Spacer(),
                Text(t(c, 'expires', [u.expiryDays]), style: TextStyle(fontSize: 12, color: u.expiryDays < 7 ? C.amber : C.mute)),
              ]),
            ),
          if (!store.units.values.any((u) => u.bank == e.key))
            Padding(padding: const EdgeInsetsDirectional.only(start: 20), child: Text(t(c, 'missing'), style: const TextStyle(color: C.amber))),
        ],
      ]);
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});
  @override
  Widget build(BuildContext c) => store.events.isEmpty && store.audit.isEmpty
      ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(t(c, 'no_alerts'), textAlign: TextAlign.center)))
      : ListView(children: [
          for (final e in store.events) EventTile(e),
          if (store.audit.isNotEmpty) SectionTitle(t(c, 'activity')),
          for (final a in store.audit)
            Container(
              decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: C.line))),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${t(c, a.action)} · ${pname(c, store.patient(a.patientId))}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (a.detail.isNotEmpty) Directionality(textDirection: TextDirection.ltr, child: Text(a.detail, style: const TextStyle(color: C.mute, fontSize: 13))),
                  Text(isAr(c) ? a.who.ar : a.who.en, style: const TextStyle(color: C.mute, fontSize: 13)),
                ])),
                Text(ftime(a.at), style: const TextStyle(color: C.mute, fontSize: 12)),
              ]),
            ),
        ]);
}

class EventTile extends StatelessWidget {
  final AppEvent e;
  const EventTile(this.e, {super.key});
  @override
  Widget build(BuildContext c) {
    final (icon, col) = switch (e.type) {
      'shortage' => (Icons.warning_amber, C.crimson),
      'approved' => (Icons.check_circle_outline, C.green),
      'rejected' => (Icons.cancel_outlined, C.crimson),
      'changed' => (Icons.event, C.amber),
      _ => (Icons.inventory_2_outlined, C.ink),
    };
    final m = DateTime.now().difference(e.at).inMinutes;
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: C.line))),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Icon(icon, color: col), const SizedBox(width: 14),
        Expanded(child: Text(isAr(c) ? e.ar : e.en)),
        Text(isAr(c) ? 'منذ $m د' : '${m}m', style: const TextStyle(color: C.mute, fontSize: 12)),
      ]),
    );
  }
}

class _Box extends StatelessWidget {
  final List<Widget> children;
  const _Box({required this.children});
  @override
  Widget build(BuildContext c) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children));
}

class _Banner extends StatelessWidget {
  final String text;
  const _Banner(this.text);
  @override
  Widget build(BuildContext c) => Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: C.crimson.withValues(alpha: .07), borderRadius: BorderRadius.circular(8)),
      child: Row(children: [const Icon(Icons.shield_outlined, color: C.crimson, size: 20), const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(color: C.crimson, fontWeight: FontWeight.w600)))]));
}
