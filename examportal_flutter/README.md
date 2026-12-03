# Examportal – Flutter

Flutter port of the Angular 16 `examportal` UI. Same screens, same routes, same
Spring Boot API (`/generate-token`, `/current-user`, `/user/`, `/category/`, `/quiz/...`,
`/question/...`, `/result/...`).

## Run it

This folder contains `lib/`, `assets/` and `pubspec.yaml`. Generate the platform folders once:

```bash
cd examportal_flutter
flutter create . --platforms=android,ios,web   # adds android/, ios/, web/ (keeps lib/)
rm -f test/widget_test.dart                    # the generated sample test refers to a MyApp that doesn't exist
flutter pub get
flutter run                                    # or: flutter run -d chrome
```

Start your Spring Boot backend on port 8080 first.

### Backend URL
Defaults to `http://localhost:8080` (web / desktop / iOS simulator) and `http://10.0.2.2:8080`
(Android emulator). For a real phone use your computer's LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

### Android: allow network + plain http
In `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<application
    android:usesCleartextTraffic="true"   <!-- only while the API is http:// -->
    ... >
```

### Flutter web: CORS
Same as Angular: the Spring Boot app must allow the origin Flutter serves from
(`@CrossOrigin` / a `CorsConfigurationSource`).

## How the Angular parts map

| Angular | Flutter |
|---|---|
| `app-routing.module.ts` + guards | `lib/router.dart` (go_router, same paths, redirect guards) |
| `HttpClient` + `AuthInterceptor` + `ngx-ui-loader` | `lib/services/api_client.dart` + `widgets/loading_overlay.dart` |
| `LoginService` | `lib/services/auth_service.dart` |
| other `*.service.ts` | `lib/services/*_service.dart` (typed models in `lib/models/`) |
| `MatSnackBar` / `SweetAlert2` | `lib/widgets/dialogs.dart` |
| Navbar | `lib/widgets/nav_bar.dart` |
| Admin dashboard + sidebar | `pages/admin/admin_shell.dart` (sidebar on wide screens, Drawer on phones) |
| User dashboard + sidebar | `pages/user/user_shell.dart` |
| CKEditor | HTML text field + live preview (`pages/admin/question_form.dart`) |
| Add Quiz / Update Quiz (duplicate templates) | one `quiz_form.dart` |
| Add / Update Question | one `question_form.dart` |

## Behaviour changes vs. the Angular code (all deliberate bug-fixes)
1. **Auth token**: Angular saved it in `localStorage` but read it from `sessionStorage`. Now one store.
2. **Guards** now work (originally one threw `Method not implemented`, the other was commented out).
3. **Login**: missing `return` after "Password is Required" added.
4. **Delete quiz** removes the row from the list (originally needed a page refresh).
5. **Update question** returns to that quiz's question list (originally navigated to the literal path `/admin/view-question/qid`).
6. **Error dialog** on "add category" failure now shows an error icon (was `success`).
7. **Timer text**: the exam timer gave 30 s/question but the instructions said 2 min/question. Both now use `kSecondsPerQuestion` in `lib/constants.dart` (set to 30, the real timer behaviour).
8. **Scoring**: an unanswered question can no longer count as correct.
9. Quiz with no questions shows a message instead of crashing.

## Exam lifecycle features in this version
- The server creates the attempt, selects questions, enforces the deadline and calculates the result.
- The student app resumes an in-progress attempt and autosaves answers every five seconds.
- Quiz configuration includes duration, negative marking, pass percentage, maximum attempts, schedule window, question shuffle and review permission.
- Question metadata includes type, difficulty, marks, tags and explanation. The exam UI supports single-choice, multiple-select and exact-match short-answer questions.
- Results include pass/fail and question-wise review when the quiz permits it.
- Admin home displays aggregate student, quiz, submission and pass/fail metrics.

## Still pending in the full product roadmap
This is not yet the entire production product. See `FULL_PROJECT_ROADMAP.md` and `PHASE3_CHANGELOG.md` in the project root for the implemented/pending checklist. In particular, dedicated admin user management, email/OTP/password reset, bulk question import/export, file uploads, assignments/practice, notifications, PDF/CSV reports, advanced analytics, automated integration tests and deployment automation remain to be built.
