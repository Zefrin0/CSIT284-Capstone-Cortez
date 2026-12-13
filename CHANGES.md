# Changes Made – Capstone Repository Fix

This file lists every change made to bring the repository in line with the CSIT284 capstone submission requirements. **No app code in `lib/` or `test/` was changed** – the app works exactly as before.

You can delete this file before pushing, or keep it. It doesn't matter for grading.

---

## Summary

| # | Change | File(s) | Why |
|---|---|---|---|
| 1 | Deleted the duplicate project folder | `capstone_cortez/` (removed) | Organization |
| 2 | Rewrote README with all required sections | `README.md` | README = 20% of grade |
| 3 | Added Firestore security rules | `firestore.rules` (new) | "Database Scripts" requirement |
| 4 | Linked the rules to Firebase config | `firebase.json` | So `firebase deploy` finds the rules |
| 5 | Added screenshots folder + guide | `docs/screenshots/README.md` (new) | "Screenshots / Assets" requirement |
| 6 | Fixed the placeholder app description | `pubspec.yaml` | It said "A new Flutter project." |
| 7 | Ignored VS Code settings folder | `.gitignore` | Keeps the repo clean |

---

## Details

### 1. Deleted `capstone_cortez/` (duplicate project)
The repo had a full second copy of the app inside `capstone_cortez/`. I compared it with the main project: it was an **older** version. Two files were different, and the main (root) version was the newer one in both:
- `lib/screens/nurse_queue_screen.dart` – the root version creates the stream once (fixes spinner flashing); the copy did not.
- `lib/models/clinic_repository.dart`

The root project is the real one, so nothing was lost.

### 2. `README.md` – full rewrite
**Kept from the old README:** the title, your name and workstation number, the feature list, the run steps, the demo flow, and the scope notes.

**Added (all required by the instructions):**
- Developer Information table (Course filled in as CSIT284)
- Project Overview (problem, intended users, purpose)
- Project Objectives
- Expanded Features list (validation, connection indicator, animations)
- Technology Stack table with package versions from `pubspec.yaml`
- Step-by-step Installation & Setup (clone → pub get → Firebase → rules → run → test)
- Screenshots section (linked to `docs/screenshots/`)
- Application Architecture: project structure, system diagram, navigation flow, **Firestore database structure**, state management, API integrations
- Known Limitations
- Future Improvements

**Corrected:** the old README said to tap the "hospital icon" to open the nurse view. The code actually uses a **syringe icon** (`Icons.vaccines_outlined`), so the README now says syringe.

### 3. `firestore.rules` (new file)
Firestore doesn't use SQL scripts, so this file plus the database-structure table in the README covers the "Database Scripts" requirement. The rules:
- allow access only to the `clinic_visits` collection (everything else is blocked)
- require exactly the 5 fields (`studentName`, `studentId`, `symptom`, `visitedAt`, `status`) with correct types and length limits
- force new visits to start as `waiting` with a server timestamp
- stop updates from changing the original visit time

They match exactly what the app writes, so the app keeps working once they're deployed.

### 4. `firebase.json`
Added `"firestore": { "rules": "firestore.rules" }`. The existing FlutterFire section is unchanged.

### 5. `docs/screenshots/README.md` (new)
Lists the 7 screenshot file names the main README expects. Until you add the images, the README shows broken image icons.

### 6. `pubspec.yaml`
`description` changed from "A new Flutter project." to a real description. Nothing else changed.

### 7. `.gitignore`
Added `.vscode/` at the end.

---

## ✅ YOUR TO-DO LIST (I couldn't do these)

1. **Fill in the README placeholders.** In the Developer Information table, add your **full name** and **section** (search for `TODO`).
2. **Take the 7 screenshots.** Save them in `docs/screenshots/` with the exact names listed in `docs/screenshots/README.md`.
3. **Configure Firebase for Android** if you'll demo on an Android phone or emulator. Otherwise the app runs in Demo mode and nothing is saved to Firestore:
   ```bash
   flutterfire configure
   ```
   Tick **android** when asked, then check that the app shows **Firebase connected**.
4. **Deploy the rules:** `firebase deploy --only firestore:rules`, or paste `firestore.rules` into Firebase Console → Firestore → Rules → Publish. Then test that adding, editing, attending and deleting still work.
5. **Commit and push everything.** Your old project had 92 uncommitted changes, so GitHub was behind your code. From the project folder:
   ```bash
   git add -A
   git commit -m "Complete README documentation, add Firestore rules, remove duplicate project folder"
   git push
   ```
   After step 2 (and step 3, if you did it):
   ```bash
   git add -A
   git commit -m "Add app screenshots and Android Firebase config"
   git push
   ```
6. **Check GitHub in your browser.** Make sure the README renders, the screenshots show up, and `capstone_cortez/` is gone.

---

## Update 2 (screenshots + new README requirements)

- Renamed 5 screenshots to remove spaces so they show up in the README (`01-student-form.png`, `02-validation.png`, `03-visit-added.png`, `04-nurse-queue.png`, `05-edit-visit.png`).
- **Developer Information → Student Information**, now with Full Name, Course, **Year and Section**. The table header lines were restored so it renders as a table.
- **Technology Stack → Technologies Used**, adding the tools (Git, GitHub, VS Code, Firebase Console, FlutterFire CLI, Android Studio / Chrome DevTools).
- **Application Architecture → Software Design**, adding Layered Architecture, the MVC-style mapping, Design Patterns, a Class Design diagram and the OOP principles. The existing diagrams and database table are kept under it.
- ⚠️ You still need to replace `YOUR FULL NAME` and `YOUR SECTION` in the Student Information table.
