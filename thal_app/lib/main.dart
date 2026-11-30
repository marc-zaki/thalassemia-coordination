import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'clinician.dart';
import 'data.dart';
import 'parent.dart';
import 'ui.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (c, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Thalassemia Care',
          theme: theme(),
          locale: store.locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: LiveToasts(child: switch (store.role) {
            'doctor' || 'staff' => ClinicianShell(),
            'parent' => ParentShell(),
            _ => Login(),
          }),
        ),
      );
}

// ponytail: demo login (role picker + fake phone); real JWT/OTP when backend exists.
class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  User user = users.first;
  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: AppBar(actions: [LangButton()]),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const Icon(Icons.water_drop, color: C.crimson, size: 44),
          const SizedBox(height: 12),
          Text(t(c, 'app'), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 28),
          Text(t(c, 'who'), style: const TextStyle(fontSize: 16, color: C.mute)),
          const SizedBox(height: 10),
          for (final r in users)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: user == r ? C.ink : C.line, width: user == r ? 2 : 1)),
                tileColor: Colors.white,
                leading: Icon({'parent': Icons.family_restroom, 'staff': Icons.inventory_2_outlined}[r.role] ?? Icons.medical_services_outlined, color: C.ink),
                title: Text(t(c, r.role), style: const TextStyle(fontSize: 17)),
                subtitle: Text(isAr(c) ? r.ar : r.en),
                onTap: () => setState(() => user = r),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: t(c, 'phone'), hintText: '01x xxxx xxxx', filled: true, fillColor: Colors.white, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
            onPressed: () => store.login(user),
            child: Text(t(c, 'continue'), style: const TextStyle(fontSize: 17)),
          ),
        ]),
      );
}
