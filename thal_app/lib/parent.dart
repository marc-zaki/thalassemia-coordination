import 'package:flutter/material.dart';
import 'clinician.dart' show EventTile;
import 'data.dart';
import 'ui.dart';

class ParentShell extends StatefulWidget {
  const ParentShell({super.key});
  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> {
  int tab = 0;
  @override
  Widget build(BuildContext c) => ListenableBuilder(listenable: store, builder: (c, _) => _build(c));

  Widget _build(BuildContext c) {
    final kids = store.children, p = kids[store.childIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(t(c, 'app'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [LangButton(), IconButton(onPressed: () => store.login(null), icon: const Icon(Icons.logout), tooltip: t(c, 'logout'))],
      ),
      body: Column(children: [
        // Child switcher: one tap, big targets.
        if (kids.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [for (var i = 0; i < kids.length; i++) ButtonSegment(value: i, label: Text(pname(c, kids[i]).split(' ').first, style: const TextStyle(fontSize: 16)))],
              selected: {store.childIndex},
              onSelectionChanged: (s) => store.setChild(s.first),
            ),
          ),
        Expanded(child: [ParentHome(p), BloodCard(p), ParentMessages()][tab]),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined, size: 28), label: t(c, 'home')),
          NavigationDestination(icon: const Icon(Icons.badge_outlined, size: 28), label: t(c, 'blood_card')),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline, size: 28), label: t(c, 'notifications')),
        ],
      ),
    );
  }
}

class ParentHome extends StatelessWidget {
  final Patient p;
  const ParentHome(this.p, {super.key});
  @override
  Widget build(BuildContext c) {
    final a = store.allocFor(p.id);
    final changed = store.events.any((e) => e.type == 'changed' && e.en.contains(p.name));
    // Only say "reserved" when a doctor approved a real unit; everything else is "not reserved yet".
    final reserved = a != null && a.status == 'approved' && a.unitId != null;
    final (label, col, icon) = changed
        ? (t(c, 'changed'), C.amber, Icons.event_repeat)
        : reserved
            ? (t(c, 'reserved'), C.green, Icons.check_circle)
            : (t(c, 'not_reserved'), C.mute, Icons.hourglass_top);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t(c, 'next_tx'), style: const TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text(fdate(c, p.next, day: true), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700, height: 1.2)),
          Text(relDays(c, p.next), style: const TextStyle(color: Colors.white, fontSize: 18)),
          Text(t(c, 'expected_note'), style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 16),
          Row(children: [const Icon(Icons.local_hospital_outlined, color: Colors.white70), const SizedBox(width: 8),
            Expanded(child: Text(bankName(c), style: const TextStyle(color: Colors.white, fontSize: 16)))]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: col, size: 20), const SizedBox(width: 6),
              Text(label, style: TextStyle(color: col, fontWeight: FontWeight.w700, fontSize: 16))]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(children: [const Icon(Icons.badge_outlined, color: C.mute), const SizedBox(width: 8), Text(t(c, 'bring_card'), style: const TextStyle(fontSize: 16))]),
      const SizedBox(height: 24),
      Text(t(c, 'past_visits'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      for (final h in p.history)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
          child: Row(children: [const Icon(Icons.water_drop, color: C.crimson, size: 20), const SizedBox(width: 12),
            Text(fdate(c, h.$1, day: true), style: const TextStyle(fontSize: 16))]),
        ),
    ]);
  }
}

class BloodCard extends StatelessWidget {
  final Patient p;
  const BloodCard(this.p, {super.key});
  @override
  Widget build(BuildContext c) => ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.crimson, width: 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pname(c, p), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            Directionality(textDirection: TextDirection.ltr, child: Text(p.id, style: const TextStyle(color: C.mute))),
            const SizedBox(height: 20),
            Text(t(c, 'blood_group'), style: const TextStyle(color: C.mute)),
            Blood(p.abo, size: 56),
            const SizedBox(height: 12),
            Text(t(c, 'antibodies'), style: const TextStyle(color: C.mute)),
            p.antibodies.isEmpty ? Text(t(c, 'none'), style: const TextStyle(fontSize: 18)) : Blood('anti-${p.antibodies.join(', anti-')}', size: 20),
            const SizedBox(height: 12),
            Directionality(textDirection: TextDirection.ltr, child: Wrap(spacing: 8, children: [
              for (final a in antigens) Chip(label: Text('$a${p.pheno[a]! ? '+' : '−'}', style: const TextStyle(fontWeight: FontWeight.w600))),
            ])),
            if (p.strict) ...[const SizedBox(height: 12), Text(t(c, 'strict'), style: const TextStyle(color: C.crimson, fontWeight: FontWeight.w600))],
          ]),
        ),
        const SizedBox(height: 12),
        Text(t(c, 'show_card'), textAlign: TextAlign.center, style: const TextStyle(color: C.mute, fontSize: 16)),
      ]);
}

class ParentMessages extends StatelessWidget {
  const ParentMessages({super.key});
  @override
  Widget build(BuildContext c) {
    // Own children only, matched by patient id (never by name).
    final ids = store.children.map((k) => k.id).toSet();
    final mine = store.events.where((e) => (e.type == 'changed' || e.type == 'approved') && ids.contains(e.patientId)).toList();
    return mine.isEmpty
        ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(t(c, 'no_msgs'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))))
        : ListView(children: [for (final e in mine) EventTile(e)]);
  }
}
