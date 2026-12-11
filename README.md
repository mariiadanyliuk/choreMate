# chores_organizer

A new Flutter project.

## Local data storage (current setup)

Cloud Firestore is **not enabled** in the `choremate-app-md` Firebase project
(`Cloud Firestore API has not been used ... or it is disabled`). The app
therefore runs in local-only mode:

- tasks and category settings are stored through `shared_preferences`;
- on web that is `localStorage`, which is scoped to the page origin
  (protocol + host + port);
- data is erased when site data is cleared, in private/incognito windows, or
  when the app is opened on a different origin.

To keep data between runs, always use the same web origin. For local
development pin the port:

```bash
flutter run -d chrome --web-port=5050
# → http://localhost:5050 every time
# (port 5000 is taken by macOS AirPlay Receiver)
```

A deployed build served from one stable domain (for example Firebase Hosting)
keeps the data too. To sync between browsers/devices, enable Cloud Firestore
and deploy security rules for `users/{uid}/tasks`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
