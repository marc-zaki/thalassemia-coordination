# Thalassemia Care: Coordination Frontend

Graduation project frontend for coordinating blood transfusions for children with thalassemia in Egypt. It has two parts:

| Folder | What it is | Who uses it |
|---|---|---|
| `thal_app/` | Flutter mobile app (iOS) | Clinicians / blood bank staff, and parents |
| `admin_dashboard/` | React (Vite) web dashboard | Admins |

Both run on **mock data** with a **simulated real-time feed**. There is no backend yet.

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

The login screen asks who is using the app: *Doctor or blood bank staff*, or *Parent*. Any phone number works, because sign-in is a demo.

## Screens

**Clinician**
- **Worklist:** units waiting for approval first, highest risk at the top. Patients due within 2 days get a crimson edge, and stale bank data gets an amber warning.
- **Patient profile:** predicted next transfusion with its early/late range, risk score with the reasons in plain words, antibodies, and Hb history.
- **Review blood unit:** the proposed unit as an antigen match strip (ABO · C · c · E · e · K). It shows why the unit was chosen (matching, distance, expiry) and the other compatible units, each with a *Use this* button. The doctor can **approve**, or **reject with a required comment**.
- **Inventory:** units per bank. Paper-based banks and late reports are flagged as *Data may be missing*.
- **Alerts:** shortages, decisions and appointment changes.

**Parent** (simplified: large text, one main action per screen)
- **Home:** next transfusion date, hospital, and a status (*All set* / *Blood being prepared* / *Date changed*). A child switcher appears when the account has more than one child.
- **Blood card:** blood group, antibodies and antigen profile, to show at any hospital.
- **Messages:** appointment changes and approvals.

**Admin dashboard**
- **Overview:** key numbers, a stock table, and a live updates feed.
- **Stock map:** banks on a simple map with stock bars per blood group.
- **Shortages:** queue with *Escalate* / *Mark resolved*, plus compatible stock at nearby banks.
- **Demand forecast:** 8 weeks with a likely range, compared against current supply, to time donor drives.
- **Decisions log:** who approved or rejected what, with their comments.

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
| Login | `Login` in `thal_app/lib/main.dart` | JWT / OTP endpoint |

Socket events the UI expects: `shortage.created`, `allocation.approved`, `allocation.rejected`, `appointment.changed`, `inventory.updated`.

## Project layout
```
thal_app/lib/
  main.dart        app entry, login, language and role switching
  data.dart        mock data, antigen matching helpers, fake socket
  ui.dart          colours, en/ar strings, shared widgets (match strip, freshness tag)
  clinician.dart   worklist, patient profile, review, inventory, alerts
  parent.dart      parent home, blood card, messages
admin_dashboard/src/
  App.jsx          all dashboard pages and mock data
  index.css        styles (logical CSS properties for RTL)
```
