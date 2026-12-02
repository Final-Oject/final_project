# Sehatku

Aplikasi kesehatan Flutter untuk ponsel Android dan laptop Windows, serta
tersedia sebagai aplikasi web yang dapat dipasang dari browser (PWA).

## Login dan registrasi

Dashboard hanya terbuka setelah pengguna mendaftar atau masuk dengan akun yang
telah dibuat selama aplikasi berjalan. Ini merupakan alur demo frontend;
akun dan sesi tidak disimpan setelah aplikasi ditutup. Jangan gunakan kata
sandi penting. Untuk autentikasi sungguhan dan akun yang tersimpan lintas
perangkat, hubungkan aplikasi ke backend/authentication provider.

## Pemeriksaan mandiri

Fitur pemeriksaan mandiri hanya merangkum tujuan dan topik yang dipilih
pengguna. Fitur ini tidak memberikan diagnosis atau menggantikan tenaga
kesehatan.

## Menjalankan aplikasi

```bash
flutter run -d windows
flutter run -d chrome
```

Untuk memasang aplikasi web di perangkat, buka versi web di Chrome atau Edge
lalu pilih **Install Sehatku** dari menu browser.

## Membuat paket aplikasi

```bash
flutter build apk
flutter build windows
flutter build web
```

- Android APK: `build/app/outputs/flutter-apk/app-release.apk`
- Windows: `build/windows/x64/runner/Release/`
- Web: `build/web/`

Paket Android untuk distribusi publik perlu ditandatangani dengan kunci rilis
milik pemilik aplikasi.
