# Campus Clinic Visit Log

A Flutter mobile application for logging student visits to the campus clinic and managing a real-time waiting queue for the clinic nurse, backed by Firebase Cloud Firestore.

---

## Student Information

| | |
|---|---|
| **Full Name** | Gabriel Ian C. Cortez |
| **Course** | CSIT284 – Platform-based Development (Mobile) |
| **Year and Section** | 3rd Year – G01 |
| **Workstation Number** | L12X16W30 |

---

## Project Overview

**The problem.** In many campus clinics, students who walk in are logged on paper or not logged at all. The nurse has no clear view of who arrived first, who is still waiting, and who has already been attended, and paper logs are easy to lose and hard to update.

**Intended users.**
- **Students** who visit the clinic and need a quick way to check in.
- **Clinic nurses / staff** who need to see and manage the waiting queue.

**Purpose.** The app replaces the paper log with a simple digital check-in. A student enters their name, student ID, and symptom; the visit is saved to the cloud with an automatic timestamp and instantly appears in the nurse's live queue, where it can be attended, edited, or removed.

---

## Project Objectives

1. Let students check in to the clinic in a few seconds with a simple, validated form.
2. Give the nurse a **real-time** queue that updates automatically when new visits arrive, without refreshing.
3. Support full **CRUD** (Create, Read, Update, Delete) operations on clinic visits using Cloud Firestore.
4. Record visit times reliably using the **server's** timestamp rather than the device clock.
5. Show clear feedback to the user on success and on errors instead of failing silently.
6. Keep the app usable for demonstration even without a Firebase connection (demo mode).

---

## Features

- **Student check-in (Create)** – form with student name, student ID, and symptom; the visit time is recorded automatically with a Firestore server timestamp.
- **Input validation** – all fields are required; empty fields show a "Required" message and the visit is not submitted.
- **Live nurse queue (Read)** – real-time Firestore stream, newest visits first, with a summary of how many visits are *Waiting* and *Attended*.
- **Mark as attended (Update)** – one tap on **Attend** changes a visit's status from *Waiting* to *Attended*.
- **Edit visit (Update)** – the nurse can correct a visit's name, ID, or symptom through a validated dialog.
- **Delete visit (Delete)** – removes a visit after a confirmation dialog.
- **Error handling** – backend errors are shown in a snackbar (e.g. "Could not save visit: …") and the queue screen shows a message if it cannot load.
- **Connection indicator** – the form shows **Firebase connected** or **Demo mode** so the user always knows where data is going.
- **Demo-mode fallback** – if Firebase is not configured for the current platform, the app uses an in-memory store with 10 sample visits and the same CRUD behaviour.
- **Animated UI** – gradient background with floating medical icons, a pulsing heart header, an animated syringe button that opens the nurse view, and a fade/slide page transition.

---

## Technologies Used

| Category | Technology | Purpose |
|---|---|---|
| Framework | **Flutter** (Material 3) | Cross-platform mobile UI framework |
| Language | **Dart** (SDK ^3.12.2) | Programming language |
| Database | **Cloud Firestore** (`cloud_firestore` ^6.1.0) | Cloud NoSQL database with real-time updates |
| Backend service | **Firebase Core** (`firebase_core` ^4.2.1) | Connects the app to the Firebase project |
| Library | **Google Fonts** (`google_fonts` ^8.2.1) | Nunito and Outfit fonts |
| Testing | **flutter_test** | Unit and widget tests |
| Code quality | **flutter_lints** | Static analysis and code style rules |
| Tool | **FlutterFire CLI** | Generates `lib/firebase_options.dart` |
| Tool | **Firebase Console** | Managing the Firestore database and security rules |
| Tool | **Visual Studio Code** | Code editor |
| Tool | **Android Studio / Chrome DevTools** | Running and testing the app on an emulator and in mobile view |
| Version control | **Git** | Tracking changes to the source code |
| Hosting | **GitHub** | Online repository for the project |

---

## Installation and Setup Instructions

### Prerequisites
- Flutter SDK (with Dart ^3.12.2) – check with `flutter doctor`
- Android Studio (Android SDK / emulator) or a physical Android/iOS device
- A Google account for Firebase
- Firebase CLI and FlutterFire CLI (only needed to connect your own Firebase project):
  ```bash
  npm install -g firebase-tools
  dart pub global activate flutterfire_cli
  ```

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/Zefrin0/CSIT284-Capstone-Cortez.git
   cd CSIT284-Capstone-Cortez
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   ```bash
   firebase login
   flutterfire configure
   ```
   Select your Firebase project and the platforms you will run on (**include Android** if you will run on an Android phone or emulator). This regenerates `lib/firebase_options.dart`.

4. **Create the Firestore database**
   In the Firebase Console, open **Build → Firestore Database → Create database**.

5. **Deploy the security rules**
   ```bash
   firebase deploy --only firestore:rules
   ```
   (Or copy the contents of `firestore.rules` into **Firestore → Rules** in the console and click **Publish**.)

6. **Run the app**
   ```bash
   flutter devices      # list connected devices / emulators
   flutter run
   ```
   The form should show **Firebase connected**. If it shows **Demo mode**, Firebase is not configured for that platform (repeat step 3).

7. **Run the tests (optional)**
   ```bash
   flutter test
   ```

### How to use
1. On the home screen, enter a student name, student ID, and symptom.
2. Tap **Join clinic queue**.
3. Tap the **syringe icon** in the top-right corner to open the nurse queue.
4. Tap **Attend** to mark a visit as attended, or use the **⋮** menu to **Edit** or **Delete** it.

---

## Screenshots

> Image files are stored in [`docs/screenshots/`](docs/screenshots/).

| Student Check-in (Home) | Form Validation |
|---|---|
| ![Student check-in form](docs/screenshots/01-student-form.png) | ![Validation errors](docs/screenshots/02-validation.png) |

| Visit Added | Nurse Queue |
|---|---|
| ![Visit added message](docs/screenshots/03-visit-added.png) | ![Nurse queue](docs/screenshots/04-nurse-queue.png) |

| Edit Visit | Delete Confirmation |
|---|---|
| ![Edit visit dialog](docs/screenshots/05-edit-visit.png) | ![Delete confirmation](docs/screenshots/06-delete-confirm.png) |

**Firestore data**

![Firestore console](docs/screenshots/07-firestore-console.png)

---

## Software Design

### Layered Architecture
The app is split into three layers. Each layer only talks to the one directly below it:

| Layer | Files | Responsibility |
|---|---|---|
| **Presentation** | `screens/`, `widgets/` | Shows the UI, handles taps and form input, displays results and errors |
| **Data / Business logic** | `models/clinic_repository.dart` | All CRUD operations, decides whether to use Firestore or demo mode |
| **Data source** | Cloud Firestore / `data/demo_visits.dart` | Where the visits are actually stored |

The screens never call Firestore directly. They only call methods on `ClinicRepository`, so the database could be swapped without changing any UI code.

### Architecture Pattern (MVC-style)
The project follows an **MVC-style** structure adapted to Flutter:
- **Model** – `ClinicVisit` and `VisitStatus` (the data) plus `ClinicRepository` (how data is stored and changed).
- **View** – the widgets in `screens/` and `widgets/` (what the user sees).
- **Controller** – the screen classes (`StudentVisitScreen`, `NurseQueueScreen`), which receive user actions, call the repository, and show success or error messages.

### Design Patterns Used
| Pattern | Where | Why |
|---|---|---|
| **Repository** | `ClinicRepository` | One class hides all data access, so the UI doesn't need to know about Firestore |
| **Observer** | `visitStream()` + `StreamBuilder` | The nurse queue *subscribes* to changes and rebuilds automatically when data changes |
| **Dependency Injection** | `ClinicRepository` passed through constructors from `main.dart` | Screens receive the repository instead of creating it, which makes testing easy (the tests inject a demo-mode repository) |
| **Fallback / Strategy** | `ClinicRepository` chooses Firestore or the in-memory store | Same CRUD API, two storage strategies picked at start-up |
| **Immutable object + `copyWith`** | `ClinicVisit` | Visits are never changed in place; a new copy is made with the updated fields, which avoids accidental bugs |

### Class Design
```
┌─────────────────────────────┐        ┌──────────────────────┐
│ ClinicVisit                 │        │ «enum» VisitStatus   │
├─────────────────────────────┤        ├──────────────────────┤
│ + id: String                │───────▶│ waiting              │
│ + studentName: String       │        │ attended             │
│ + studentId: String         │        └──────────────────────┘
│ + symptom: String           │
│ + visitedAt: DateTime       │
│ + status: VisitStatus       │
├─────────────────────────────┤
│ + copyWith(...): ClinicVisit│
└─────────────────────────────┘
              ▲ creates / returns
┌─────────────┴───────────────────────────────┐
│ ClinicRepository                            │
├─────────────────────────────────────────────┤
│ + firebaseReady: bool                       │
│ - _firestore: FirebaseFirestore?            │
│ - _demoVisits: List<ClinicVisit>            │
│ - _demoController: StreamController         │
├─────────────────────────────────────────────┤
│ + initialize(): Future<void>                │
│ + visitStream(): Stream<List<ClinicVisit>>  │
│ + addVisit(name, id, symptom)               │
│ + updateVisit(visitId, name, id, symptom)   │
│ + markAttended(visitId)                     │
│ + deleteVisit(visitId)                      │
└─────────────────────────────────────────────┘
              ▲ used by
   ┌──────────┴───────────┐
   │                      │
StudentVisitScreen    NurseQueueScreen
 └─ VisitForm          ├─ QueueList (_StatTile, _VisitCard)
                       └─ EditVisitDialog → returns EditedVisit
```

### Use Case Diagram

```mermaid
flowchart LR
    Student((Student))
    Nurse((Clinic Nurse))

    subgraph app [Campus Clinic Visit Log]
        UC1([Check in to clinic queue])
        UC2([Validate visit form])
        UC3([View live clinic queue])
        UC4([Mark visit as attended])
        UC5([Edit visit details])
        UC6([Delete visit])
        UC7([Confirm deletion])
    end

    Firestore[(Cloud Firestore)]

    Student --> UC1
    UC1 -. includes .-> UC2
    Nurse --> UC3
    Nurse --> UC4
    Nurse --> UC5
    Nurse --> UC6
    UC6 -. includes .-> UC7

    UC1 --> Firestore
    UC3 --> Firestore
    UC4 --> Firestore
    UC5 --> Firestore
    UC6 --> Firestore
```

| Actor | Use cases |
|---|---|
| **Student** | Check in to the clinic queue (the form is validated first) |
| **Clinic Nurse** | View the live queue, mark a visit as attended, edit a visit, delete a visit (after confirmation) |
| **Cloud Firestore** (system) | Stores every visit and streams changes back to the queue in real time |

### Entity Relationship Diagram (ERD)

The app uses Cloud Firestore, a NoSQL database, so the data is one collection of documents instead of related tables. Each document in `clinic_visits` is one clinic visit:

```mermaid
erDiagram
    CLINIC_VISITS {
        string documentId PK "auto-generated by Firestore"
        string studentName "required, max 100 characters"
        string studentId "required, max 30 characters"
        string symptom "required, max 300 characters"
        timestamp visitedAt "server timestamp, never changed"
        string status "waiting or attended"
    }
```

There are no relationships between entities because the app has a single entity. A `STUDENTS` collection linked by `studentId` is a possible future improvement (see Future Improvements).

### Object-Oriented Principles Applied
- **Encapsulation** – `ClinicRepository` keeps `_firestore`, `_demoVisits` and `_demoController` private (the `_` prefix). Other classes can only use its public methods.
- **Abstraction** – the UI calls simple methods like `addVisit()` and `deleteVisit()` without knowing whether the data goes to Firestore or memory.
- **Inheritance** – every screen and widget extends Flutter's `StatelessWidget` or `StatefulWidget` and reuses its behaviour.
- **Polymorphism** – each widget overrides `build()` to draw its own UI, and `visitStream()` returns a Firestore stream or a demo stream behind the same type.
- **Composition** – screens are built by combining smaller widgets (`VisitForm`, `QueueList`, `AppBackground`, `PulseHeart`) instead of one large class.


### Project structure
```
lib/
├── main.dart                     # App entry point, theme, starts the repository
├── firebase_options.dart         # Firebase config (generated by FlutterFire)
├── models/
│   ├── clinic_visit.dart         # ClinicVisit data model + VisitStatus enum
│   └── clinic_repository.dart    # Data layer: all Firestore / demo CRUD logic
├── screens/
│   ├── student_visit_screen.dart # Home screen: student check-in
│   └── nurse_queue_screen.dart   # Nurse queue: attend / edit / delete
├── widgets/
│   ├── visit_form.dart           # Check-in form with validation
│   ├── queue_list.dart           # Queue list, status summary, visit cards
│   ├── edit_visit_dialog.dart    # Edit dialog
│   ├── app_background.dart       # Animated gradient background
│   └── pulse_heart.dart          # Animated heart header
└── data/
    └── demo_visits.dart          # Sample data for demo mode
test/
├── clinic_repository_test.dart   # Unit tests for CRUD (demo mode)
└── widget_test.dart              # Widget test: student joins, nurse sees visit
firestore.rules                   # Firestore security rules
```

### System architecture
```
┌──────────────────────┐        ┌──────────────────────┐
│ StudentVisitScreen   │        │ NurseQueueScreen     │
│  └─ VisitForm        │        │  └─ QueueList        │
└──────────┬───────────┘        └──────────┬───────────┘
           │ addVisit()                    │ visitStream(), markAttended(),
           │                               │ updateVisit(), deleteVisit()
           ▼                               ▼
        ┌───────────────────────────────────────┐
        │           ClinicRepository            │
        │  (one CRUD API, chooses data source)  │
        └───────────┬───────────────┬───────────┘
                    │               │
       Firebase OK  ▼               ▼  Firebase not configured
        ┌────────────────────┐   ┌────────────────────────┐
        │  Cloud Firestore   │   │ In-memory demo store   │
        │  clinic_visits     │   │ (StreamController)     │
        └────────────────────┘   └────────────────────────┘
```

### Navigation flow
```
App start → ClinicRepository.initialize()
          → StudentVisitScreen (home)
                 │  tap syringe icon (animated fade/slide transition)
                 ▼
            NurseQueueScreen
                 ├─ Attend           → status = attended
                 ├─ ⋮ Edit           → Edit visit dialog → save
                 └─ ⋮ Delete         → confirmation dialog → delete
                 │  back button
                 ▼
            StudentVisitScreen
```

### Database structure (Cloud Firestore)

**Collection:** `clinic_visits` – one document per visit (auto-generated document ID).

| Field | Type | Description |
|---|---|---|
| `studentName` | string | Student's full name |
| `studentId` | string | Student ID number (e.g. `ST-2024-100`) |
| `symptom` | string | Reason for the visit |
| `visitedAt` | timestamp | Set by `FieldValue.serverTimestamp()` when the visit is created; never changed |
| `status` | string | `"waiting"` (default) or `"attended"` |

Example document:
```json
{
  "studentName": "Mia Thompson",
  "studentId": "ST-2024-148",
  "symptom": "Headache and dizziness",
  "visitedAt": "December 13, 2026 at 9:15:00 AM UTC+8",
  "status": "waiting"
}
```

The queue is read with `orderBy('visitedAt', descending: true)`, which uses Firestore's automatic single-field index, so no custom index is required.

**Security rules** (`firestore.rules`): only the `clinic_visits` collection is accessible; every write must contain exactly the five fields above with valid types and lengths; new visits must start as `waiting` with a server timestamp; updates cannot change `visitedAt`; all other paths are denied.

### State management approach
- The app uses Flutter's built-in tools – **`StreamBuilder`**, **`StatefulWidget` / `setState`**, and **constructor injection** – rather than a separate state-management package.
- A single `ClinicRepository` instance is created in `main.dart` and passed down to the screens.
- The nurse queue listens to `repository.visitStream()`. In Firebase mode this is Firestore's `snapshots()` stream, so changes made from any device appear immediately. In demo mode a broadcast `StreamController` emits the updated list after every change.
- The stream is created once in `NurseQueueScreen`'s state so rebuilds don't re-subscribe.
- Form state (text controllers, validation, loading state) is kept locally in the form and dialog widgets.

### API integrations
- **Firebase Core** – `Firebase.initializeApp()` with `DefaultFirebaseOptions.currentPlatform`; if it fails, the app falls back to demo mode instead of crashing.
- **Cloud Firestore** – `add()`, `snapshots()`, `update()`, `delete()` on the `clinic_visits` collection, plus `FieldValue.serverTimestamp()`.
- **Google Fonts** – Nunito (body text) and Outfit (headings).

---

## Known Limitations

- **No authentication.** There is no login, so the nurse queue is opened from an icon on the home screen and anyone using the app can open it. Firestore rules validate the *data* but cannot restrict *who* writes.
- **Firebase is not configured for Android or Linux in the current `firebase_options.dart`.** On those platforms the app runs in **Demo mode** until `flutterfire configure` is run with that platform selected.
- **Demo-mode data is not saved** – it resets every time the app restarts.
- **No duplicate check** – the same student can join the queue more than once.
- **Basic validation only** – fields must not be empty, but the student ID format is not checked.
- **No history or reports** – attended visits stay in the same list; there is no daily summary, search, or export.
- Out of scope by design: medical records, medicine inventory, and staff administration.

---

## Future Improvements

- **Firebase Authentication** with separate student and nurse roles, and rules that only allow nurses to edit or delete.
- **Push notifications** (Firebase Cloud Messaging) to tell a student when it's their turn.
- **Search and filters** in the nurse queue (by status, date, or student ID).
- **Reports and analytics** – visits per day, common symptoms, average waiting time.
- **Student ID validation and duplicate detection.**
- **Visit history** for each student and an archive for attended visits.
- **Offline support indicators** and conflict handling when multiple nurses edit at once.
- Integration with the school's student database for automatic name lookup.
