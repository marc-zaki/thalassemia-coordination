// Strings (en/ar), theme tokens and shared widgets.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data.dart';

class C {
  static const ink = Color(0xFF1B2340), paper = Color(0xFFF6F7FA), crimson = Color(0xFFB3123E),
      amber = Color(0xFFC98A12), green = Color(0xFF1F7A5C), line = Color(0xFFDDE1EA), mute = Color(0xFF6B7390);
}

const _s = <String, (String, String)>{
  'app': ('Thalassemia Care', 'رعاية الثلاسيميا'),
  'who': ('Who is using the app?', 'من يستخدم التطبيق؟'),
  'clinician': ('Doctor or blood bank staff', 'طبيب أو موظف بنك دم'),
  'parent': ('Parent', 'ولي أمر'),
  'continue': ('Continue', 'متابعة'),
  'phone': ('Phone number', 'رقم الهاتف'),
  'worklist': ('Worklist', 'قائمة العمل'),
  'inventory': ('Inventory', 'المخزون'),
  'alerts': ('Alerts', 'التنبيهات'),
  'due7': ('Due in the next 7 days', 'مستحقون خلال ٧ أيام'),
  'awaiting': ('Waiting for your approval', 'بانتظار موافقتك'),
  'in_days': ('in %d days', 'بعد %d أيام'),
  'tomorrow': ('tomorrow', 'غدًا'),
  'risk_low': ('Low risk', 'خطورة منخفضة'),
  'risk_medium': ('Medium risk', 'خطورة متوسطة'),
  'risk_high': ('High risk', 'خطورة عالية'),
  'strict': ('Extended antigen matching required', 'يلزم توافق موسّع للمستضدات'),
  'next_tx': ('Next transfusion', 'النقل القادم'),
  'range': ('Likely between %s and %s', 'غالبًا بين %s و %s'),
  'based_on': ('Based on the last %d transfusions', 'بناءً على آخر %d عمليات نقل'),
  'low_conf': ('Limited history, treat as a rough estimate', 'سجل قصير، التقدير تقريبي'),
  'volume': ('Volume', 'الحجم'),
  'why_risk': ('Why this risk level', 'سبب مستوى الخطورة'),
  'r_ab': ('Already has antibodies', 'لديه أجسام مضادة بالفعل'),
  'r_many': ('Many transfusions so far', 'عدد كبير من عمليات النقل'),
  'r_react': ('Had a reaction before', 'حدث تفاعل سابق'),
  'r_spleen': ('Spleen removed', 'تم استئصال الطحال'),
  'r_few': ('Few transfusions, no antibodies', 'عمليات نقل قليلة، بلا أجسام مضادة'),
  'r_rare': ('Rare phenotype (B−)', 'نمط نادر (B−)'),
  'antibodies': ('Antibodies', 'الأجسام المضادة'),
  'none': ('None', 'لا يوجد'),
  'history': ('History', 'السجل'),
  'review': ('Review blood unit', 'مراجعة وحدة الدم'),
  'proposed': ('Proposed unit', 'الوحدة المقترحة'),
  'why_unit': ('Why this unit', 'سبب اختيار الوحدة'),
  'home_bank': ('In stock at this bank', 'متوفرة في مخزون هذا البنك'),
  'expires': ('Expires in %d days', 'تنتهي صلاحيتها بعد %d يومًا'),
  'others': ('Other compatible units', 'وحدات متوافقة أخرى'),
  'use_this': ('Use this', 'استخدم هذه'),
  'comment': ('Comment (required to reject)', 'تعليق (مطلوب عند الرفض)'),
  'approve': ('Approve', 'موافقة'),
  'reject': ('Reject', 'رفض'),
  'approved': ('Approved', 'تمت الموافقة'),
  'rejected': ('Rejected', 'مرفوض'),
  'pending': ('Pending', 'قيد الانتظار'),
  'suggestion': ('This is a suggestion. The doctor makes the final decision.', 'هذا اقتراح، والقرار النهائي للطبيب.'),
  'synced': ('Updated %s', 'آخر تحديث %s'),
  'stale': ('No update for %d hours', 'لا تحديث منذ %d ساعة'),
  'paper': ('Paper-based', 'ورقي'),
  'units': ('units', 'وحدات'),
  'no_alerts': ('Nothing new. New shortages and decisions appear here.', 'لا جديد. ستظهر هنا حالات النقص والقرارات.'),
  'no_msgs': ('No messages yet. Appointment changes will appear here.', 'لا رسائل بعد. ستظهر هنا أي تغييرات في المواعيد.'),
  'in_2': ('in 2 days', 'بعد يومين'),
  'reserved': ('Blood reserved', 'تم حجز الدم'),
  'not_reserved': ('Blood not reserved yet', 'لم يُحجز الدم بعد'),
  'no_unit': ('No compatible unit in stock', 'لا توجد وحدة متوافقة في المخزون'),
  'no_unit_body': ('Nothing in this bank\'s stock is safe for this patient.', 'لا شيء في مخزون البنك آمن لهذا المريض.'),
  'needed': ('Needed', 'المطلوب'),
  'add_waitlist': ('Add to waitlist', 'إضافة إلى قائمة الانتظار'),
  'request_recall': ('Request donor recall', 'طلب استدعاء متبرعين'),
  'waitlist': ('On waitlist', 'في قائمة الانتظار'),
  'recall': ('Donors recalled', 'تم استدعاء متبرعين'),
  'log_tx': ('Log transfusion', 'تسجيل نقل دم'),
  'tx_date': ('Date given', 'تاريخ النقل'),
  'volume_ml': ('Volume (ml)', 'الحجم (مل)'),
  'pre_hb': ('Hb before (g/dL)', 'الهيموجلوبين قبل النقل (g/dL)'),
  'unit_used': ('Unit used', 'الوحدة المستخدمة'),
  'no_unit_used': ('Not from this bank\'s stock', 'ليست من مخزون البنك'),
  'reaction': ('Reaction during transfusion', 'حدث تفاعل أثناء النقل'),
  'save': ('Save', 'حفظ'),
  'saved_tx': ('Transfusion logged', 'تم تسجيل النقل'),
  'bad_volume': ('Enter 50–600 ml', 'أدخل من 50 إلى 600 مل'),
  'bad_hb': ('Enter 3–15 g/dL', 'أدخل من 3 إلى 15 g/dL'),
  'add_patient': ('Add patient', 'إضافة مريض'),
  'full_name': ('Full name', 'الاسم الكامل'),
  'age_years': ('Age (years)', 'العمر (سنوات)'),
  'phenotype': ('Antigen phenotype', 'نمط المستضدات'),
  'known_ab': ('Known antibodies', 'الأجسام المضادة المعروفة'),
  'had_reaction': ('Has had a transfusion reaction', 'حدث له تفاعل نقل دم سابقًا'),
  'past_tx': ('Last transfusions (at least 2)', 'آخر عمليات النقل (اثنتان على الأقل)'),
  'add_row': ('Add another', 'إضافة أخرى'),
  'parent_phone': ('Parent phone', 'هاتف ولي الأمر'),
  'register': ('Register patient', 'تسجيل المريض'),
  'required': ('Required', 'مطلوب'),
  'pick_date': ('Pick date', 'اختر التاريخ'),
  'need_two': ('Add at least 2 past transfusions with date, volume and Hb', 'أضف عمليتي نقل سابقتين على الأقل بالتاريخ والحجم والهيموجلوبين'),
  'need_pheno': ('Set every antigen to + or −', 'حدد كل مستضد بـ + أو −'),
  'estimate_note': ('Risk and next date are estimates until the model runs', 'الخطورة والموعد القادم تقديريان حتى يعمل النموذج'),
  'doctor': ('Doctor', 'طبيب'),
  'staff': ('Blood bank staff', 'موظف بنك الدم'),
  'only_doctor': ('Only a doctor can approve or reject this unit.', 'الموافقة أو الرفض للطبيب فقط.'),
  'confirm_title': ('Approve this unit?', 'الموافقة على هذه الوحدة؟'),
  'confirm_body': ('%s for %s. The unit will be reserved for this patient.', '%s لـ %s. سيتم حجز الوحدة لهذا المريض.'),
  'cancel': ('Cancel', 'إلغاء'),
  'by': ('%s by %s at %s', '%s بواسطة %s الساعة %s'),
  'activity': ('Activity log', 'سجل النشاط'),
  'logged': ('Transfusion logged', 'تم تسجيل نقل'),
  'registered': ('Patient registered', 'تم تسجيل مريض'),
  'priority': ('Priority %d', 'الأولوية %d'),
  'waiting_days': ('waiting %d days', 'بالانتظار %d أيام'),
  'waiting_1': ('waiting 1 day', 'بالانتظار يومًا واحدًا'),
  'waiting_0': ('new today', 'جديد اليوم'),
  'awaiting_doctor': ('Waiting for a doctor', 'بانتظار الطبيب'),
  'legend': ('Shows the unit\'s antigens. ✓ safe · ✗ not safe · – not required for this patient', 'يعرض مستضدات الوحدة. ✓ آمن · ✗ غير آمن · – غير مطلوب لهذا المريض'),
  'risk_label': ('chance of developing new antibodies', 'احتمال تكوين أجسام مضادة جديدة'),
  'expected_note': ('Expected date. The hospital will confirm.', 'موعد متوقع، وسيؤكده المستشفى.'),
  'hello': ('Hello', 'أهلًا'),
  'all_good': ('All set', 'كل شيء جاهز'),
  'changed': ('Date changed', 'تغيّر الموعد'),
  'waiting_blood': ('Blood being prepared', 'جاري تجهيز الدم'),
  'bring_card': ('Bring the blood card with you', 'أحضر بطاقة الدم معك'),
  'blood_card': ('Blood card', 'بطاقة الدم'),
  'show_card': ('Show this card at any hospital', 'اعرض هذه البطاقة في أي مستشفى'),
  'blood_group': ('Blood group', 'فصيلة الدم'),
  'notifications': ('Messages', 'الرسائل'),
  'home': ('Home', 'الرئيسية'),
  'past_visits': ('Past visits', 'الزيارات السابقة'),
  'language': ('العربية', 'English'),
  'logout': ('Switch user', 'تغيير المستخدم'),
  'missing': ('Data may be missing', 'قد تكون البيانات ناقصة'),
  'age': ('%d years', '%d سنوات'),
  'saved_decision': ('Decision saved', 'تم حفظ القرار'),
  'need_comment': ('Write why you are rejecting this unit', 'اكتب سبب رفض هذه الوحدة'),
};

bool isAr(BuildContext c) => store.locale.languageCode == 'ar';
String t(BuildContext c, String k, [List<Object> a = const []]) {
  var s = isAr(c) ? _s[k]!.$2 : _s[k]!.$1;
  for (final v in a) {
    s = s.replaceFirst(RegExp(r'%[ds]'), '$v');
  }
  return s;
}

String pname(BuildContext c, Patient p) => isAr(c) ? p.nameAr : p.name;
String bankName(BuildContext c) => isAr(c) ? store.bank.nameAr : store.bank.name;

const _mEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _mAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const _dEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _dAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
String fdate(BuildContext c, DateTime d, {bool day = false}) {
  final m = isAr(c) ? _mAr[d.month - 1] : _mEn[d.month - 1];
  final w = isAr(c) ? _dAr[d.weekday - 1] : _dEn[d.weekday - 1];
  return day ? '$w ${d.day} $m' : '${d.day} $m';
}

String ftime(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String relDays(BuildContext c, DateTime d) {
  final n = d.difference(DateTime.now()).inHours ~/ 24 + 1;
  return n <= 1 ? t(c, 'tomorrow') : n == 2 ? t(c, 'in_2') : t(c, 'in_days', [n]);
}

ThemeData theme() {
  return ThemeData(
    fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,
    colorScheme: ColorScheme.fromSeed(seedColor: C.ink, primary: C.ink, error: C.crimson, surface: Colors.white),
    scaffoldBackgroundColor: C.paper,
    dividerColor: C.line,
    appBarTheme: const AppBarTheme(backgroundColor: C.paper, foregroundColor: C.ink, elevation: 0, scrolledUnderElevation: 0),
  );
}

Color tierColor(String tier) => {'high': C.crimson, 'medium': C.amber, 'low': C.green}[tier]!;

class TierChip extends StatelessWidget {
  final String tier;
  const TierChip(this.tier, {super.key});
  @override
  Widget build(BuildContext c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: tierColor(tier).withValues(alpha: .1), borderRadius: BorderRadius.circular(20)),
        child: Text(t(c, 'risk_$tier'), style: TextStyle(color: tierColor(tier), fontWeight: FontWeight.w600, fontSize: 13)),
      );
}

/// LTR-isolated blood group text (keeps "O+" readable inside Arabic).
class Blood extends StatelessWidget {
  final String text;
  final double size;
  const Blood(this.text, {this.size = 15, super.key});
  @override
  Widget build(BuildContext c) => Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: C.ink)));
}

/// Signature element: blood-bag-label style antigen match strip.
class MatchStrip extends StatelessWidget {
  final Patient p;
  final Unit u;
  final bool legend;
  const MatchStrip(this.p, this.u, {this.legend = false, super.key});
  @override
  Widget build(BuildContext c) {
    Widget cell(String label, String st) {
      final col = {'ok': C.green, 'bad': C.crimson, 'na': C.mute}[st]!;
      return Expanded(
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: st == 'na' ? Colors.white : col.withValues(alpha: .08),
            border: Border.all(color: st == 'na' ? C.line : col.withValues(alpha: .5)),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: col, fontSize: 15)),
            Icon(st == 'ok' ? Icons.check : st == 'bad' ? Icons.close : Icons.remove, size: 16, color: col),
          ]),
        ),
      );
    }

    // Each cell names the unit's antigen with its sign (C− = unit lacks C); the icon says if that's safe.
    final strip = Directionality(
      textDirection: TextDirection.ltr,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Row(children: [
          cell(u.abo, aboOk(p, u) ? 'ok' : 'bad'),
          for (final a in antigens) cell('$a${u.pheno[a]! ? '+' : '−'}', cellStatus(p, u, a)),
        ]),
      ),
    );
    if (!legend) return strip;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      strip,
      const SizedBox(height: 6),
      Text(t(c, 'legend'), style: const TextStyle(fontSize: 12, color: C.mute)),
    ]);
  }
}

/// Amber freshness note for late / missing bank data.
class Freshness extends StatelessWidget {
  const Freshness({super.key});
  @override
  Widget build(BuildContext c) {
    final b = store.bank;
    final col = b.stale ? C.amber : C.mute;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(b.stale ? Icons.cloud_off : Icons.sync, size: 14, color: col),
      const SizedBox(width: 4),
      Text(b.stale ? t(c, 'stale', [b.hoursSinceSync]) : t(c, 'synced', [isAr(c) ? 'منذ ${b.hoursSinceSync} س' : '${b.hoursSinceSync}h ago']),
          style: TextStyle(fontSize: 12, color: col)),
      if (b.paper) Text('  ·  ${t(c, 'paper')}', style: TextStyle(fontSize: 12, color: col)),
    ]);
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext c) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 8),
      child: Text(text, style: const TextStyle(fontSize: 14, color: C.mute, fontWeight: FontWeight.w600)));
}

class LangButton extends StatelessWidget {
  const LangButton({super.key});
  @override
  Widget build(BuildContext c) =>
      TextButton(onPressed: () => store.setLocale(isAr(c) ? 'en' : 'ar'), child: Text(t(c, 'language')));
}

/// Shows live socket events as a snackbar on any screen.
class LiveToasts extends StatefulWidget {
  final Widget child;
  const LiveToasts({required this.child, super.key});
  @override
  State<LiveToasts> createState() => _LiveToastsState();
}

class _LiveToastsState extends State<LiveToasts> {
  AppEvent? seen;
  @override
  void initState() {
    super.initState();
    seen = store.lastEvent;
    store.addListener(_on);
  }

  void _on() {
    final e = store.lastEvent;
    if (e == null || e == seen || !mounted) return;
    seen = e;
    // Parents only hear about their own children.
    if (store.role == 'parent' && (!{'changed', 'approved'}.contains(e.type) || !store.children.any((k) => k.id == e.patientId))) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: e.type == 'shortage' ? C.crimson : C.ink,
      content: Text(isAr(context) ? e.ar : e.en),
    ));
  }

  @override
  void dispose() {
    store.removeListener(_on);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => widget.child;
}
