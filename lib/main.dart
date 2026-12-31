import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitSantaiApp());
}

// ---------------------------------------------------------------- data

class Exercise {
  const Exercise(
    this.name,
    this.dose,
    this.asset,
    this.tag,
    this.steps,
    this.warn, {
    this.fullAsset,
  });
  final String name;
  final String dose;
  final String asset;
  final String? fullAsset;
  final String tag;
  final List<String> steps;
  final String warn;
  String get detailAsset => fullAsset ?? asset;

  /// Manfaat gerakan (bagus untuk apa) — lihat kExerciseBenefits.
  String get manfaat => kExerciseBenefits[name]?.$1 ?? '';

  /// Bagian tubuh yang dikuatkan gerakan ini.
  String get menguatkan => kExerciseBenefits[name]?.$2 ?? '';

  /// Tips pelatih (aba-aba bentuk) — lihat kCoachTips.
  String get tipsPelatih => kCoachTips[name] ?? '';
}

/// Manfaat tiap gerakan: (bagus untuk, menguatkan). Ditulis sekali per
/// nama gerakan agar gerakan yang dipakai di beberapa program konsisten.
const Map<String, (String, String)> kExerciseBenefits = {
  'Pemanasan + mobilitas': (
    'Menyiapkan sendi dan otot sebelum latihan, mengurangi risiko cedera dan pegal sesudahnya',
    'Kelenturan leher, bahu, pinggang, lutut, dan pergelangan',
  ),
  'Push-up dinding': (
    'Fondasi kekuatan dorong untuk pemula sebelum push-up di lantai',
    'Dada, bahu depan, dan trisep',
  ),
  'Push-up lutut': (
    'Jembatan menuju push-up standar dengan beban lebih ringan',
    'Dada, bahu, trisep, dan otot inti',
  ),
  'Push-up standar': (
    'Latihan dorong utama untuk tubuh atas yang kuat dan stabil',
    'Dada, bahu, trisep, dan otot inti',
  ),
  'Archer push-up': (
    'Melatih kekuatan dorong satu sisi, langkah menuju push-up satu tangan',
    'Dada, trisep, dan bahu (bergantian sisi)',
  ),
  'Diamond push-up': (
    'Fokus ekstra ke lengan belakang untuk dorongan yang lebih kuat',
    'Trisep, dada bagian dalam, dan bahu',
  ),
  'Pike push-up ringan': (
    'Pengenalan latihan bahu dengan beban tubuh sendiri',
    'Bahu dan trisep',
  ),
  'Pike push-up': (
    'Membangun kekuatan bahu untuk gerakan menekan ke atas',
    'Bahu, trisep, dan punggung atas',
  ),
  'Handstand wall hold': (
    'Melatih kekuatan dan keseimbangan tubuh atas tingkat lanjut',
    'Bahu, lengan, otot inti, dan keseimbangan',
  ),
  'Chair dip': (
    'Menguatkan lengan belakang untuk mendorong dan bangun dari duduk',
    'Trisep, bahu depan, dan dada bawah',
  ),
  'Squat pakai kursi': (
    'Latihan kaki aman untuk pemula, bangun-duduk jadi lebih ringan',
    'Paha depan, bokong, dan betis',
  ),
  'Squat standar': (
    'Gerakan dasar kaki untuk aktivitas harian yang lebih ringan',
    'Paha, bokong, betis, dan otot inti',
  ),
  'Jump squat': (
    'Melatih daya ledak kaki dan kebugaran jantung-paru',
    'Paha, bokong, betis, dan power kaki',
  ),
  'Bulgarian split squat': (
    'Menguatkan kaki satu per satu dan memperbaiki keseimbangan',
    'Paha, bokong, dan keseimbangan',
  ),
  'Reverse lunge': (
    'Kaki kuat dan seimbang untuk naik tangga dan berjalan jauh',
    'Paha, bokong, dan keseimbangan',
  ),
  'Glute bridge': (
    'Mengaktifkan bokong dan membantu pinggang terasa lebih ringan',
    'Bokong, paha belakang, dan pinggul',
  ),
  'Hip thrust di sofa': (
    'Latihan bokong utama untuk pinggul yang kuat',
    'Bokong dan paha belakang',
  ),
  'Single-leg hip thrust': (
    'Bokong dan pinggul kuat sebelah-sebelah, seimbang kiri-kanan',
    'Bokong, paha belakang, dan stabilitas pinggul',
  ),
  'Glute kickback': (
    'Mengencangkan bokong dengan gerakan terkendali',
    'Bokong dan pinggul',
  ),
  'Bird-dog': (
    'Melatih kestabilan punggung dan koordinasi tubuh',
    'Otot inti, punggung bawah, dan bokong',
  ),
  'Dead bug': (
    'Melatih otot perut dalam sambil menjaga punggung tetap aman',
    'Otot perut dalam dan kestabilan pinggang',
  ),
  'Plank': (
    'Fondasi otot inti untuk postur dan kestabilan tubuh',
    'Perut, pinggang, bahu, dan bokong',
  ),
  'Side plank': (
    'Menguatkan sisi tubuh untuk pinggang yang stabil',
    'Otot perut samping, pinggul, dan bahu',
  ),
  'Hollow body hold': (
    'Otot inti kuat untuk kontrol tubuh di gerakan tingkat lanjut',
    'Perut dalam dan fleksor pinggul',
  ),
  'Superman hold': (
    'Menguatkan punggung belakang untuk postur yang lebih tegak',
    'Punggung bawah, bokong, dan bahu belakang',
  ),
  'Marching in place': (
    'Kardio ringan untuk jantung dan pemanasan sirkulasi',
    'Kaki, pinggul, dan daya tahan jantung-paru',
  ),
  'Mountain climber': (
    'Kardio plus otot inti dalam satu gerakan',
    'Perut, bahu, kaki, dan daya tahan',
  ),
  'Burpee': (
    'Latihan seluruh tubuh untuk kebugaran dan daya tahan maksimal',
    'Seluruh tubuh: kaki, dada, lengan, dan jantung-paru',
  ),
  'Sprint di tempat': (
    'Finisher kardio untuk kecepatan kaki dan stamina',
    'Kaki, pinggul, dan daya tahan jantung-paru',
  ),
};

/// Tips pelatih tiap gerakan: aba-aba bentuk yang benar, ditulis
/// sekali per nama gerakan (seperti kExerciseBenefits).
const Map<String, String> kCoachTips = {
  'Pemanasan + mobilitas': 'Gerak pelan dan terkendali, napas tetap santai.',
  'Push-up dinding': 'Badan lurus seperti papan, siku menekuk ±45° dari badan.',
  'Push-up lutut': 'Pinggul sejajar bahu, jangan menungging atau melorot.',
  'Push-up standar':
      'Kencangkan perut dan bokong, dada turun mendekati lantai.',
  'Archer push-up':
      'Lengan lurus tetap tegang, berat badan condong ke lengan yang menekuk.',
  'Diamond push-up': 'Siku rapat ke badan, dorong lewat telapak tangan.',
  'Pike push-up ringan': 'Pinggul tinggi, kepala turun di antara kedua tangan.',
  'Pike push-up': 'Tekan lantai menjauh, punggung tetap panjang.',
  'Handstand wall hold': 'Jari tangan mencengkeram lantai, perut dikencangkan.',
  'Chair dip': 'Bahu jauh dari telinga, turun sampai siku ±90°.',
  'Squat pakai kursi': 'Dorong tumit, lutut searah jari kaki.',
  'Squat standar': 'Dada tegak, pinggul turun ke belakang seperti mau duduk.',
  'Jump squat':
      'Mendarat pelan dengan lutut menekuk, langsung siap lompat lagi.',
  'Bulgarian split squat': 'Badan tegak, lutut depan searah jari kaki.',
  'Reverse lunge': 'Langkah ke belakang cukup jauh, badan tetap tegak.',
  'Glute bridge': 'Dorong lewat tumit, remas bokong di posisi atas 1 detik.',
  'Hip thrust di sofa':
      'Dagu sedikit menunduk, remas bokong sampai pinggul sejajar lutut.',
  'Single-leg hip thrust':
      'Pinggul tetap rata, jangan miring ke sisi kaki yang terangkat.',
  'Glute kickback': 'Pinggul diam menghadap lantai, gerak hanya dari bokong.',
  'Bird-dog': 'Punggung rata seperti meja, gerak pelan tanpa goyang.',
  'Dead bug': 'Punggung bawah tetap menempel lantai sepanjang gerakan.',
  'Plank': 'Badan satu garis, jangan menahan napas.',
  'Side plank': 'Pinggul terangkat, badan lurus dari kepala sampai kaki.',
  'Hollow body hold': 'Punggung bawah menekan lantai, rusuk turun.',
  'Superman hold': 'Angkat secukupnya, leher tetap netral menghadap lantai.',
  'Marching in place': 'Lutut setinggi pinggul, ayun lengan berlawanan.',
  'Mountain climber': 'Pinggul stabil, lutut ditarik cepat bergantian.',
  'Burpee': 'Mendarat pelan, berdiri tegak penuh di akhir tiap repetisi.',
  'Sprint di tempat':
      'Langkah ringan dan cepat, badan sedikit condong ke depan.',
};

// ------------------------------------------------------ diet wanita
//
// Tab Diet khusus porsi Wanita (keputusan user 31 Des 2026). Menu
// Indonesia terjangkau, tanpa diet ekstrem dan tanpa klaim medis.

class DietMeal {
  const DietMeal(this.label, this.menu, this.kkal, this.protein);
  final String label;
  final String menu;
  final int kkal;
  final int protein;
}

class DietDay {
  const DietDay(this.day, this.meals, this.note);
  final String day;
  final List<DietMeal> meals;

  /// Sorotan gizi hari ini (zat besi/kalsium/serat/protein).
  final String note;
  int get totalKkal => meals.fold(0, (a, m) => a + m.kkal);
  int get totalProtein => meals.fold(0, (a, m) => a + m.protein);
}

const kDietDays = <DietDay>[
  DietDay('Senin', [
    DietMeal('Sarapan', 'Oatmeal + susu + pisang + 1 telur rebus', 380, 18),
    DietMeal(
      'Makan siang',
      'Nasi merah + ayam panggang + tumis bayam + tempe',
      520,
      38,
    ),
    DietMeal('Camilan', 'Yogurt plain + pepaya', 150, 8),
    DietMeal(
      'Makan malam',
      'Sup tahu sayur + nasi porsi sedang + telur',
      450,
      24,
    ),
  ], 'Bayam + ayam membantu zat besi; yogurt menambah kalsium.'),
  DietDay('Selasa', [
    DietMeal('Sarapan', 'Roti gandum + telur dadar + susu', 390, 20),
    DietMeal('Makan siang', 'Nasi + ikan kembung + sayur asem + tahu', 540, 36),
    DietMeal('Camilan', 'Pisang + kacang rebus segenggam', 180, 6),
    DietMeal(
      'Makan malam',
      'Tumis tempe kacang panjang + nasi + telur rebus',
      460,
      26,
    ),
  ], 'Ikan kembung: protein + omega-3 terjangkau; kacang menambah serat.'),
  DietDay('Rabu', [
    DietMeal('Sarapan', 'Bubur kacang hijau + susu + 1 telur rebus', 400, 19),
    DietMeal(
      'Makan siang',
      'Nasi merah + daging ayam semur + brokoli wortel',
      530,
      37,
    ),
    DietMeal('Camilan', 'Apel/pir + yogurt plain', 160, 7),
    DietMeal('Makan malam', 'Pecel sayur + tempe + nasi porsi sedang', 470, 23),
  ], 'Kacang hijau dan sayur warna-warni kaya serat dan folat.'),
  DietDay('Kamis', [
    DietMeal('Sarapan', 'Ubi kukus + susu + telur rebus 2 butir', 410, 21),
    DietMeal(
      'Makan siang',
      'Nasi + lele goreng air-fryer/panggang + lalap + sambal',
      550,
      35,
    ),
    DietMeal('Camilan', 'Edamame/kacang kedelai rebus', 170, 12),
    DietMeal('Makan malam', 'Capcay tahu ayam + nasi porsi sedang', 460, 27),
  ], 'Edamame dan tahu: protein nabati + kalsium.'),
  DietDay('Jumat', [
    DietMeal('Sarapan', 'Nasi + telur balado + tumis kangkung', 420, 18),
    DietMeal(
      'Makan siang',
      'Nasi merah + ayam bakar + urap sayur + tempe',
      540,
      38,
    ),
    DietMeal('Camilan', 'Smoothie pisang + susu + oat', 190, 8),
    DietMeal(
      'Makan malam',
      'Soto ayam bening + nasi porsi sedang + telur',
      450,
      28,
    ),
  ], 'Kangkung dan urap: zat besi nabati, bantu dengan buah vitamin C.'),
  DietDay('Sabtu', [
    DietMeal('Sarapan', 'Pancake oat pisang + yogurt', 390, 15),
    DietMeal(
      'Makan siang',
      'Nasi + ikan kembung balado + tumis buncis + tahu',
      550,
      36,
    ),
    DietMeal('Camilan', 'Mangga/jeruk + kacang rebus', 170, 5),
    DietMeal(
      'Makan malam',
      'Tempe bacem + sayur bening bayam jagung + nasi',
      470,
      24,
    ),
  ], 'Buah vitamin C membantu penyerapan zat besi dari bayam.'),
  DietDay('Minggu', [
    DietMeal('Sarapan', 'Nasi + ayam suwir + sayur + susu', 430, 24),
    DietMeal(
      'Makan siang',
      'Nasi merah + telur + tempe orek + sayur lodeh ringan',
      530,
      27,
    ),
    DietMeal('Camilan', 'Yogurt + pisang', 160, 8),
    DietMeal('Makan malam', 'Sup ikan sayur + nasi porsi sedang', 450, 30),
  ], 'Hari libur latihan: tetap cukup protein dan serat, porsi santai.'),
];

const kDietGoals = <String, (String, String)>{
  'turun': (
    'Turun berat badan',
    'Defisit ringan sekitar 300–500 kkal dari kebutuhan harian. '
        'Menu di bawah ±1.500–1.600 kkal; sesuaikan porsi nasi '
        '±3–4 sendok makan bila berat tidak bergerak 2–3 minggu. '
        'Target realistis 0,25–0,5 kg per minggu, bukan diet ekstrem.',
  ),
  'jaga': (
    'Jaga berat',
    'Makan di sekitar kebutuhan harian (maintenance). Bila berat '
        'turun terus, tambah porsi nasi/ubi; bila naik terus, kurangi '
        'sedikit camilan dan gorengan.',
  ),
  'bentuk': (
    'Bentuk badan',
    'Protein lebih tinggi (target ±1,6 g/kg berat badan) dan kalori '
        'cukup agar otot terbentuk. Tambah 1 telur/susu/tempe di '
        'camilan dan jangan lewatkan makan sesudah latihan.',
  ),
};

const kDietShopping = <String, List<String>>{
  'Protein': [
    'Telur 1 papan (30 butir)',
    'Dada/paha ayam 1 kg',
    'Ikan kembung 500 g',
    'Lele 500 g',
    'Tempe 4 papan',
    'Tahu 10 buah',
    'Susu UHT plain 1 liter',
    'Yogurt plain 4 cup',
    'Edamame/kacang kedelai 250 g',
  ],
  'Sayur & buah': [
    'Bayam 2 ikat',
    'Kangkung 1 ikat',
    'Brokoli + wortel 500 g',
    'Kacang panjang + buncis 500 g',
    'Sayur sop/capcay 1 paket',
    'Pisang 1 sisir',
    'Pepaya/apel/jeruk/mangga secukupnya',
    'Jagung manis 2 buah',
  ],
  'Karbohidrat': [
    'Beras merah/putih 2 kg',
    'Oatmeal 500 g',
    'Ubi 1 kg',
    'Roti gandum 1 bungkus',
    'Kacang hijau 250 g',
  ],
  'Lain-lain': [
    'Kacang tanah rebus 250 g',
    'Bumbu dapur: bawang, cabai, kunyit, jahe, lengkuas',
    'Minyak secukupnya (pakai sedikit)',
    'Kecap dan sambal secukupnya',
  ],
};

class SelfCare {
  const SelfCare(this.title, this.duration, this.asset, this.steps);
  final String title;
  final String duration;
  final String asset;
  final List<String> steps;
}

const kSelfCare = <SelfCare>[
  SelfCare('Morning Stretch', '5 menit', 'assets/exercises/w01_pemanasan.jpg', [
    'Bangun, duduk di tepi kasur, tarik napas dalam 3 kali.',
    'Putar leher dan bahu pelan ke dua arah, masing-masing 30 detik.',
    'Rentangkan tangan ke atas sambil jinjit, tahan 15 detik, ulangi 3 kali.',
    'Tekuk badan ke samping bergantian, 30 detik per sisi.',
    'Putar pinggang dan pergelangan kaki pelan, lalu jalan di tempat 1 menit.',
  ]),
  SelfCare('Postur Tegak', '5 menit', 'assets/exercises/w05_birddog.jpg', [
    'Berdiri membelakangi dinding: tumit, bokong, punggung, kepala menempel.',
    'Tarik dagu sedikit ke belakang, tahan 20 detik, ulangi 3 kali.',
    'Remas tulang belikat seperti menjepit pensil, tahan 10 detik x 5.',
    'Bird-dog pelan 6 kali per sisi, punggung tetap rata.',
    'Jalan santai 1 menit sambil menjaga dada terbuka dan bahu rileks.',
  ]),
  SelfCare(
    'Relaksasi Leher & Bahu',
    '5 menit',
    'assets/exercises/w12_kickback.jpg',
    [
      'Duduk tegak, miringkan kepala ke kanan sampai terasa regang, tahan 30 detik.',
      'Ganti sisi kiri, tahan 30 detik.',
      'Putar bahu ke belakang 10 kali, lalu ke depan 10 kali.',
      'Silangkan satu lengan di depan dada, tahan dengan lengan lain 30 detik per sisi.',
      'Tarik napas dalam, hembuskan pelan sambil menurunkan bahu, ulangi 5 kali.',
    ],
  ),
  SelfCare(
    'Peregangan Sebelum Tidur',
    '7 menit',
    'assets/exercises/w03_glute_bridge.jpg',
    [
      'Duduk bersila, tekuk badan ke depan sejauh nyaman, tahan 45 detik.',
      'Luruskan satu kaki, raih ujung kaki pelan, 40 detik per sisi.',
      'Posisi anak (child pose): duduk di tumit, tangan ke depan, 1 menit.',
      'Berbaring, tarik satu lutut ke dada 40 detik per sisi.',
      'Berbaring telentang, napas dalam pelan 1 menit sampai badan rileks.',
    ],
  ),
];

class Program {
  const Program(this.title, this.minutes, this.focus, this.exercises);
  final String title;
  final int minutes;
  final List<String> focus;
  final List<Exercise> exercises;
}

const _warmSteps = [
  'Putar leher pelan — 30 detik',
  'Putar bahu & ayun lengan — 30 detik',
  'Putar pinggang — 30 detik',
  'Angkat lutut pelan bergantian — 60 detik',
  'Putar pergelangan kaki & tangan — 30 detik',
];
const _warmWarn = 'Gerakannya pelan saja, jangan dipaksa sampai sakit.';

const Map<String, Map<String, Program>> kPrograms = {
  'pria': {
    'newbie': Program(
      'Full Body Ringan',
      25,
      ['Dada', 'Bahu', 'Kaki'],
      [
        Exercise(
          'Pemanasan + mobilitas',
          '3 menit',
          'assets/exercises/p01_pemanasan.jpg',
          'Wajib',
          _warmSteps,
          _warmWarn,
        ),
        Exercise(
          'Push-up dinding',
          '3 set × 15',
          'assets/exercises/p02_push_dinding.jpg',
          'Dada',
          [
            'Tangan di dinding setinggi dada',
            'Tekuk siku, badan mendekat ke dinding',
            'Dorong kembali sampai tangan lurus',
          ],
          'Badan lurus seperti papan, jangan melengkung.',
        ),
        Exercise(
          'Squat pakai kursi',
          '3 set × 10',
          'assets/exercises/p03_squat_kursi.jpg',
          'Kaki',
          [
            'Berdiri di depan kursi',
            'Turunkan pinggul seperti mau duduk',
            'Sentuh kursi sebentar, lalu berdiri',
          ],
          'Lutut searah ujung kaki.',
        ),
        Exercise(
          'Pike push-up ringan',
          '3 set × 8',
          'assets/exercises/p04_pike_ringan.jpg',
          'Bahu',
          [
            'Posisi seperti huruf V terbalik, pinggul ke atas',
            'Tekuk siku, kepala turun mendekati lantai',
            'Dorong naik kembali',
          ],
          'Jangan paksa leher; berhenti bila pusing.',
        ),
        Exercise(
          'Glute bridge',
          '3 set × 12',
          'assets/exercises/p05_glute_bridge.jpg',
          'Pinggul',
          [
            'Tidur telentang, lutut ditekuk',
            'Angkat pinggul sampai badan lurus',
            'Tahan 1 detik, turunkan pelan',
          ],
          'Dorong lewat tumit.',
        ),
        Exercise(
          'Marching in place',
          '3 × 40 detik',
          'assets/exercises/p06_marching.jpg',
          'Kardio',
          [
            'Jalan di tempat',
            'Angkat lutut bergantian',
            'Ayunkan lengan mengikuti langkah',
          ],
          'Jaga napas tetap teratur.',
        ),
      ],
    ),
    'novice': Program(
      'Upper Body + Core',
      45,
      ['Dada', 'Trisep', 'Punggung'],
      [
        Exercise(
          'Push-up standar',
          '4 set × 15',
          'assets/exercises/p07_push_standar.jpg',
          'Dada',
          [
            'Tangan di lantai selebar bahu',
            'Turunkan dada mendekati lantai',
            'Dorong naik sampai tangan lurus',
          ],
          'Badan lurus, pinggul jangan turun.',
          fullAsset: 'assets/exercises/p07_push_standar_full.jpg',
        ),
        Exercise(
          'Pike push-up',
          '4 set × 10',
          'assets/exercises/p08_pike.jpg',
          'Bahu',
          [
            'Pinggul ke atas membentuk V terbalik',
            'Kepala turun ke arah lantai di antara tangan',
            'Dorong naik dengan bahu',
          ],
          'Siku mengarah ke belakang, bukan melebar.',
        ),
        Exercise(
          'Chair dip',
          '3 set × 12',
          'assets/exercises/p09_chair_dip.jpg',
          'Trisep',
          [
            'Tangan memegang tepi kursi di belakang badan',
            'Turunkan badan dengan menekuk siku',
            'Dorong naik kembali',
          ],
          'Kursi harus stabil, menempel dinding.',
        ),
        Exercise(
          'Superman hold',
          '3 set × 15',
          'assets/exercises/p10_superman.jpg',
          'Punggung',
          [
            'Tidur tengkurap, tangan lurus ke depan',
            'Angkat tangan, dada, dan kaki bersamaan',
            'Tahan 1–2 detik, turunkan pelan',
          ],
          'Pandangan ke lantai agar leher aman.',
        ),
        Exercise(
          'Plank',
          '3 × 60 detik',
          'assets/exercises/p11_plank.jpg',
          'Core',
          [
            'Siku di lantai, badan lurus',
            'Kencangkan perut dan pinggul',
            'Tahan sambil bernapas',
          ],
          'Berhenti bila pinggang mulai sakit.',
        ),
        Exercise(
          'Mountain climber',
          '3 × 40 detik',
          'assets/exercises/p12_mountain.jpg',
          'Kardio',
          [
            'Posisi push-up, tangan di lantai',
            'Tarik lutut ke dada bergantian dengan cepat',
            'Pinggul tetap rendah dan stabil',
          ],
          'Jangan tahan napas.',
        ),
      ],
    ),
    'advance': Program(
      'Push Day + HIIT',
      60,
      ['Dada', 'Bahu', 'HIIT'],
      [
        Exercise(
          'Archer push-up',
          '4 set × 10 / sisi',
          'assets/exercises/p13_archer.jpg',
          'Dada',
          [
            'Satu tangan menekuk, satu lurus ke samping',
            'Turun ke arah tangan yang menekuk',
            'Dorong naik, selesaikan satu sisi lalu ganti',
          ],
          'Mulai dari repetisi sedikit dulu.',
        ),
        Exercise(
          'Handstand wall hold',
          '4 × 45 detik',
          'assets/exercises/p14_handstand.jpg',
          'Bahu',
          [
            'Tangan di lantai dekat dinding',
            'Naikkan kaki bersandar ke dinding',
            'Tahan badan lurus, turun dengan terkendali',
          ],
          'Wajib ada dinding; berhenti bila pusing.',
        ),
        Exercise(
          'Diamond push-up',
          '4 set × 18',
          'assets/exercises/p15_diamond.jpg',
          'Trisep',
          [
            'Tangan rapat di bawah dada membentuk belah ketupat',
            'Turunkan dada ke arah tangan',
            'Dorong naik sampai lurus',
          ],
          'Siku rapat ke badan.',
        ),
        Exercise(
          'Burpee',
          '4 set × 15',
          'assets/exercises/p16_burpee.jpg',
          'HIIT',
          [
            'Jongkok, tangan ke lantai',
            'Lompat kaki ke belakang, lalu kembali',
            'Berdiri dan lompat kecil',
          ],
          'Turunkan tempo bila napas kacau.',
        ),
        Exercise(
          'Hollow body hold',
          '4 × 60 detik',
          'assets/exercises/p17_hollow.jpg',
          'Core',
          [
            'Tidur telentang, punggung menempel lantai',
            'Angkat bahu dan kaki sedikit',
            'Tahan posisi seperti perahu',
          ],
          'Punggung bawah jangan terangkat dari lantai.',
        ),
        Exercise(
          'Sprint di tempat',
          '6 × 40 detik',
          'assets/exercises/p18_sprint.jpg',
          'Finisher',
          [
            'Lari di tempat secepat yang terkendali',
            'Lutut naik tinggi, lengan mengayun',
            'Istirahat 40 detik antar set',
          ],
          'Mendarat dengan ujung kaki, lutut menekuk.',
        ),
      ],
    ),
  },
  'wanita': {
    'newbie': Program(
      'Full Body Ringan',
      25,
      ['Kaki', 'Pinggul', 'Core'],
      [
        Exercise(
          'Pemanasan + mobilitas',
          '3 menit',
          'assets/exercises/w01_pemanasan.jpg',
          'Wajib',
          _warmSteps,
          _warmWarn,
        ),
        Exercise(
          'Squat pakai kursi',
          '3 set × 12',
          'assets/exercises/w02_squat_kursi.jpg',
          'Kaki',
          [
            'Berdiri di depan kursi',
            'Turunkan pinggul seperti mau duduk',
            'Sentuh kursi sebentar, lalu berdiri',
          ],
          'Lutut searah ujung kaki.',
        ),
        Exercise(
          'Glute bridge',
          '3 set × 15',
          'assets/exercises/w03_glute_bridge.jpg',
          'Pinggul',
          [
            'Tidur telentang, lutut ditekuk',
            'Angkat pinggul sampai badan lurus',
            'Tahan 1 detik, turunkan pelan',
          ],
          'Remas pinggul di posisi atas.',
        ),
        Exercise(
          'Push-up dinding',
          '3 set × 10',
          'assets/exercises/w04_push_dinding.jpg',
          'Dada',
          [
            'Tangan di dinding setinggi dada',
            'Tekuk siku, badan mendekat',
            'Dorong kembali sampai lurus',
          ],
          'Badan lurus seperti papan.',
        ),
        Exercise(
          'Bird-dog',
          '3 set × 10 / sisi',
          'assets/exercises/w05_birddog.jpg',
          'Core',
          [
            'Posisi merangkak, punggung rata',
            'Luruskan tangan kanan dan kaki kiri',
            'Kembali, lalu ganti sisi',
          ],
          'Pinggul jangan miring.',
        ),
        Exercise(
          'Marching in place',
          '3 × 40 detik',
          'assets/exercises/w06_marching.jpg',
          'Kardio',
          [
            'Jalan di tempat',
            'Angkat lutut bergantian',
            'Ayunkan lengan mengikuti langkah',
          ],
          'Jaga napas tetap teratur.',
        ),
      ],
    ),
    'novice': Program(
      'Lower Body + Core',
      45,
      ['Pinggul', 'Paha', 'Core'],
      [
        Exercise(
          'Squat standar',
          '4 set × 15',
          'assets/exercises/w07_squat_standar.jpg',
          'Kaki',
          [
            'Kaki selebar bahu',
            'Turunkan pinggul ke belakang seperti mau duduk',
            'Berdiri sambil meremas pinggul',
          ],
          'Dada tetap tegak, tumit menempel lantai.',
          fullAsset: 'assets/exercises/w07_squat_standar_full.jpg',
        ),
        Exercise(
          'Hip thrust di sofa',
          '4 set × 15',
          'assets/exercises/w08_hip_thrust.jpg',
          'Pinggul',
          [
            'Punggung atas bersandar di sofa',
            'Angkat pinggul sampai sejajar lutut',
            'Turunkan pelan',
          ],
          'Dagu sedikit menunduk, pandangan ke depan.',
        ),
        Exercise(
          'Reverse lunge',
          '3 set × 10 / sisi',
          'assets/exercises/w09_reverse_lunge.jpg',
          'Paha',
          [
            'Langkah satu kaki ke belakang',
            'Turunkan lutut belakang mendekati lantai',
            'Dorong kembali berdiri',
          ],
          'Pegang dinding bila perlu keseimbangan.',
        ),
        Exercise(
          'Push-up lutut',
          '3 set × 10',
          'assets/exercises/w10_push_lutut.jpg',
          'Dada',
          [
            'Lutut di lantai, tangan selebar bahu',
            'Turunkan dada mendekati lantai',
            'Dorong naik sampai lurus',
          ],
          'Badan lurus dari kepala sampai lutut.',
        ),
        Exercise(
          'Dead bug',
          '3 set × 12',
          'assets/exercises/w11_dead_bug.jpg',
          'Core',
          [
            'Telentang, tangan dan lutut terangkat',
            'Turunkan tangan kanan + kaki kiri bersamaan',
            'Kembali, lalu ganti sisi',
          ],
          'Punggung menempel lantai terus.',
        ),
        Exercise(
          'Glute kickback',
          '3 set × 12 / sisi',
          'assets/exercises/w12_kickback.jpg',
          'Pinggul',
          [
            'Posisi merangkak',
            'Tendang satu kaki ke belakang-atas, lutut menekuk',
            'Turunkan pelan, selesaikan satu sisi',
          ],
          'Pinggul jangan ikut berputar.',
        ),
      ],
    ),
    'advance': Program(
      'Lower Power + HIIT',
      60,
      ['Pinggul', 'Power', 'HIIT'],
      [
        Exercise(
          'Jump squat',
          '4 set × 15',
          'assets/exercises/w13_jump_squat.jpg',
          'Power',
          [
            'Squat seperti biasa',
            'Lompat ke atas setinggi yang terkendali',
            'Mendarat lembut, langsung squat lagi',
          ],
          'Mendarat dengan lutut menekuk.',
        ),
        Exercise(
          'Single-leg hip thrust',
          '4 set × 12 / sisi',
          'assets/exercises/w14_single_hip.jpg',
          'Pinggul',
          [
            'Punggung atas di sofa, satu kaki lurus ke atas',
            'Angkat pinggul dengan satu kaki tumpuan',
            'Turunkan pelan, ganti sisi',
          ],
          'Pinggul tetap sejajar, jangan miring.',
        ),
        Exercise(
          'Bulgarian split squat',
          '4 set × 10 / sisi',
          'assets/exercises/w15_bulgarian.jpg',
          'Paha',
          [
            'Satu kaki di atas kursi di belakang',
            'Turunkan badan lurus ke bawah',
            'Dorong naik lewat kaki depan',
          ],
          'Kursi harus stabil dan tidak bergeser.',
        ),
        Exercise(
          'Push-up standar',
          '4 set × 12',
          'assets/exercises/w16_push_standar.jpg',
          'Dada',
          [
            'Tangan di lantai selebar bahu',
            'Turunkan dada mendekati lantai',
            'Dorong naik sampai lurus',
          ],
          'Badan lurus, pinggul jangan turun.',
        ),
        Exercise(
          'Burpee',
          '4 set × 12',
          'assets/exercises/w17_burpee.jpg',
          'HIIT',
          [
            'Jongkok, tangan ke lantai',
            'Lompat kaki ke belakang, lalu kembali',
            'Berdiri dan lompat kecil',
          ],
          'Jaga tempo tetap terkendali.',
        ),
        Exercise(
          'Side plank',
          '3 × 45 detik / sisi',
          'assets/exercises/w18_side_plank.jpg',
          'Core',
          [
            'Miring, siku di bawah bahu',
            'Angkat pinggul sampai badan lurus',
            'Tahan, lalu ganti sisi',
          ],
          'Badan satu garis lurus.',
        ),
      ],
    ),
  },
};

const kLevels = {
  'newbie': ('Newbie', '3x / minggu', [1, 3, 5]),
  'novice': ('Novice', '4x / minggu', [1, 2, 4, 5]),
  'advance': ('Advance', '5x / minggu', [1, 2, 3, 5, 6]),
};
const kDayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

// Warna brand dari logo resmi (pelari hijau tua + oranye bakar).
const kBrandGreen = Color(0xFF2F5D3A);
const kBrandOrange = Color(0xFFC4502B);
const kPriaAccent = Color(0xFF0F766E);
const kWanitaAccent = Color(0xFFBE185D);

/// Latar aplikasi & splash (samakan dengan launch_background Android
/// agar tidak ada kedip putih saat aplikasi dibuka).
const kAppBg = Color(0xFFF2F7EE);

/// KUNCI PROGRESI LEVEL — streak harian gaya daily-login
/// (dikonfirmasi user 31 Des 2026).
///
/// Setiap hari kalender dihitung. Aktivitas harian = sesi selesai di
/// hari latihan, atau check-in ringan di hari libur. Tahap 1: 90 hari
/// beruntun -> Novice terbuka. Tahap 2: 180 hari beruntun berikutnya
/// (270 total bila tanpa putus) -> Advance terbuka. Bolong satu hari
/// penuh mereset streak tahap yang sedang berjalan ke 0; level yang
/// sudah terbuka tidak pernah terkunci lagi.
const kStage1Days = 90;
const kStage2Days = 180;
const kTotalStreakDays = kStage1Days + kStage2Days; // 270

class StreakState {
  const StreakState({
    required this.currentStreak,
    required this.stage,
    required this.stageProgress,
    required this.stageTarget,
    required this.noviceUnlocked,
    required this.advanceUnlocked,
    required this.activeToday,
  });

  /// Hari beruntun yang sedang berjalan (0 bila kemarin bolong dan
  /// hari ini belum aktivitas).
  final int currentStreak;

  /// 1 = menuju Novice, 2 = menuju Advance, 3 = semua terbuka.
  final int stage;

  /// Progres streak pada tahap berjalan.
  final int stageProgress;
  final int stageTarget;
  final bool noviceUnlocked;
  final bool advanceUnlocked;
  final bool activeToday;

  String get nextLevelName => stage == 1 ? 'Novice' : 'Advance';
}

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Hitung keadaan streak dari tanggal aktivitas ('yyyy-mm-dd').
/// [noviceUnlockDate]/[advanceUnlockDate] adalah tanggal kunci pernah
/// terbuka (tersimpan lokal); sekali terbuka tidak terkunci lagi.
StreakState computeStreakState(
  Set<String> activityDates, {
  String? noviceUnlockDate,
  String? advanceUnlockDate,
  DateTime? today,
}) {
  final now = _dayOnly(today ?? DateTime.now());
  // Minggu libur wajib: auto-pass, streak tidak putus dan tidak perlu
  // check-in. Minggu dihitung hari terlindungi dalam streak.
  bool effectiveActive(DateTime d) =>
      d.weekday == DateTime.sunday || activityDates.contains(_dayKey(d));
  final activeToday = effectiveActive(now);

  // Rentetan beruntun yang berakhir hari ini / kemarin.
  var cursor = activeToday ? now : now.subtract(const Duration(days: 1));
  var currentStreak = 0;
  DateTime? runStart;
  // Minggu terlindungi hanya dihitung di dalam rentetan aktivitas,
  // bukan sebelum aktivitas pertama.
  final parsedDays = activityDates
      .map(DateTime.tryParse)
      .whereType<DateTime>()
      .map(_dayOnly)
      .toList();
  final earliest = parsedDays.isEmpty
      ? null
      : parsedDays.reduce((a, b) => a.isBefore(b) ? a : b);
  while (earliest != null &&
      !cursor.isBefore(earliest) &&
      effectiveActive(cursor)) {
    currentStreak++;
    runStart = cursor;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  final lastActive = currentStreak == 0
      ? null
      : (activeToday ? now : now.subtract(const Duration(days: 1)));

  // Rentetan terpanjang yang pernah dicapai (untuk migrasi/derivasi),
  // Minggu dihitung hari terlindungi.
  final activityDays = activityDates
      .map(DateTime.tryParse)
      .whereType<DateTime>()
      .map(_dayOnly)
      .toSet();
  final effectiveDays = <DateTime>{...activityDays};
  if (activityDays.isNotEmpty) {
    var d = activityDays.reduce((a, b) => a.isBefore(b) ? a : b);
    while (!d.isAfter(now)) {
      if (d.weekday == DateTime.sunday) effectiveDays.add(d);
      d = d.add(const Duration(days: 1));
    }
  }
  final sortedList = effectiveDays.toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? prev;
  for (final d in sortedList) {
    run = (prev != null && d.difference(prev).inDays == 1) ? run + 1 : 1;
    if (run > best) best = run;
    prev = d;
  }

  var noviceUnlocked = noviceUnlockDate != null || best >= kStage1Days;
  var advanceUnlocked = advanceUnlockDate != null || best >= kTotalStreakDays;

  if (!noviceUnlocked) {
    return StreakState(
      currentStreak: currentStreak,
      stage: 1,
      stageProgress: currentStreak,
      stageTarget: kStage1Days,
      noviceUnlocked: false,
      advanceUnlocked: false,
      activeToday: activeToday,
    );
  }
  if (advanceUnlocked) {
    return StreakState(
      currentStreak: currentStreak,
      stage: 3,
      stageProgress: kStage2Days,
      stageTarget: kStage2Days,
      noviceUnlocked: true,
      advanceUnlocked: true,
      activeToday: activeToday,
    );
  }

  // Tahap 2: progres = hari beruntun setelah Novice terbuka. Bila
  // rentetan putus di tengah tahap 2, progres mulai lagi dari
  // rentetan baru (Novice tetap terbuka).
  int stage2Progress;
  final unlockDay = noviceUnlockDate == null
      ? null
      : DateTime.tryParse(noviceUnlockDate);
  if (unlockDay != null &&
      runStart != null &&
      lastActive != null &&
      !runStart.isAfter(_dayOnly(unlockDay)) &&
      !lastActive.isBefore(_dayOnly(unlockDay))) {
    // Rentetan sekarang masih menyambung dari hari Novice terbuka.
    stage2Progress = lastActive.difference(_dayOnly(unlockDay)).inDays;
  } else if (unlockDay == null && currentStreak >= kStage1Days) {
    stage2Progress = currentStreak - kStage1Days;
  } else {
    stage2Progress = currentStreak;
  }
  if (stage2Progress >= kStage2Days) {
    advanceUnlocked = true;
    return StreakState(
      currentStreak: currentStreak,
      stage: 3,
      stageProgress: kStage2Days,
      stageTarget: kStage2Days,
      noviceUnlocked: true,
      advanceUnlocked: true,
      activeToday: activeToday,
    );
  }
  return StreakState(
    currentStreak: currentStreak,
    stage: 2,
    stageProgress: stage2Progress,
    stageTarget: kStage2Days,
    noviceUnlocked: true,
    advanceUnlocked: false,
    activeToday: activeToday,
  );
}

bool isLevelUnlocked(String level, StreakState streak) {
  return switch (level) {
    'newbie' => true,
    'novice' => streak.noviceUnlocked,
    'advance' => streak.advanceUnlocked,
    _ => false,
  };
}

String highestUnlockedLevel(StreakState streak) {
  if (streak.advanceUnlocked) return 'advance';
  if (streak.noviceUnlocked) return 'novice';
  return 'newbie';
}

// ---------------------------------------------------------- notifikasi

class ReminderService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    if (_ready) return;
    try {
      tz_data.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {}
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          'fit_santai_latihan',
          'Pengingat Latihan',
          description: 'Pengingat jadwal latihan Fit Santai agar tidak bolong',
          importance: Importance.high,
        ),
      );
      _ready = true;
    } catch (_) {}
  }

  static Future<bool> requestPermission() async {
    await init();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  static tz.TZDateTime _nextWeekdayTime(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var candidate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (candidate.weekday != weekday || !candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Jadwalkan ulang semua pengingat mingguan. Dipanggil tiap ada
  /// perubahan level/porsi/jam/toggle.
  /// Pengingat HARIAN untuk melindungi streak: hari latihan diingatkan
  /// menyelesaikan sesi, hari libur diingatkan check-in ringan.
  static Future<void> reschedule({
    required bool enabled,
    required bool eveningEnabled,
    required int hour,
    required int minute,
    required String gender,
    required String level,
    required int streakDays,
  }) async {
    await init();
    if (!_ready) return;
    try {
      for (var id = 100; id < 120; id++) {
        await _plugin.cancel(id: id);
      }
      if (!enabled) return;
      final trainingDays = kLevels[level]!.$3;
      final program = kPrograms[gender]![level]!;
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'fit_santai_latihan',
          'Pengingat Latihan',
          channelDescription:
              'Pengingat harian Fit Santai agar streak tidak putus',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      );
      final streakText = streakDays > 0
          ? 'Streak kamu $streakDays hari — jangan putus streak-nya!'
          : 'Mulai streak hari pertamamu hari ini!';
      // Minggu libur wajib: tanpa notifikasi sama sekali.
      for (var day = 1; day <= 6; day++) {
        final isTraining = trainingDays.contains(day);
        await _plugin.zonedSchedule(
          id: 100 + day,
          title: isTraining ? 'Waktunya latihan 💪' : 'Check-in hari libur 🌿',
          body: isTraining
              ? 'Hari ini ${program.title} (${kLevels[level]!.$1}, '
                    '±${program.minutes} menit). $streakText'
              : 'Hari libur: pemanasan/mobilitas/jalan ringan lalu '
                    'check-in di aplikasi. $streakText',
          scheduledDate: _nextWeekdayTime(day, hour, minute),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
        if (eveningEnabled) {
          await _plugin.zonedSchedule(
            id: 110 + day,
            title: 'Sudah aktivitas hari ini?',
            body: isTraining
                ? 'Kalau belum, masih sempat ${program.title} '
                      '±${program.minutes} menit malam ini. $streakText'
                : 'Belum check-in hari libur? Sempatkan gerakan ringan '
                      'lalu check-in. $streakText',
            scheduledDate: _nextWeekdayTime(day, 19, 0),
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } catch (_) {}
  }
}

// ---------------------------------------------------------------- app

class FitSantaiApp extends StatelessWidget {
  const FitSantaiApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fit Santai',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBrandGreen),
        scaffoldBackgroundColor: kAppBg,
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}

String _todayKey() {
  final n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

/// Splash screen logo resmi, tampil ~1,5 detik setiap aplikasi dibuka
/// (alur user 31 Des: splash -> pilih porsi -> pilih level -> menu).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      body: Container(
        // Gradasi sangat halus sekeluarga kAppBg; warna atas sama persis
        // dengan launch_background native (#F2F7EE) agar tidak ada kedip,
        // dan logo transparan menyatu tanpa kotak putih.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kAppBg, Color(0xFFE6F0DF)],
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOut,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logo.png', width: 240, height: 240),
                const SizedBox(height: 16),
                const Text(
                  'Fit Santai',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: kBrandGreen,
                  ),
                ),
                const Text(
                  'Olahraga Harian — di rumah, tanpa alat',
                  style: TextStyle(fontSize: 15, color: kBrandOrange),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  SharedPreferences? _prefs;
  bool _splashDone = false;
  bool _onboarded = false;
  int _tab = 0;
  String _gender = 'pria';
  String _level = 'newbie';
  Set<int> _checked = {};
  List<String> _sessions = [];

  /// Tanggal aktivitas harian (sesi selesai / check-in hari libur).
  List<String> _activityDates = [];
  String? _noviceUnlockDate;
  String? _advanceUnlockDate;
  List<String> _weights = [];
  Map<String, int> _repAdjust = {};
  // Tab Diet (khusus Wanita): tujuan, hari terpilih, checklist harian,
  // air minum, dan daftar belanja — semua lokal di HP.
  String _dietGoal = 'turun';
  int _dietDay = DateTime.now().weekday - 1;
  Set<String> _dietChecked = {};
  int _dietWater = 0;
  Set<String> _dietShopChecked = {};
  bool _reminderOn = true;
  bool _eveningOn = false;
  int _remHour = 6;
  int _remMinute = 30;

  Color get _accent => _gender == 'pria' ? kPriaAccent : kWanitaAccent;
  String get _selectionLabel =>
      '${_gender == 'pria' ? 'Pria' : 'Wanita'} · ${kLevels[_level]!.$1}';

  StreakState get _streak => computeStreakState(
    _activityDates.toSet(),
    noviceUnlockDate: _noviceUnlockDate,
    advanceUnlockDate: _advanceUnlockDate,
  );

  Program get _program => kPrograms[_gender]![_level]!;
  String get _checkKey => 'checked_${_todayKey()}_${_gender}_$_level';

  @override
  void initState() {
    super.initState();
    _load();
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _prefs = p;
      _onboarded = p.getBool('onboarded_v2') ?? false;
      _gender = p.getString('gender') ?? 'pria';
      // Migrasi +2 -> +3: porsi yang sudah dipilih terkunci apa adanya,
      // tanpa onboarding ulang. Streak & data lain tidak disentuh.
      if (_onboarded && !(p.getBool('genderLocked') ?? false)) {
        p.setBool('genderLocked', true);
      }
      _level = p.getString('level') ?? 'newbie';
      _sessions = p.getStringList('sessions') ?? [];
      // Migrasi riwayat +1: tanggal sesi lama menjadi tanggal
      // aktivitas awal untuk streak.
      _activityDates = p.getStringList('activityDates') ?? [..._sessions];
      if (p.getStringList('activityDates') == null) {
        p.setStringList('activityDates', _activityDates);
      }
      _noviceUnlockDate = p.getString('noviceUnlockDate');
      _advanceUnlockDate = p.getString('advanceUnlockDate');
      _persistUnlocks();
      // Jaga-jaga: level terpilih tidak boleh yang masih terkunci.
      if (!isLevelUnlocked(_level, _streak)) {
        _level = highestUnlockedLevel(_streak);
        p.setString('level', _level);
      }
      _weights = p.getStringList('weights') ?? [];
      _dietGoal = p.getString('dietGoal') ?? 'turun';
      if (!kDietGoals.containsKey(_dietGoal)) _dietGoal = 'turun';
      // Checklist diet hanya berlaku hari ini; hari baru = mulai kosong.
      if (p.getString('dietCheckDate') == _todayKey()) {
        _dietChecked = (p.getStringList('dietChecked') ?? []).toSet();
        _dietWater = p.getInt('dietWater') ?? 0;
      } else {
        _dietChecked = {};
        _dietWater = 0;
        p.setString('dietCheckDate', _todayKey());
        p.setStringList('dietChecked', []);
        p.setInt('dietWater', 0);
      }
      _dietShopChecked = (p.getStringList('dietShopChecked') ?? []).toSet();
      _reminderOn = p.getBool('reminderOn') ?? true;
      _eveningOn = p.getBool('eveningOn') ?? false;
      _remHour = p.getInt('remHour') ?? 6;
      _remMinute = p.getInt('remMinute') ?? 30;
      _repAdjust = {
        for (final e in (p.getStringList('repAdjust') ?? []))
          e.split('|').first: int.tryParse(e.split('|').last) ?? 0,
      };
      _reloadChecked();
    });
    await ReminderService.init();
    await _reschedule();
  }

  void _reloadChecked() {
    _checked = (_prefs?.getStringList(_checkKey) ?? [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  Future<void> _reschedule() => ReminderService.reschedule(
    enabled: _reminderOn,
    eveningEnabled: _eveningOn,
    hour: _remHour,
    minute: _remMinute,
    gender: _gender,
    level: _level,
    streakDays: _streak.currentStreak,
  );

  Future<void> _saveChecked() async =>
      _prefs?.setStringList(_checkKey, _checked.map((e) => '$e').toList());

  /// Terapkan pilihan porsi+level dari layar onboarding/pemilihan.
  /// Data lama (centang, sesi, berat, pengingat) tidak disentuh.
  void _applySelection(String gender, String level) {
    setState(() {
      _gender = gender;
      _level = level;
      _onboarded = true;
      _reloadChecked();
    });
    _prefs?.setString('gender', gender);
    _prefs?.setString('level', level);
    _prefs?.setBool('onboarded_v2', true);
    // Porsi terkunci permanen sejak onboarding selesai; sesudah itu
    // tidak ada UI untuk mengubahnya (hanya level yang bisa diganti).
    _prefs?.setBool('genderLocked', true);
    _reschedule();
  }

  Future<void> _openSelection() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SelectionScreen(
          initialGender: _gender,
          initialLevel: _level,
          isOnboarding: false,
          streak: _streak,
          onDone: _applySelection,
        ),
      ),
    );
  }

  void _toggleCheck(int i) {
    setState(() => _checked.contains(i) ? _checked.remove(i) : _checked.add(i));
    _saveChecked();
  }

  /// Simpan tanggal kunci terbuka agar level tidak pernah terkunci lagi.
  void _persistUnlocks() {
    final s = _streak;
    if (s.noviceUnlocked && _noviceUnlockDate == null) {
      _noviceUnlockDate = _todayKey();
      _prefs?.setString('noviceUnlockDate', _noviceUnlockDate!);
    }
    if (s.advanceUnlocked && _advanceUnlockDate == null) {
      _advanceUnlockDate = _todayKey();
      _prefs?.setString('advanceUnlockDate', _advanceUnlockDate!);
    }
  }

  /// Catat aktivitas hari ini (sesi selesai / check-in hari libur),
  /// lalu rayakan bila streak membuka level berikutnya.
  Future<void> _recordActivity(String successMessage) async {
    final today = _todayKey();
    final before = _streak;
    if (!_activityDates.contains(today)) {
      _activityDates = [..._activityDates, today]..sort();
      await _prefs?.setStringList('activityDates', _activityDates);
    }
    _persistUnlocks();
    await _reschedule();
    if (!mounted) return;
    setState(() {});
    final after = _streak;
    String? justUnlocked;
    if (!before.noviceUnlocked && after.noviceUnlocked) {
      justUnlocked = 'novice';
    } else if (!before.advanceUnlocked && after.advanceUnlocked) {
      justUnlocked = 'advance';
    }
    if (justUnlocked != null) {
      final target = justUnlocked;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${kLevels[target]!.$1} terbuka! 🎉'),
          content: Text(
            'Streak ${after.currentStreak} hari tanpa bolong! Level '
            '${kLevels[target]!.$1} (${kLevels[target]!.$2}) sekarang '
            'bisa dipilih dan tidak akan terkunci lagi. Mau pindah '
            'sekarang atau tetap di level ini dulu?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Nanti saja'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kBrandOrange),
              onPressed: () {
                Navigator.pop(ctx);
                _applySelection(_gender, target);
              },
              child: Text('Pindah ke ${kLevels[target]!.$1}'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    }
  }

  Future<void> _finishSession() async {
    final today = _todayKey();
    if (!_sessions.contains(today)) {
      _sessions = [..._sessions, today]..sort();
      await _prefs?.setStringList('sessions', _sessions);
    }
    await _recordActivity(
      'Sesi hari ini tercatat. Streak ${_streak.currentStreak + (_streak.activeToday ? 0 : 1)} hari! 💪',
    );
  }

  Future<void> _restDayCheckIn() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Check-in Hari Libur 🌿'),
        content: const Text(
          'Hari libur tetap dihitung untuk streak bila kamu bergerak '
          'ringan: pemanasan + mobilitas, peregangan, atau jalan santai '
          '5–10 menit. Sudah dilakukan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Belum'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kBrandOrange),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sudah, Check-in'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _recordActivity('Check-in hari libur tercatat. Streak aman! 🌿');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) return const SplashScreen();
    if (_prefs == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_onboarded) {
      return SelectionScreen(
        initialGender: _gender,
        initialLevel: _level,
        isOnboarding: true,
        streak: _streak,
        onDone: _applySelection,
      );
    }
    return Scaffold(
      body: SafeArea(
        child: switch (_tab) {
          0 => _beranda(),
          1 => _programTab(),
          2 => _gender == 'wanita' ? _dietTab() : _makananTab(),
          _ => _progresTab(),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Program',
          ),
          if (_gender == 'wanita')
            const NavigationDestination(icon: Icon(Icons.spa), label: 'Diet')
          else
            const NavigationDestination(
              icon: Icon(Icons.restaurant),
              label: 'Makanan',
            ),
          const NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'Progres',
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [kBrandGreen, _accent]),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(3),
            child: ClipOval(
              child: Image.asset('assets/logo.png', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fit Santai',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _gender == 'pria'
                      ? 'Olahraga harian · porsi pria, tubuh atas'
                      : 'Olahraga harian · porsi wanita, kaki & core',
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              ],
            ),
          ),
          ActionChip(
            avatar: const Icon(Icons.swap_horiz, size: 16),
            label: Text(_selectionLabel),
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
            backgroundColor: Colors.white,
            side: BorderSide.none,
            onPressed: _openSelection,
          ),
        ],
      ),
    );
  }

  Widget _streakCard(bool isTrainingDay) {
    final s = _streak;
    final isSunday = DateTime.now().weekday == DateTime.sunday;
    final status = isSunday
        ? 'Minggu: libur wajib, streak aman. Istirahat yang cukup ya!'
        : s.activeToday
        ? 'Hari ini sudah check-in ✓ Streak aman.'
        : isTrainingDay
        ? 'Hari ini hari latihan — selesaikan sesi di bawah agar '
              'streak tidak putus.'
        : 'Hari ini hari libur — check-in gerakan ringan agar '
              'streak tidak putus.';
    return Card(
      color: const Color(0xFFFFF7ED),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: kBrandOrange,
                  size: 30,
                ),
                const SizedBox(width: 8),
                Text(
                  'Streak ${s.currentStreak} hari',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (s.stage < 3)
                  Text(
                    '${s.stageProgress}/${s.stageTarget} hari '
                    'ke ${s.nextLevelName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kBrandGreen,
                    ),
                  )
                else
                  const Text(
                    'Semua level terbuka 🎉',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kBrandGreen,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (s.stage < 3)
              LinearProgressIndicator(
                value: (s.stageProgress / s.stageTarget).clamp(0, 1),
                minHeight: 9,
                color: kBrandOrange,
                backgroundColor: Colors.orange.shade100,
              ),
            const SizedBox(height: 8),
            Text(status),
            if (!s.activeToday && !isTrainingDay && !isSunday) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kBrandOrange,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _restDayCheckIn,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  'Check-in Hari Libur',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _beranda() {
    final program = _program;
    final done = _checked.length;
    final total = program.exercises.length;
    final pct = total == 0 ? 0.0 : done / total;
    final isTrainingDay = kLevels[_level]!.$3.contains(DateTime.now().weekday);
    return ListView(
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _streakCard(isTrainingDay),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTrainingDay
                            ? 'Latihan Hari Ini'
                            : DateTime.now().weekday == DateTime.sunday
                            ? 'Minggu libur wajib — istirahat dulu'
                            : 'Hari ini jadwal libur — boleh tetap latihan ringan',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${program.title} · ${kLevels[_level]!.$1} · ±${program.minutes} menit',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final f in program.focus)
                            Chip(
                              label: Text(
                                'Fokus: $f',
                                style: const TextStyle(fontSize: 11),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: pct,
                        minHeight: 9,
                        color: _accent,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$done dari $total gerakan selesai '
                        '(${(pct * 100).round()}%)',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < total; i++)
                      ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            program.exercises[i].asset,
                            width: 64,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          program.exercises[i].name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: _checked.contains(i)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          '${_doseText(program.exercises[i])} · ketuk untuk gambar & langkah',
                        ),
                        trailing: Checkbox(
                          value: _checked.contains(i),
                          activeColor: _accent,
                          onChanged: (_) => _toggleCheck(i),
                        ),
                        onTap: () => _openDetail(i),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kBrandOrange,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: done == total
                    ? _finishSession
                    : () {
                        final next = List.generate(total, (i) => i).firstWhere(
                          (i) => !_checked.contains(i),
                          orElse: () => 0,
                        );
                        _openDetail(next);
                      },
                child: Text(
                  done == total ? 'Selesaikan Sesi Hari Ini' : 'Mulai Latihan',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _doseText(Exercise e) {
    final adj = _repAdjust[e.name] ?? 0;
    if (adj == 0) return e.dose;
    return '${e.dose} (${adj > 0 ? '+' : ''}$adj rep pilihanmu)';
  }

  Future<void> _openDetail(int index) async {
    final exercise = _program.exercises[index];
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseDetail(
          exercise: exercise,
          accent: _accent,
          repAdjust: _repAdjust[exercise.name] ?? 0,
          done: _checked.contains(index),
          onRepAdjust: (v) {
            setState(() => _repAdjust[exercise.name] = v);
            _prefs?.setStringList(
              'repAdjust',
              _repAdjust.entries.map((e) => '${e.key}|${e.value}').toList(),
            );
          },
          onDone: () {
            if (!_checked.contains(index)) _toggleCheck(index);
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _unlockProgressRow(
    String label,
    int progress,
    int target,
    bool unlocked,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$label: $progress/$target hari',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (unlocked)
              const Text(
                'Terbuka ✓',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: kBrandGreen,
                ),
              )
            else
              const Icon(Icons.lock, size: 18),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (progress / target).clamp(0, 1),
          minHeight: 8,
          color: kBrandOrange,
        ),
      ],
    );
  }

  Widget _programTab() {
    final days = kLevels[_level]!.$3;
    final timeText =
        '${_remHour.toString().padLeft(2, '0')}.${_remMinute.toString().padLeft(2, '0')}';
    return ListView(
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Program Mingguan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${kLevels[_level]!.$1} · ${kLevels[_level]!.$2} · tanpa alat',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var d = 1; d <= 7; d++)
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    kDayNames[d - 1],
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: 38,
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: days.contains(d)
                                          ? _accent
                                          : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      d == 7
                                          ? 'Libur\nwajib'
                                          : days.contains(d)
                                          ? 'Latih'
                                          : 'Libur',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: days.contains(d)
                                            ? Colors.white
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notifikasi Pengingat Latihan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Agar streak tidak putus, HP mengingatkan SETIAP '
                        'hari: hari latihan untuk menyelesaikan sesi, hari '
                        'libur untuk check-in ringan. Notifikasi muncul '
                        'dari HP ini sendiri, tanpa internet. Saat pertama '
                        'mengaktifkan, izinkan notifikasi bila HP meminta.',
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Pengingat harian (streak)'),
                        subtitle: Text('Pukul $timeText setiap hari'),
                        value: _reminderOn,
                        activeThumbColor: _accent,
                        onChanged: (v) async {
                          if (v) await ReminderService.requestPermission();
                          setState(() => _reminderOn = v);
                          await _prefs?.setBool('reminderOn', v);
                          await _reschedule();
                        },
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.schedule),
                        title: const Text('Jam pengingat'),
                        subtitle: Text('Saat ini pukul $timeText'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: _remHour,
                              minute: _remMinute,
                            ),
                          );
                          if (picked != null) {
                            setState(() {
                              _remHour = picked.hour;
                              _remMinute = picked.minute;
                            });
                            await _prefs?.setInt('remHour', _remHour);
                            await _prefs?.setInt('remMinute', _remMinute);
                            await _reschedule();
                          }
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Pengingat malam (19.00)'),
                        subtitle: const Text(
                          'Pengingat kedua setiap hari bila pagi terlewat',
                        ),
                        value: _eveningOn,
                        activeThumbColor: _accent,
                        onChanged: (v) async {
                          if (v) await ReminderService.requestPermission();
                          setState(() => _eveningOn = v);
                          await _prefs?.setBool('eveningOn', v);
                          await _reschedule();
                        },
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await ReminderService.requestPermission();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Izin notifikasi diberikan. Pengingat aktif.'
                                      : 'Izin notifikasi belum diberikan — aktifkan di Pengaturan HP > Aplikasi > Fit Santai > Notifikasi.',
                                ),
                              ),
                            );
                          }
                          await _reschedule();
                        },
                        icon: const Icon(Icons.notifications_active),
                        label: const Text('Izinkan & aktifkan notifikasi'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Naik level kapan?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Streak harian tanpa bolong: 90 hari beruntun '
                        'membuka Novice, lalu 180 hari beruntun berikutnya '
                        '(270 hari total) membuka Advance. Hari latihan '
                        'dihitung dari sesi selesai; hari libur dihitung '
                        'dari check-in gerakan ringan. Minggu libur wajib: '
                        'streak otomatis aman tanpa check-in. Bolong satu hari '
                        'penuh mereset streak tahap yang sedang berjalan '
                        'ke 0 — level yang sudah terbuka tidak terkunci '
                        'lagi.',
                      ),
                      const SizedBox(height: 12),
                      _unlockProgressRow(
                        'Tahap 1 · ke Novice',
                        _streak.stage == 1
                            ? _streak.stageProgress
                            : kStage1Days,
                        kStage1Days,
                        _streak.noviceUnlocked,
                      ),
                      const SizedBox(height: 10),
                      _unlockProgressRow(
                        'Tahap 2 · ke Advance',
                        _streak.stage == 3
                            ? kStage2Days
                            : _streak.stage == 2
                            ? _streak.stageProgress
                            : 0,
                        kStage2Days,
                        _streak.advanceUnlocked,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Streak berjalan: ${_streak.currentStreak} hari'
                        '${_streak.activeToday ? ' · hari ini sudah check-in ✓' : ' · hari ini belum aktivitas'}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _foodCard(String title, IconData icon, List<String> lines) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: kBrandGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(line, style: const TextStyle(height: 1.4)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _makananTab() {
    final weights = _weights
        .map((e) => double.tryParse(e.split('|').last))
        .whereType<double>()
        .toList();
    final latestWeight = weights.isEmpty ? null : weights.last;
    String proteinRange(double kg) =>
        '${(kg * 1.2).round()}–${(kg * 1.6).round()} gram/hari';
    return ListView(
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Makanan Pendukung Latihan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Panduan sederhana dan hemat. Tidak perlu suplemen — '
                'makanan sehari-hari sudah cukup.',
              ),
              const SizedBox(height: 12),
              _foodCard('Sebelum Latihan', Icons.wb_sunny, const [
                '1–2 jam sebelum: karbohidrat ringan — pisang, roti, oatmeal, atau nasi porsi kecil.',
                '30 menit sebelum: cukup pisang dan air putih.',
                'Jangan latihan perut kosong total, tapi jangan kekenyangan juga.',
              ]),
              const SizedBox(height: 10),
              _foodCard('Sesudah Latihan', Icons.restaurant, const [
                'Dalam 1–2 jam: protein + karbohidrat untuk pemulihan otot.',
                'Contoh: telur/ayam/ikan/tempe/tahu/susu/yogurt + nasi, kentang, atau ubi.',
                'Tidak harus langsung detik itu juga — yang penting total makan harian cukup.',
              ]),
              const SizedBox(height: 10),
              _foodCard('Protein Harian', Icons.egg, [
                'Panduan kasar yang latihan rutin: 1,2–1,6 gram protein per kg berat badan per hari.',
                if (latestWeight != null)
                  'Berat terakhirmu ${latestWeight.toStringAsFixed(1)} kg '
                      '→ kebutuhanmu sekitar ${proteinRange(latestWeight)}.'
                else
                  'Contoh: 50 kg → ${proteinRange(50)} · 60 kg → '
                      '${proteinRange(60)} · 70 kg → ${proteinRange(70)} · '
                      '80 kg → ${proteinRange(80)}. Catat beratmu di tab '
                      'Progres agar dihitung otomatis.',
                'Sumber protein hemat (perkiraan protein): telur 1 butir ±6 g, tempe 100 g ±19 g, tahu 100 g ±8 g, dada ayam 100 g ±23 g, ikan kembung/lele 100 g ±18–20 g, susu segelas ±8 g, kacang-kacangan segenggam ±5–7 g.',
              ]),
              const SizedBox(height: 10),
              _foodCard('Camilan Sehat', Icons.apple, const [
                'Pisang, kacang rebus, yogurt, telur rebus, atau ubi kukus.',
                'Cocok di antara jam makan atau sebelum latihan sore.',
              ]),
              const SizedBox(height: 10),
              _foodCard('Minum', Icons.water_drop, const [
                'Air putih sebelum, selama (sedikit-sedikit), dan sesudah latihan.',
                'Tanda cukup minum: warna urine kuning muda jernih.',
                'Kurangi minuman manis dan soda — gulanya cepat menumpuk.',
              ]),
              const SizedBox(height: 10),
              _foodCard('Contoh Menu Sehari (Hemat)', Icons.menu_book, const [
                'Sarapan: nasi + telur dadar + sayur, atau oatmeal + pisang + susu.',
                'Makan siang: nasi + ayam/ikan + tempe + sayur + buah.',
                'Camilan: pisang atau kacang rebus + air putih.',
                'Makan malam: nasi porsi sedang + tahu/tempe/telur + sayur.',
              ]),
              const SizedBox(height: 10),
              _foodCard(
                'Yang Sebaiknya Dikurangi',
                Icons.do_not_disturb_on,
                const [
                  'Gorengan berlebihan, gula tambahan, dan makanan ultra-proses (mi instan, sosis, camilan kemasan) — sesekali boleh, jangan tiap hari.',
                  'Begadang: tidur 7–8 jam membantu otot pulih dan tenaga besoknya.',
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Catatan: ini panduan umum untuk orang sehat, bukan '
                'pengganti saran dokter atau ahli gizi. Bila punya '
                'kondisi kesehatan tertentu, konsultasikan dulu.',
                style: TextStyle(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------- tab Diet
  //
  // Khusus porsi Wanita; porsi Pria tetap tab Makanan seperti semula.
  static const _dietPink = Color(0xFFBE185D);
  static const _dietPinkSoft = Color(0xFFFDF2F8);

  void _saveDietChecklist() {
    _prefs?.setString('dietCheckDate', _todayKey());
    _prefs?.setStringList('dietChecked', _dietChecked.toList());
    _prefs?.setInt('dietWater', _dietWater);
  }

  void _showSelfCare(SelfCare sc) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  sc.asset,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${sc.title} · ${sc.duration}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _dietPink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Untuk badan lentur, postur tegak, dan rileks — '
                'bukan janji mengubah bentuk wajah atau menambah tinggi.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < sc.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: _dietPink,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          sc.steps[i],
                          style: const TextStyle(fontSize: 14.5, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dietTab() {
    final day = kDietDays[_dietDay];
    final goal = kDietGoals[_dietGoal]!;
    final mealLabels = [for (final m in day.meals) m.label];
    return ListView(
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Diet Wanita',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _dietPink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Menu Indonesia terjangkau untuk menemani latihanmu — '
                'tanpa diet ekstrem, tanpa suplemen wajib.',
              ),
              const SizedBox(height: 14),
              const Text(
                'Tujuanmu',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in kDietGoals.entries)
                    ChoiceChip(
                      label: Text(e.value.$1),
                      selected: _dietGoal == e.key,
                      selectedColor: _dietPinkSoft,
                      side: BorderSide(
                        color: _dietGoal == e.key
                            ? _dietPink
                            : Colors.grey.shade300,
                      ),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _dietGoal == e.key ? _dietPink : null,
                      ),
                      onSelected: (_) {
                        setState(() => _dietGoal = e.key);
                        _prefs?.setString('dietGoal', e.key);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _dietPinkSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(goal.$2, style: const TextStyle(height: 1.4)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Menu 7 Hari',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < kDietDays.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(kDietDays[i].day),
                          selected: _dietDay == i,
                          selectedColor: _dietPinkSoft,
                          side: BorderSide(
                            color: _dietDay == i
                                ? _dietPink
                                : Colors.grey.shade300,
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _dietDay == i ? _dietPink : null,
                          ),
                          onSelected: (_) => setState(() => _dietDay = i),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: _dietPinkSoft,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menu ${day.day} · total ±${day.totalKkal} kkal · '
                        'protein ±${day.totalProtein} g',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _dietPink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final m in day.meals)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  '${m.label}: ${m.menu}',
                                  style: const TextStyle(height: 1.35),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '±${m.kkal} kkal\nprotein ${m.protein} g',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        day.note,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Checklist Hari Ini',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (final label in mealLabels)
                        CheckboxListTile(
                          dense: true,
                          activeColor: _dietPink,
                          title: Text(label),
                          value: _dietChecked.contains(label),
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                _dietChecked.add(label);
                              } else {
                                _dietChecked.remove(label);
                              }
                            });
                            _saveDietChecklist();
                          },
                        ),
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.water_drop, color: _dietPink),
                        title: Text('Air putih $_dietWater dari 8 gelas'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: _dietWater <= 0
                                  ? null
                                  : () {
                                      setState(() => _dietWater--);
                                      _saveDietChecklist();
                                    },
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: _dietWater >= 8
                                  ? null
                                  : () {
                                      setState(() => _dietWater++);
                                      _saveDietChecklist();
                                    },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Daftar Belanja Mingguan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final group in kDietShopping.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                          child: Text(
                            group.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: _dietPink,
                            ),
                          ),
                        ),
                        for (final item in group.value)
                          CheckboxListTile(
                            dense: true,
                            activeColor: _dietPink,
                            title: Text(item),
                            value: _dietShopChecked.contains(item),
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _dietShopChecked.add(item);
                                } else {
                                  _dietShopChecked.remove(item);
                                }
                              });
                              _prefs?.setStringList(
                                'dietShopChecked',
                                _dietShopChecked.toList(),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Self-Care & Peregangan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Untuk lentur, postur tegak, dan rileks. Ketuk untuk '
                'langkahnya.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.95,
                children: [
                  for (final sc in kSelfCare)
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showSelfCare(sc),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _dietPinkSoft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                sc.asset,
                                height: 86,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              sc.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: _dietPink,
                              ),
                            ),
                            Text(
                              sc.duration,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Catatan: perkiraan kalori/protein bersifat kasar dan ini '
                'panduan umum untuk orang sehat, bukan pengganti saran '
                'dokter atau ahli gizi. Bila hamil, menyusui, atau punya '
                'kondisi kesehatan tertentu, konsultasikan dulu.',
                style: TextStyle(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _progresTab() {
    final weights = _weights
        .map((e) => (e.split('|').first, double.tryParse(e.split('|').last)))
        .where((e) => e.$2 != null)
        .map((e) => (e.$1, e.$2!))
        .toList();
    final last7 = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      return (kDayNames[d.weekday - 1], _sessions.contains(key));
    });
    return ListView(
      children: [
        _header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Progres Kamu',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _stat('${_streak.currentStreak} hari', 'streak'),
                          _stat('${_sessions.length}', 'sesi total'),
                          _stat(
                            weights.isEmpty
                                ? '—'
                                : '${weights.last.$2.toStringAsFixed(1)} kg',
                            'berat kini',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '7 hari terakhir',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (label, doneDay) in last7)
                            Expanded(
                              child: Column(
                                children: [
                                  Container(
                                    height: doneDay ? 72 : 22,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: doneDay
                                          ? _accent
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    label,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text('Batang tinggi = sesi selesai hari itu.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Berat Badan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (weights.isEmpty)
                        const Text(
                          'Belum ada catatan. Isi berat pertamamu di bawah.',
                        )
                      else ...[
                        SizedBox(
                          height: 110,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _WeightChart(weights, _accent),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Terakhir: ${weights.last.$2.toStringAsFixed(1)} kg (${weights.last.$1})',
                        ),
                      ],
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: _accent),
                        onPressed: _addWeight,
                        icon: const Icon(Icons.add),
                        label: const Text('Catat berat hari ini'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Semua data tersimpan lokal di HP ini, tanpa akun dan tanpa internet.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    ),
  );

  Future<void> _addWeight() async {
    final controller = TextEditingController();
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Berat hari ini (kg)'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'mis. 72.5'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(controller.text.replaceAll(',', '.')),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (value != null && value > 20 && value < 400) {
      setState(() {
        _weights = [
          ..._weights.where((e) => !e.startsWith('${_todayKey()}|')),
          '${_todayKey()}|$value',
        ]..sort();
      });
      await _prefs?.setStringList('weights', _weights);
    }
  }
}

class _WeightChart extends CustomPainter {
  _WeightChart(this.points, this.color);
  final List<(String, double)> points;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final values = points.map((e) => e.$2).toList();
    var minV = values.reduce((a, b) => a < b ? a : b);
    var maxV = values.reduce((a, b) => a > b ? a : b);
    if (maxV - minV < 2) {
      minV -= 1;
      maxV += 1;
    }
    Offset at(int i) {
      final x = points.length == 1
          ? size.width / 2
          : 12 + (size.width - 24) * i / (points.length - 1);
      final y =
          size.height -
          12 -
          (size.height - 24) * (values[i] - minV) / (maxV - minV);
      return Offset(x, y);
    }

    final line = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, line);
    final dot = Paint()..color = color;
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(at(i), 4.5, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChart old) =>
      old.points != points || old.color != color;
}

// ------------------------------------------- layar awal / pilihan porsi

/// Layar nama aplikasi + pemilihan porsi (Pria/Wanita) dan level.
/// Muncul sekali saat pertama dibuka (onboarding), dan bisa dibuka lagi
/// dari chip pilihan di header untuk mengganti porsi/level.
class SelectionScreen extends StatefulWidget {
  const SelectionScreen({
    super.key,
    required this.initialGender,
    required this.initialLevel,
    required this.isOnboarding,
    required this.streak,
    required this.onDone,
  });
  final String initialGender;
  final String initialLevel;
  final bool isOnboarding;

  /// Keadaan streak harian, untuk kunci & progres kartu level.
  final StreakState streak;
  final void Function(String gender, String level) onDone;
  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  /// Langkah onboarding: 0 = pilih porsi, 1 = pilih level.
  /// Di luar onboarding layar ini hanya untuk ganti level.
  int _step = 0;
  late String _gender = widget.initialGender;
  late String _level = isLevelUnlocked(widget.initialLevel, widget.streak)
      ? widget.initialLevel
      : highestUnlockedLevel(widget.streak);

  static const _levelDesc = {
    'newbie': 'Baru mulai, gerakan ringan untuk membangun kebiasaan',
    'novice': 'Sudah terbiasa, beban naik bertahap tiap minggu',
    'advance': 'Intensitas tinggi, teknik tetap rapi',
  };

  Widget _genderCard(
    String gender,
    String title,
    String desc,
    String image,
    Color accent,
  ) {
    final selected = _gender == gender;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _gender = gender),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accent : Colors.grey.shade300,
              width: selected ? 3 : 1,
            ),
            color: selected ? accent.withValues(alpha: 0.07) : Colors.white,
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      image,
                      height: 104,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: accent,
                        child: const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: selected ? accent : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelCard(String l, Color accent) {
    final s = widget.streak;
    final unlocked = isLevelUnlocked(l, s);
    final selected = _level == l;
    final program = kPrograms[_gender]![l]!;
    // Progres streak menuju level ini.
    final (progress, target) = switch (l) {
      'novice' => (
        s.noviceUnlocked ? kStage1Days : s.stageProgress,
        kStage1Days,
      ),
      'advance' => (
        s.advanceUnlocked
            ? kStage2Days
            : s.stage == 2
            ? s.stageProgress
            : 0,
        kStage2Days,
      ),
      _ => (0, 0),
    };
    final lockText = switch (l) {
      'novice' =>
        'Novice masih terkunci. Streak ${s.stageProgress}/$kStage1Days '
            'hari — capai $kStage1Days hari beruntun tanpa bolong '
            '(sesi di hari latihan + check-in di hari libur) untuk '
            'membukanya. Bolong sehari mereset streak ke 0.',
      'advance' =>
        'Advance masih terkunci. Setelah Novice terbuka, lanjutkan '
            'streak $kStage2Days hari lagi ($kTotalStreakDays hari '
            'total) tanpa bolong untuk membukanya.',
      _ => '',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (unlocked) {
            setState(() => _level = l);
          } else {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(lockText)));
          }
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : Colors.grey.shade300,
              width: selected ? 3 : 1,
            ),
            color: !unlocked
                ? Colors.grey.shade100
                : selected
                ? accent.withValues(alpha: 0.07)
                : Colors.white,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${kLevels[l]!.$1} · ${kLevels[l]!.$2} · '
                      '±${program.minutes} menit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: unlocked ? null : Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${_levelDesc[l]!} · fokus '
                      '${program.focus.join(', ')}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (l == 'newbie')
                      Text(
                        s.noviceUnlocked
                            ? 'Tahap 1 selesai ✓ · streak '
                                  '${s.currentStreak} hari'
                            : 'Streak ${s.stageProgress}/$kStage1Days hari '
                                  'menuju Novice',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: kBrandGreen,
                        ),
                      )
                    else ...[
                      LinearProgressIndicator(
                        value: (progress / target).clamp(0, 1),
                        minHeight: 7,
                        color: kBrandOrange,
                        backgroundColor: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        unlocked
                            ? 'Terbuka ✓'
                            : 'Streak $progress/$target hari',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (!unlocked)
                Icon(Icons.lock, color: Colors.grey.shade600)
              else if (selected)
                Icon(Icons.check_circle, color: accent),
            ],
          ),
        ),
      ),
    );
  }

  String get _genderLabel => _gender == 'pria' ? 'Pria' : 'Wanita';

  /// Konfirmasi kunci porsi sebelum lanjut ke pilih level.
  /// Kunci permanen diterapkan saat onboarding selesai; sebelum itu
  /// pengguna masih bisa kembali ke langkah 1 dan mengonfirmasi ulang.
  Future<void> _confirmGender() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Kunci pilihan $_genderLabel?'),
        content: Text(
          'Pilihan $_genderLabel tidak bisa diubah setelah ini. '
          'Program latihanmu akan selalu memakai porsi $_genderLabel. '
          'Yakin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ubah Lagi'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kBrandOrange),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Lanjut'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) setState(() => _step = 1);
  }

  Widget _stepHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Langkah ${_step + 1} dari 2',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: kBrandGreen,
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (_step + 1) / 2,
          minHeight: 7,
          color: kBrandOrange,
          backgroundColor: Colors.grey.shade300,
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _brandHeader(double logoSize) {
    return Column(
      children: [
        Center(
          child: Image.asset(
            'assets/logo.png',
            width: logoSize,
            height: logoSize,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Fit Santai',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: kBrandGreen,
          ),
        ),
        const Text(
          'Olahraga Harian — di rumah, tanpa alat',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: kBrandOrange),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: kBrandOrange,
        minimumSize: const Size.fromHeight(54),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = _gender == 'pria' ? kPriaAccent : kWanitaAccent;
    final onboarding = widget.isOnboarding;
    return Scaffold(
      appBar: onboarding
          ? (_step == 1
                ? AppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => setState(() => _step = 0),
                    ),
                    title: const Text('Pilih Level'),
                  )
                : null)
          : AppBar(title: const Text('Ganti Level')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 44),
          children: [
            if (onboarding && _step == 0) ...[
              _brandHeader(170),
              _stepHeader(),
              const Text(
                'Pilih porsimu',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Porsi latihan Pria dan Wanita dibedakan fokusnya. '
                'Pilihan ini menentukan program yang kamu jalani dan '
                'tidak bisa diubah setelah dikonfirmasi.',
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _genderCard(
                    'pria',
                    'Pria',
                    'Fokus dada, bahu, trisep & punggung',
                    'assets/exercises/p07_push_standar_full.jpg',
                    kPriaAccent,
                  ),
                  const SizedBox(width: 12),
                  _genderCard(
                    'wanita',
                    'Wanita',
                    'Fokus kaki, pinggul & core',
                    'assets/exercises/w07_squat_standar_full.jpg',
                    kWanitaAccent,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _primaryButton('Lanjut', _confirmGender),
            ] else ...[
              if (onboarding) _stepHeader() else _brandHeader(110),
              if (!onboarding) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock, size: 20, color: accent),
                      const SizedBox(width: 10),
                      Text(
                        'Porsi: $_genderLabel (tetap)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Porsi tidak bisa diubah; yang bisa diganti '
                          'hanya level.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],
              const Text(
                'Pilih levelmu',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final l in kLevels.keys) _levelCard(l, accent),
              const SizedBox(height: 14),
              _primaryButton(
                onboarding ? 'Mulai Latihan' : 'Simpan Pilihan',
                () {
                  widget.onDone(_gender, _level);
                  if (!onboarding) Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 8),
              Text(
                onboarding
                    ? 'Sesudah ini kamu masuk menu olahraga. Level yang '
                          'terkunci terbuka lewat streak harian.'
                    : 'Level bisa diganti kapan saja lewat chip di bagian '
                          'atas Beranda, selama levelnya sudah terbuka.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------- detail gerakan

class ExerciseDetail extends StatefulWidget {
  const ExerciseDetail({
    super.key,
    required this.exercise,
    required this.accent,
    required this.repAdjust,
    required this.done,
    required this.onRepAdjust,
    required this.onDone,
  });
  final Exercise exercise;
  final Color accent;
  final int repAdjust;
  final bool done;
  final ValueChanged<int> onRepAdjust;
  final VoidCallback onDone;
  @override
  State<ExerciseDetail> createState() => _ExerciseDetailState();
}

class _ExerciseDetailState extends State<ExerciseDetail> {
  late int _adjust;
  Timer? _timer;
  int _restLeft = 60;
  bool _restRunning = false;

  @override
  void initState() {
    super.initState();
    _adjust = widget.repAdjust;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleRest() {
    if (_restRunning) {
      _timer?.cancel();
      setState(() => _restRunning = false);
      return;
    }
    if (_restLeft == 0) _restLeft = 60;
    setState(() => _restRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _restLeft--;
        if (_restLeft <= 0) {
          _restLeft = 0;
          _restRunning = false;
          t.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          14,
          14,
          14,
          38 + MediaQuery.of(context).padding.bottom,
        ),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            // Gambar diam/statis sesuai permintaan user.
            child: Image.asset(
              e.detailAsset,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            e.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          Text(
            'Porsi: ${e.dose} · fokus ${e.tag} · istirahat 45–60 detik',
            style: TextStyle(color: widget.accent, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.favorite, size: 18, color: kBrandGreen),
                    SizedBox(width: 6),
                    Text(
                      'Manfaat',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: kBrandGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Bagus untuk: ${e.manfaat}.'),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      size: 18,
                      color: kBrandOrange,
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Menguatkan: ${e.menguatkan}.')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Cara melakukan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < e.steps.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: widget.accent,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      e.steps[i],
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Perhatikan: ${e.warn}',
              style: const TextStyle(color: Color(0xFF9A3412)),
            ),
          ),
          const SizedBox(height: 10),
          if (e.tipsPelatih.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sports, size: 18, color: widget.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tips pelatih: ${e.tipsPelatih}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sesuaikan repetisi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _adjust--);
                      widget.onRepAdjust(_adjust);
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '${_adjust > 0 ? '+' : ''}$_adjust',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _adjust++);
                      widget.onRepAdjust(_adjust);
                    },
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const Text(
                    'Timer Istirahat',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${(_restLeft ~/ 60).toString().padLeft(2, '0')}:${(_restLeft % 60).toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: widget.accent,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.accent,
                        ),
                        onPressed: _toggleRest,
                        icon: Icon(
                          _restRunning ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(_restRunning ? 'Jeda' : 'Mulai 60 detik'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {
                          _timer?.cancel();
                          setState(() {
                            _restLeft = 60;
                            _restRunning = false;
                          });
                        },
                        child: const Text('Ulangi'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: kBrandOrange,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () {
              widget.onDone();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.check),
            label: Text(
              widget.done ? 'Sudah selesai' : 'Tandai Selesai',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
