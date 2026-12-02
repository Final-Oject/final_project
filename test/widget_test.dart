// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/main.dart';

void main() {
  testWidgets('Login and registration gate the dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HealthApp());

    expect(find.text('Selamat datang kembali'), findsOneWidget);
    expect(find.text('Layanan Kesehatan'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun Sehatku'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
    expect(find.text('Layanan Kesehatan'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'Rina Amelia');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'rina@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'rahasia123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Layanan Kesehatan'), findsOneWidget);
    expect(find.text('Artikel untuk Anda'), findsOneWidget);

    await tester.tap(find.text('Profil').first);
    await tester.pumpAndSettle();
    expect(find.text('rina@example.com'), findsNWidgets(2));
    await tester.ensureVisible(find.text('Keluar dari akun'));
    await tester.tap(find.text('Keluar dari akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'rina@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'salah1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau kata sandi tidak sesuai.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Layanan Kesehatan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Health dashboard loads after registration', (
    WidgetTester tester,
  ) async {
    await _pumpRegisteredApp(tester);

    expect(find.text('Layanan Kesehatan'), findsOneWidget);
    expect(find.text('Artikel untuk Anda'), findsOneWidget);
  });

  testWidgets('Self-check collects answers and links to appointment booking', (
    WidgetTester tester,
  ) async {
    await _pumpRegisteredApp(tester);

    final startCheckButton = find.text('Mulai Pemeriksaan');
    await tester.ensureVisible(startCheckButton);
    await tester.tap(startCheckButton);
    await tester.pumpAndSettle();
    expect(find.text('Pemeriksaan Mandiri'), findsOneWidget);

    await tester.ensureVisible(find.text('Lihat Ringkasan'));
    await tester.tap(find.text('Lihat Ringkasan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pilih tujuan pemeriksaan terlebih dahulu.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Keluhan saat ini'));
    await tester.pumpAndSettle();
    final topic = find.widgetWithText(FilterChip, 'Demam atau flu');
    await tester.ensureVisible(topic);
    await tester.tap(topic);
    final duration = find.widgetWithText(ChoiceChip, '1–7 hari');
    await tester.ensureVisible(duration);
    await tester.tap(duration);
    await tester.ensureVisible(find.text('Lihat Ringkasan'));
    await tester.tap(find.text('Lihat Ringkasan'));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan pemeriksaan'), findsOneWidget);
    expect(find.text('Demam atau flu'), findsOneWidget);
    expect(find.textContaining('bukan diagnosis medis'), findsOneWidget);

    await tester.tap(find.text('Buat janji dengan dokter'));
    await tester.pumpAndSettle();
    expect(find.text('Dokter Tersedia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Self-check adapts to phone, tablet, and laptop widths', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(320, 720),
      const Size(390, 844),
      const Size(800, 900),
      const Size(1200, 900),
    ]) {
      tester.view.physicalSize = size;
      await _pumpRegisteredApp(tester);

      final startCheckButton = find.text('Mulai Pemeriksaan');
      await tester.ensureVisible(startCheckButton);
      await tester.tap(startCheckButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pemeriksaan rutin'));
      await tester.ensureVisible(find.text('Lihat Ringkasan'));
      await tester.tap(find.text('Lihat Ringkasan'));
      await tester.pumpAndSettle();

      expect(find.text('Ringkasan pemeriksaan'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });

  testWidgets('Appointment page opens', (WidgetTester tester) async {
    await _pumpRegisteredApp(tester);

    await tester.tap(find.text('Janji').first);
    await tester.pump();

    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Dokter Tersedia'), findsOneWidget);
  });

  testWidgets('Notifications can be opened, read, and filtered', (
    WidgetTester tester,
  ) async {
    await _pumpRegisteredApp(tester);

    await tester.tap(find.byTooltip('Notifikasi').first);
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('4 pemberitahuan belum dibaca'), findsOneWidget);

    await tester.tap(find.text('Pengingat janji konsultasi'));
    await tester.pumpAndSettle();
    expect(find.text('3 pemberitahuan belum dibaca'), findsOneWidget);

    await tester.tap(find.byTooltip('Tandai semua dibaca'));
    await tester.pumpAndSettle();
    expect(find.text('Semua sudah diperiksa'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Belum dibaca'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada notifikasi baru'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Kembali ke beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Janji').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsOneWidget);
  });

  testWidgets('Notifications page adapts to phone, tablet, and laptop widths', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(320, 720),
      const Size(390, 844),
      const Size(800, 900),
      const Size(1200, 900),
    ]) {
      tester.view.physicalSize = size;
      await _pumpRegisteredApp(tester);
      await tester.pump();

      await tester.tap(find.byTooltip('Notifikasi').first);
      await tester.pumpAndSettle();
      expect(find.text('Pemberitahuan terbaru'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport $size');
      await tester.tap(find.byTooltip('Kembali ke beranda'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Articles can be filtered and opened', (
    WidgetTester tester,
  ) async {
    await _pumpRegisteredApp(tester);

    await tester.tap(find.text('Artikel').first);
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi berdasarkan topik'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Nutrisi'));
    await tester.pumpAndSettle();
    expect(find.text('1 artikel'), findsOneWidget);
    final articleTitle = find.text('Isi Piring Sehat Sehari-hari');
    expect(articleTitle, findsOneWidget);

    await tester.ensureVisible(articleTitle);
    await tester.tap(articleTitle);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Informasi ini bersifat edukatif dan tidak menggantikan diagnosis atau saran dari tenaga kesehatan.',
      ),
      findsOneWidget,
    );

    final backButton = find.byTooltip('Kembali ke artikel');
    await tester.ensureVisible(backButton);
    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi berdasarkan topik'), findsOneWidget);
  });

  testWidgets('Profile details and account settings work', (
    WidgetTester tester,
  ) async {
    await _pumpRegisteredApp(tester);

    await tester.tap(find.text('Profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);
    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Pengaturan Akun'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit profil').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Rina Pratiwi');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Rina Pratiwi'), findsOneWidget);

    final notificationSwitch = find.byType(Switch);
    await tester.ensureVisible(notificationSwitch);
    await tester.tap(notificationSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(notificationSwitch).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Profile avatars open the profile from every main page', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpRegisteredApp(tester);

    await tester.tap(find.byTooltip('Buka profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);

    await tester.tap(find.text('Janji').first);
    await tester.pumpAndSettle();
    final doctorAvatar = find.byTooltip('Buka profil').at(1);
    await tester.ensureVisible(doctorAvatar);
    await tester.tap(doctorAvatar);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);

    await tester.tap(find.text('Janji').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);

    await tester.tap(find.text('Artikel').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);

    tester.view.physicalSize = const Size(1200, 900);
    await _pumpRegisteredApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Profil saya'), findsOneWidget);
  });

  testWidgets('Articles page adapts to phone, tablet, and laptop widths', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(320, 720),
      const Size(360, 800),
      const Size(800, 900),
      const Size(1200, 900),
    ]) {
      tester.view.physicalSize = size;
      await _pumpRegisteredApp(tester);
      await tester.pump();

      await tester.tap(find.text('Artikel').first);
      await tester.pumpAndSettle();

      expect(find.text('Artikel terbaru'), findsOneWidget);
      expect(find.text('Jelajahi berdasarkan topik'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });

  testWidgets('Profile page adapts to phone, tablet, and laptop widths', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(320, 720),
      const Size(360, 800),
      const Size(800, 900),
      const Size(1200, 900),
    ]) {
      tester.view.physicalSize = size;
      await _pumpRegisteredApp(tester);
      await tester.pump();

      await tester.tap(find.text('Profil').first);
      await tester.pumpAndSettle();

      expect(find.text('Informasi Pribadi'), findsOneWidget);
      expect(find.text('Pengaturan Akun'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });

  testWidgets('Dashboard remains visible at phone and tablet sizes', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(320, 720),
      const Size(360, 800),
      const Size(600, 1100),
      const Size(800, 900),
    ]) {
      tester.view.physicalSize = size;
      await _pumpRegisteredApp(tester);

      expect(find.text('Layanan Kesehatan'), findsOneWidget);
      expect(find.text('Artikel untuk Anda'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport $size');
    }
  });
}

Future<void> _pumpRegisteredApp(WidgetTester tester) async {
  await tester.pumpWidget(HealthApp(key: UniqueKey()));
  await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), 'Rina Amelia');
  await tester.enterText(find.byType(TextFormField).at(1), 'rina@example.com');
  await tester.enterText(find.byType(TextFormField).at(2), 'rahasia123');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Daftar'));
  await tester.pumpAndSettle();
}
