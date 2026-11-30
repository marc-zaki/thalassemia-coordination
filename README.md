# Thalassemia Care: Coordination Frontend

Graduation project frontend for coordinating blood transfusions for children with thalassemia in Egypt. It has two parts:

| Folder | What it is | Who uses it |
|---|---|---|
| `thal_app/` | Flutter mobile app (iOS) | Doctors, blood bank staff, and parents |
| `admin_dashboard/` | React (Vite) web dashboard | Admins |

Both run on **mock data** with a **simulated real-time feed**. There is no backend yet.

**Scope: one blood bank.** In Egypt, stock can't be shared between blood banks, so the system covers a single bank (mock: Abu El-Reesh). Matching only uses that bank's units. When no compatible unit is in stock, the shortage is solved by recalling donors with a matching phenotype, not by borrowing from another bank.

## Run it

**Mobile app** (needs Flutter and Xcode with an iOS simulator):
```bash
cd thal_app
flutter pub get
flutter run
```

**Admin dashboard** (needs Node 18+):
```bash
cd admin_dashboard
npm install
npm run dev
```
Then open http://localhost:5173.

## Demo accounts and roles

The login screen lists three mock accounts. Any phone number works, because sign-in is a demo.

| Account | Role | Can |
|---|---|---|
| Dr. Hala Mostafa | Doctor | Everything staff can, plus **approve or reject** blood units and swap to another unit |
| Ahmed Saeed | Blood bank staff | View worklist and inventory, log transfusions, register patients, request donor recall or waitlist. Cannot approve. |
| Mariam & Salma's parent | Parent | See only their own two children: next visit, reservation status, blood card, messages |

The doctor-only rule is enforced in `Store.decide()`, not just hidden in the UI.

## Screens

**Clinician**
- **Worklist:** units waiting for approval first, ranked by a priority score (urgency 50%, risk 30%, wait time 20%) with the reasons shown, e.g. *Priority 72 · High risk · waiting 3 days*. Patients due within 2 days get a crimson edge. An **Add patient** button opens the onboarding form.
- **Patient profile:** predicted next transfusion with its early/late range, risk score with the reasons in plain words, antibodies, Hb history, who approved the unit and when, and a **Log transfusion** button.
- **Review blood unit:** the proposed unit as an antigen match strip (ABO · C · c · E · e · K). It shows why the unit was chosen (matching, in stock here, expiry) and the other units that are **actually safe** for this patient; incompatible units are never listed. The doctor can **approve** (after a confirm dialog naming the unit and patient) or **reject with a required comment**.
- **No compatible unit in stock:** shows the phenotype needed and offers **Request donor recall** or **Add to waitlist**.
- **Log transfusion:** date, volume (50–600 ml), Hb before (3–15 g/dL), unit used (only safe units not reserved for someone else), reaction. Updates history, removes the unit from stock and recalculates the next date.
- **Add patient (cold-start onboarding):** name, age, blood group, C/c/E/e/K each set to + or − (required), known antibodies, past reactions, last 2–3 transfusions, parent phone.
- **Inventory:** this bank's units, with when the stock was last updated. Late or missing reports are flagged.
- **Alerts:** shortages, decisions and appointment changes, plus an **Activity log**: every approval, rejection, recall, waitlisting, logged transfusion and registration with who did it and when.

**Parent** (simplified: large text, one main action per screen)
- **Home:** next transfusion date, hospital, and a status: *Blood reserved* only when a doctor approved a real unit, otherwise *Blood not reserved yet*, or *Date changed*. A child switcher appears when the account has more than one child.
- **Blood card:** blood group, antibodies and antigen profile, to show at any hospital.
- **Messages:** appointment changes and approvals.

**Admin dashboard**
- **Overview:** key numbers, stock by blood group (Kell-negative count, safe level, units expiring soon), and a live updates feed.
- **Shortages:** queue with *Call matched donors* / *Mark resolved*.
- **Demand forecast:** this bank's expected demand for 8 weeks with a likely range, compared against average weekly donations, to time donor drives.
- **Decisions log:** who approved or rejected what, with their comments. (Static mock: it isn't connected to the app's activity log until there's a shared backend.)

## Arabic and English
- Both apps default to **Arabic (RTL)**. A button switches to English.
- Blood groups and antigen labels (O+, K−) always read left to right, even inside Arabic text.
- Font: IBM Plex Sans Arabic, which covers both scripts.

## How the mocks work (and what to swap later)

| Mock | File | Replace with |
|---|---|---|
| Patients, units, banks, allocations | `thal_app/lib/data.dart` (`Store`) | REST calls to the Node API |
| Fake Socket.IO events (every 40 s) | `Store.startSocket()` in `data.dart` | `socket_io_client` listeners |
| Dashboard data and live feed (every 20 s) | top of `admin_dashboard/src/App.jsx` | `fetch` + `socket.io-client` |
| Login and roles | `users` in `data.dart`, `Login` in `main.dart` | JWT / OTP endpoint with role claims |
| Activity log | `Store.audit` in `data.dart` | Server-side audit table |
| Queue priority | `priority()` in `data.dart` | Score from the matching engine |
| New patient's risk and next date | `RegisterPatientScreen._save` in `forms.dart`, `meanInterval()` in `data.dart` | Risk model and scheduler from the FastAPI service |

Socket events the UI expects: `shortage.created`, `allocation.approved`, `allocation.rejected`, `appointment.changed`, `inventory.updated`.

## Project layout
```
thal_app/lib/
  main.dart        app entry, login, language switching
  data.dart        mock data and accounts, compatibility check, priority, audit, fake socket
  ui.dart          colours, en/ar strings, shared widgets (match strip, freshness tag)
  clinician.dart   worklist, patient profile, review, no-match, inventory, alerts and activity log
  forms.dart       log transfusion, add patient (onboarding)
  parent.dart      parent home, blood card, messages
admin_dashboard/src/
  App.jsx          all dashboard pages and mock data
  index.css        styles (logical CSS properties for RTL)
```
