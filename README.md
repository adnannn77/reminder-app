## English

# Nudge

A cross-platform reminder app built with Flutter. Nudge helps you keep track of daily tasks with added location and real-time weather context for each reminder.

## Features
- Create, edit, and delete daily reminders
- Tag locations using Nominatim OpenStreetMap
- View weather forecasts for the reminder's location via Open-Meteo
- Local push notifications for scheduled reminders
- Color labels, sub-task checklists, and home filters (Today, Scheduled, Completed)

## Tech Stack
- Flutter & Dart
- Local storage: `shared_preferences`
- Notifications: `flutter_local_notifications`, `timezone`
- Location & APIs: `geolocator`, `geocoding`, Open-Meteo API, Nominatim OpenStreetMap API

## Getting Started
Make sure Flutter SDK is installed on your machine.

```bash
git clone https://github.com/adnannn77/reminder-app.git
cd reminder-app
flutter pub get
flutter run
```

To build a release APK:
```bash
flutter build apk --release
```
The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

---

## Bahasa Indonesia

# Nudge

Aplikasi pengingat (reminder) lintas platform berbasis Flutter. Nudge membantu mencatat aktivitas harian dengan tambahan informasi lokasi dan prakiraan cuaca secara langsung pada setiap jadwal.

## Fitur
- Tambah, ubah, dan hapus pengingat harian
- Penandaan lokasi menggunakan Nominatim OpenStreetMap
- Informasi cuaca berdasarkan lokasi pengingat melalui Open-Meteo
- Notifikasi lokal terjadwal di perangkat
- Label warna, checklist sub-tugas, serta filter beranda (Hari Ini, Terjadwal, Selesai)

## Teknologi
- Flutter & Dart
- Penyimpanan lokal: `shared_preferences`
- Notifikasi: `flutter_local_notifications`, `timezone`
- Lokasi & API: `geolocator`, `geocoding`, Open-Meteo API, Nominatim OpenStreetMap API

## Cara Menjalankan
Pastikan Flutter SDK sudah terpasang di komputer Anda.

```bash
git clone https://github.com/adnannn77/reminder-app.git
cd reminder-app
flutter pub get
flutter run
```

Untuk membuat file APK (release):
```bash
flutter build apk --release
```
File APK akan tersimpan di `build/app/outputs/flutter-apk/app-release.apk`.
