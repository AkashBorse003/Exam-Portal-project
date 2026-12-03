# Exam Portal

An online examination and quiz platform with a Spring Boot + MySQL backend and a Flutter client.

## Project layout

- `examportal/` — Spring Boot REST API, JPA entities, authentication, exam engine, reports and notifications.
- `examportal_flutter/` — Flutter Android/web/desktop client.
- `.github/workflows/ci.yml` — backend and Flutter CI checks.

## Implemented modules

### Backend

- JWT authentication and account registration/recovery foundation.
- Admin user listing, role assignment and protection against deleting/demoting the final administrator.
- Quiz/category/question management, question tags and difficulty.
- CSV question import/export including question type, section and option-shuffle metadata.
- Exam attempt start/resume, answer autosave and submission.
- Quiz availability windows, duration, attempt limits, question randomization and negative marking.
- Single-choice, multiple-select, true/false, short-answer, fill-blank, essay and descriptive question handling.
- Manual grading queue and grade/feedback API for essay/descriptive responses.
- Student result history, answer review, report exports and passed-result certificate PDF.
- Quiz rankings and admin overview analytics.
- User notifications, unread counts, mark-read, mark-all-read and admin broadcast.
- Proctoring event recording and admin event listing.

### Flutter client

- Student exam history and notifications.
- Admin user/role management and exam-attempt monitoring.
- Manual grading and proctoring activity screens.
- Admin reports/rankings screen and PDF/XLSX export.
- Student certificate download for passed results.
- Quiz scheduling/negative-marking form controls.
- Question type, difficulty, marks, tags, section and answer-option shuffle controls.

## Run the backend

Requirements: JDK 8+, Maven wrapper and MySQL.

1. Create the database:

   ```sql
   CREATE DATABASE examportalapp;
   ```

2. Configure environment variables before starting the backend. For local development, the defaults in `application.properties` target `localhost:3306/examportalapp`, user `root`, password `root`. Prefer environment variables:

   - `DB_URL`
   - `DB_USERNAME`
   - `DB_PASSWORD`
   - `JWT_SECRET`
   - `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`

   Never commit real database, SMTP or JWT secrets.

3. From the `examportal` directory:

   Windows:
   ```powershell
   .\mvnw.cmd spring-boot:run
   ```

   macOS/Linux:
   ```bash
   chmod +x mvnw
   ./mvnw spring-boot:run
   ```

   The API starts on port `8080` unless configured otherwise.

## Run the Flutter client

Requirements: Flutter stable SDK.

1. Open `examportal_flutter`.
2. Run `flutter pub get`.
3. Set the correct backend URL in `lib/config.dart` for the target device:
   - Android emulator: use `http://10.0.2.2:8080`.
   - Physical Android device: use the computer's LAN IP and ensure both devices can reach each other.
   - Web/desktop: use the reachable backend host.
4. Run `flutter run`.

## Main API additions

- `GET /admin/access/users` — users with assigned role IDs/names.
- `GET /admin/exams/attempts` — admin attempt monitoring.
- `GET /admin/grading/pending` and `PUT /admin/grading/answers/{answerId}` — manual grading.
- `POST /api/notifications/broadcast` — admin notification broadcast.
- `GET /api/notifications/unread-count` and `PUT /api/notifications/read-all`.
- `POST /api/proctoring/attempts/{attemptId}/events` — record a student attempt event.
- `GET /api/proctoring/events` — admin proctoring event list.

All admin endpoints require the ADMIN authority. Student attempt endpoints are scoped to the authenticated student.

## Verification

GitHub Actions runs:

- `./mvnw --batch-mode test` using an isolated H2 test profile.
- Dart analysis (fails on analyzer errors).
- `flutter test`.
- Android debug APK build.

## Important scope notes

- Proctoring currently records application lifecycle events (for example, leaving and returning to the exam app). It is not webcam-based identity verification or live AI proctoring.
- Section names are available for question grouping; independent per-section timers are not yet implemented.
- CI verifies compilation/tests, not a live deployment against your MySQL instance, SMTP provider or physical Android device.
