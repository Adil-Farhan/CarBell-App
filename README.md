# CarBell App

Android-first Flutter application for CarBell, a private and confrontation-free way to contact a vehicle owner.

## Local setup

This repository currently targets Flutter `3.38.9` and Dart `3.10.8`. Flutter `3.47.7` currently hits an upstream Windows tool-bootstrap regression on this development machine.

```powershell
D:\SDKs\flutter-3.38.9\bin\flutter.bat pub get
D:\SDKs\flutter-3.38.9\bin\flutter.bat run
```

The current implementation contains the CarBell theme, onboarding, real authentication and session restoration, live vehicle listing and creation, and the four-tab owner-app shell. Requests, activity, settings details, and QR management remain design previews until their API slices are connected.

## API address configuration

The API base URL is supplied at build/run time and is available through `AppConfig.apiBaseUrl`.

- Android emulator default: `http://10.0.2.2:5192`
- Physical device through ADB reverse: `http://127.0.0.1:5192`
- Current physical-device LAN fallback: `http://192.168.4.197:5192`

For wireless debugging, ADB reverse is preferred because it keeps working when the PC's LAN address changes:

```powershell
C:\Users\User\AppData\Local\Android\Sdk\platform-tools\adb.exe reverse tcp:5192 tcp:5192
D:\SDKs\flutter-3.38.9\bin\flutter.bat run `
  -d adb-08221FDD4004UC-QprKCv._adb-tls-connect._tcp `
  --dart-define=API_BASE_URL=http://127.0.0.1:5192
```

Use `--dart-define=API_BASE_URL=http://192.168.4.197:5192` instead when testing without an active ADB session.

Run the backend from `D:\Work\Carbell\CarBell-BE` with its existing LAN profile:

```powershell
dotnet run --project src\CarBell.Api --launch-profile lan
```

The phone and PC must be on the same network, TCP port `5192` must be allowed through the Windows firewall, and PostgreSQL must be available on `localhost:5432`.
