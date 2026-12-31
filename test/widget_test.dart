import 'dart:ui' show Size;

import 'package:flutter/material.dart' show ActionChip, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:fitsantai/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('data program lengkap 6 program x 6 gerakan', () {
    expect(kPrograms.keys, containsAll(['pria', 'wanita']));
    for (final gender in kPrograms.values) {
      expect(gender.keys, containsAll(['newbie', 'novice', 'advance']));
      for (final program in gender.values) {
        expect(program.exercises.length, 6);
        for (final e in program.exercises) {
          expect(e.asset, startsWith('assets/exercises/'));
          expect(e.steps, isNotEmpty);
          expect(e.manfaat, isNotEmpty, reason: e.name);
          expect(e.menguatkan, isNotEmpty, reason: e.name);
          expect(e.tipsPelatih, isNotEmpty, reason: e.name);
        }
      }
    }
  });

  testWidgets('pertama buka: splash -> pilih porsi -> pilih level -> menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitSantaiApp());
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Splash screen logo + nama, belum masuk menu.
    expect(find.text('Fit Santai'), findsOneWidget);
    expect(find.textContaining('Olahraga Harian'), findsOneWidget);
    expect(find.text('Pilih porsimu'), findsNothing);
    expect(find.text('Beranda'), findsNothing);

    // 2. Langkah 1/2: pilih porsi saja, level belum tampil.
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);
    expect(find.text('Pilih porsimu'), findsOneWidget);
    expect(find.text('Pilih levelmu'), findsNothing);

    await tester.tap(find.text('Wanita'));
    await tester.pump();
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pump(const Duration(milliseconds: 300));

    // Dialog kunci porsi sebelum lanjut.
    expect(
      find.textContaining('Pilihan Wanita tidak bisa diubah'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ya, Lanjut'));
    await tester.pump(const Duration(milliseconds: 300));

    // 3. Langkah 2/2: pilih level saja, kartu porsi tidak tampil lagi.
    expect(find.text('Langkah 2 dari 2'), findsOneWidget);
    expect(find.text('Pilih levelmu'), findsOneWidget);
    expect(find.text('Pilih porsimu'), findsNothing);
    expect(find.text('Pria'), findsNothing);

    // Novice masih terkunci sebelum streak 90 hari.
    await tester.ensureVisible(find.textContaining('Novice ·'));
    await tester.tap(find.textContaining('Novice ·'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('masih terkunci'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.ensureVisible(find.text('Mulai Latihan'));
    await tester.tap(find.text('Mulai Latihan'));
    await tester.pump(const Duration(milliseconds: 300));

    // 4. Masuk Beranda dengan chip pilihan, tanpa selector dobel.
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Wanita · Newbie'), findsOneWidget);
    expect(find.text('Pria'), findsNothing);
    expect(find.text('Advance'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarded_v2'), isTrue);
    expect(prefs.getBool('genderLocked'), isTrue);
    expect(prefs.getString('gender'), 'wanita');
    expect(prefs.getString('level'), 'newbie');
  });

  test('streak harian 90/270, reset bolong, tidak terkunci lagi', () {
    final today = DateTime(2026, 12, 31);
    Set<String> run(int days, {int endOffset = 0}) => {
      for (var i = 0; i < days; i++)
        () {
          final d = today.subtract(Duration(days: endOffset + i));
          return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
              '${d.day.toString().padLeft(2, '0')}';
        }(),
    };

    // 89 hari: Novice masih terkunci, progres tahap 1 = 89/90.
    var s = computeStreakState(run(89), today: today);
    expect(s.currentStreak, 89);
    expect(s.stage, 1);
    expect(s.stageProgress, 89);
    expect(s.noviceUnlocked, isFalse);

    // 90 hari beruntun: Novice terbuka, tahap 2 mulai dari 0.
    s = computeStreakState(run(90), today: today);
    expect(s.noviceUnlocked, isTrue);
    expect(s.stage, 2);
    expect(s.stageProgress, 0);
    expect(s.advanceUnlocked, isFalse);

    // 270 hari beruntun: Advance terbuka.
    s = computeStreakState(run(270), today: today);
    expect(s.advanceUnlocked, isTrue);
    expect(s.stage, 3);

    // Bolong kemarin + hari ini belum aktivitas: streak reset 0.
    s = computeStreakState(run(45, endOffset: 2), today: today);
    expect(s.currentStreak, 0);
    expect(s.stageProgress, 0);
    expect(s.noviceUnlocked, isFalse);

    // Hari ini belum aktivitas tapi kemarin aktif: streak belum putus.
    s = computeStreakState(run(45, endOffset: 1), today: today);
    expect(s.currentStreak, 45);
    expect(s.activeToday, isFalse);

    // Sudah pernah terbuka tidak terkunci lagi walau streak putus;
    // progres tahap 2 reset, Novice tetap terbuka.
    s = computeStreakState(
      run(10),
      noviceUnlockDate: '2026-09-01',
      today: today,
    );
    expect(s.noviceUnlocked, isTrue);
    expect(s.stage, 2);
    expect(s.stageProgress, 10);
    expect(isLevelUnlocked('novice', s), isTrue);
    expect(isLevelUnlocked('advance', s), isFalse);
    expect(highestUnlockedLevel(s), 'novice');

    // Tahap 2 tanpa putus dari hari Novice terbuka: 90+45 hari,
    // progres tahap 2 = 45/180.
    final unlockDay = today.subtract(const Duration(days: 45));
    final unlockKey =
        '${unlockDay.year}-${unlockDay.month.toString().padLeft(2, '0')}-'
        '${unlockDay.day.toString().padLeft(2, '0')}';
    s = computeStreakState(run(135), noviceUnlockDate: unlockKey, today: today);
    expect(s.stage, 2);
    expect(s.stageProgress, 45);

    // Minggu libur wajib auto-pass: Jumat+Sabtu aktif, Minggu tanpa
    // check-in, Senin aktif -> streak 4 hari, tidak putus.
    // 2027-01-01 Jumat, 01-02 Sabtu, 01-03 Minggu, 01-04 Senin.
    s = computeStreakState({
      '2027-01-01',
      '2027-01-02',
      '2027-01-04',
    }, today: DateTime(2027, 1, 4));
    expect(s.currentStreak, 4);
    // Senin bolong, Selasa aktif -> streak mulai lagi dari 1.
    s = computeStreakState({
      '2027-01-01',
      '2027-01-02',
      '2027-01-05',
    }, today: DateTime(2027, 1, 5));
    expect(s.currentStreak, 1);
    // Advance tidak latihan Minggu.
    expect(kLevels['advance']!.$3, [1, 2, 3, 5, 6]);
  });

  testWidgets('pengguna +2: splash -> Beranda, porsi terkunci, ganti level', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'onboarded_v2': true,
      'gender': 'pria',
      'level': 'newbie',
      'sessions': ['2026-12-30'],
      'weights': ['2026-12-30|72.5'],
    });
    await tester.pumpWidget(const FitSantaiApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Splash dulu, lalu langsung Beranda tanpa onboarding ulang.
    expect(find.text('Beranda'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Pria · Newbie'), findsOneWidget);
    expect(find.text('Pilih porsimu'), findsNothing);
    expect(find.text('Makanan'), findsOneWidget);

    // Migrasi: porsi lama terkunci apa adanya.
    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('genderLocked'), isTrue);
    expect(prefs.getString('gender'), 'pria');

    // Chip membuka Ganti Level saja — tidak ada UI ganti porsi.
    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    expect(find.text('Ganti Level'), findsOneWidget);
    expect(find.text('Porsi: Pria (tetap)'), findsOneWidget);
    expect(find.text('Pilih porsimu'), findsNothing);
    expect(find.text('Wanita'), findsNothing);
    expect(find.text('Pilih levelmu'), findsOneWidget);

    // Simpan level tetap bekerja dan kembali ke Beranda.
    await tester.ensureVisible(find.text('Simpan Pilihan'));
    await tester.tap(find.text('Simpan Pilihan'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Beranda'), findsOneWidget);
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('gender'), 'pria');
    expect(prefs.getString('level'), 'newbie');
  });

  testWidgets('wanita: tab Diet, tujuan, menu, checklist', (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'onboarded_v2': true,
      'genderLocked': true,
      'gender': 'wanita',
      'level': 'newbie',
    });
    await tester.pumpWidget(const FitSantaiApp());
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.text('Diet'), findsOneWidget);
    expect(find.text('Makanan'), findsNothing);
    await tester.tap(find.text('Diet'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Diet Wanita'), findsOneWidget);
    expect(find.text('Turun berat badan'), findsOneWidget);
    expect(find.text('Jaga berat'), findsOneWidget);
    expect(find.text('Bentuk badan'), findsOneWidget);
    expect(find.text('Menu 7 Hari'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Checklist Hari Ini'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Checklist Hari Ini'), findsOneWidget);
    expect(find.textContaining('Air putih 0 dari 8 gelas'), findsOneWidget);
    // Ganti tujuan tersimpan.
    await tester.scrollUntilVisible(
      find.text('Bentuk badan'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Bentuk badan'));
    await tester.pump(const Duration(milliseconds: 300));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('dietGoal'), 'bentuk');
    expect(find.textContaining('Protein lebih tinggi'), findsOneWidget);
  });

  testWidgets('pria: tab Makanan tetap, tanpa Diet', (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'onboarded_v2': true,
      'genderLocked': true,
      'gender': 'pria',
      'level': 'newbie',
    });
    await tester.pumpWidget(const FitSantaiApp());
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Diet'), findsNothing);
    await tester.tap(find.text('Makanan'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Makanan Pendukung Latihan'), findsOneWidget);
    expect(find.text('Diet Wanita'), findsNothing);
  });
}
