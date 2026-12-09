/// Activity matrix from the Master Dossier section 2.1.
library;

enum ActivityModule { oralMotor, scavenger, grossMotor, play, calm }

enum ActivityKind { candle, owl, scavenger, animalMove, breathing, rain, trace, balloons, shadow, memory, locked }

class Bi {
  const Bi(this.ms, this.en);
  final String ms;
  final String en;
  String of(String lang) => lang == 'en' ? en : ms;
}

class ActivityStep {
  const ActivityStep(this.say, {this.seconds = 0, this.dim = false});
  final Bi say;
  /// How long the step lasts after the line is spoken. 0 = wait for the parent.
  final int seconds;
  /// Physical phase: screen may sleep (UR-03).
  final bool dim;
}

/// The appreciation token a child collects after finishing an activity.
class Token {
  const Token(this.emoji, this.name);
  final String emoji;
  final Bi name;
}

class Activity {
  const Activity({
    required this.id,
    required this.module,
    required this.kind,
    required this.title,
    required this.benefit,
    this.free = true,
    this.safety,
    this.steps = const [],
    this.minAgeMonths = 24,
    this.maxAgeMonths = 999,
    this.levels = 1,
    this.token = const Token('⭐', Bi('Bintang', 'Star')),
    this.emoji = '⭐',
  });

  final String id;
  final ActivityModule module;
  final ActivityKind kind;
  final Bi title;
  final Bi benefit;
  final bool free;
  final Bi? safety;
  final List<ActivityStep> steps;
  final int minAgeMonths;
  final int maxAgeMonths;
  /// Number of rounds in one set, each a little harder (e.g. 1, 2, then 3 candles).
  final int levels;
  final Token token;
  /// Picture on the dashboard tile.
  final String emoji;

  bool suits(int months) => months >= minAgeMonths && months <= maxAgeMonths;
}

/// Activities for a child of [months], in dashboard order.
List<Activity> activitiesFor(int months) => activities.where((a) => a.suits(months)).toList();

const moduleTitles = {
  ActivityModule.oralMotor: Bi('Tiup & Sebut', 'Blow & Speak'),
  ActivityModule.scavenger: Bi('Pemburu Deria', 'Sensory Hunt'),
  ActivityModule.grossMotor: Bi('Gerak Haiwan', 'Animal Moves'),
  ActivityModule.play: Bi('Lukis & Fikir', 'Draw & Think'),
  ActivityModule.calm: Bi('Bertenang & Tidur', 'Calm & Sleep'),
};

const activities = <Activity>[
  // Module 1: Oral-motor
  Activity(
    id: 'tiup-lilin',
    module: ActivityModule.oralMotor,
    kind: ActivityKind.candle,
    levels: 3, emoji: '🎂', token: Token('🎂', Bi('Lencana Kek Hari Jadi', 'Birthday Cake Badge')),
    title: Bi('Tiup Lilin Hari Jadi', 'Blow the Birthday Candle'),
    benefit: Bi('Hembusan pendek bertenaga melatih otot bibir.', 'Short strong puffs train the lip muscles.'),
  ),
  Activity(
    id: 'burung-hantu',
    module: ActivityModule.oralMotor,
    kind: ActivityKind.owl,
    levels: 3, emoji: '🦉', token: Token('🦉', Bi('Lencana Burung Hantu', 'Owl Badge')),
    title: Bi('Burung Hantu "Aaaaa"', 'Sleepy Owl "Aaaaa"'),
    benefit: Bi('Bunyi "Aaa" berterusan melatih kestabilan suara.', 'A long "Aaa" builds steady voicing.'),
  ),
  Activity(id: 'bot-nelayan', module: ActivityModule.oralMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Layar Bot Nelayan', 'Fishing Boat Sail'), benefit: Bi('Hembusan panjang dan perlahan.', 'Long, slow breaths.')),
  Activity(id: 'kereta-api', module: ActivityModule.oralMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Kereta Api "Chuk-Chuk"', 'Choo-Choo Train'), benefit: Bi('Bunyi konsonan bibir.', 'Lip consonant sounds.')),
  Activity(id: 'panggilan-haiwan', module: ActivityModule.oralMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Panggilan Haiwan', 'Animal Calls'), benefit: Bi('Latihan artikulasi.', 'Articulation practice.')),
  Activity(id: 'monyet-panjat', module: ActivityModule.oralMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Monyet Panjat Pokok', 'Monkey Climb'), benefit: Bi('Nada tinggi dan rendah.', 'High and low pitch.')),

  // Module 2: Scavenger hunt
  Activity(
    id: 'kapas-lembut',
    module: ActivityModule.scavenger,
    kind: ActivityKind.scavenger,
    minAgeMonths: 12, emoji: '☁️', token: Token('☁️', Bi('Lencana Awan Lembut', 'Soft Cloud Badge')),
    title: Bi('Sentuhan Kapas Lembut', 'Soft Cotton Touch'),
    benefit: Bi('Latihan sentuhan lembut (taktil).', 'Gentle touch (tactile) play.'),
    safety: Bi('Pastikan laluan ke bilik selamat dan tiada objek kecil di lantai.', 'Make sure the way is clear and no small objects are on the floor.'),
    steps: [
      ActivityStep(Bi('Jom cari sesuatu yang lembut dan gebu di rumah. Mungkin bantal, selimut atau anak patung.', "Let's find something soft and fluffy at home. Maybe a pillow, a blanket or a soft toy."), dim: true),
      ActivityStep(Bi('Bagus! Sekarang tekapkan perlahan-lahan pada pipi ibu atau ayah. Lembut, kan?', 'Great! Now press it gently on mummy or daddy\'s cheek. So soft!'), seconds: 20, dim: true),
      ActivityStep(Bi('Sekarang giliran ibu atau ayah tekapkan pada pipi adik.', "Now it's mummy or daddy's turn to touch your cheek."), seconds: 20, dim: true),
    ],
  ),
  Activity(
    id: 'logam-sejuk',
    module: ActivityModule.scavenger,
    kind: ActivityKind.scavenger,
    emoji: '🥄', token: Token('🥄', Bi('Lencana Sudu Sejuk', 'Cold Spoon Badge')),
    title: Bi('Logam Sejuk Dapur', 'Cold Kitchen Metal'),
    benefit: Bi('Merasai beza suhu pada kulit.', 'Feeling temperature on the skin.'),
    safety: Bi('Ibu atau ayah ambil sudu besi bersama anak. Jangan guna pisau atau garpu tajam.', 'Fetch a metal spoon together. No knives or sharp forks.'),
    steps: [
      ActivityStep(Bi('Jom ke dapur bersama ibu atau ayah. Cari sebatang sudu besi.', "Let's go to the kitchen with mummy or daddy and find a metal spoon."), dim: true),
      ActivityStep(Bi('Pegang sudu itu. Sejuk, kan? Sekarang pegang tangan ibu atau ayah. Mana yang lebih sejuk?', 'Hold the spoon. Cold, right? Now hold mummy or daddy\'s hand. Which one is colder?'), seconds: 25, dim: true),
      ActivityStep(Bi('Letak sudu pada lengan. Rasa sejuk itu perlahan-lahan hilang.', 'Rest the spoon on your arm. Feel the cold slowly fade.'), seconds: 20, dim: true),
    ],
  ),
  Activity(
    id: 'cari-warna',
    module: ActivityModule.scavenger,
    kind: ActivityKind.scavenger,
    minAgeMonths: 36,
    emoji: '🌈',
    token: Token('🌈', Bi('Lencana Pelangi', 'Rainbow Badge')),
    title: Bi('Pemburu Warna', 'Colour Hunter'),
    benefit: Bi('Mengenal warna dan bercakap tentang benda di sekeliling.', 'Learning colours and talking about things around us.'),
    safety: Bi('Pastikan anak tidak mengambil objek kecil, tajam atau berat.', 'Make sure your child does not pick up small, sharp or heavy objects.'),
    steps: [
      ActivityStep(Bi('Jom cari sesuatu yang berwarna merah di rumah. Bila jumpa, tunjuk pada ibu atau ayah!', 'Find something red at home. When you find it, show mummy or daddy!'), dim: true),
      ActivityStep(Bi('Hebat! Sekarang cari sesuatu yang berwarna kuning.', 'Great! Now find something yellow.'), dim: true),
      ActivityStep(Bi('Bagus! Yang terakhir, cari sesuatu yang berwarna biru.', 'Good! Last one, find something blue.'), dim: true),
      ActivityStep(Bi('Pandainya! Merah, kuning, biru. Jom sebut sekali lagi bersama-sama!', 'Clever! Red, yellow, blue. Say them again together!'), seconds: 6),
    ],
  ),
  Activity(
    id: 'cari-bentuk',
    module: ActivityModule.scavenger,
    kind: ActivityKind.scavenger,
    minAgeMonths: 48,
    emoji: '🔷',
    token: Token('🔷', Bi('Lencana Bentuk', 'Shape Badge')),
    title: Bi('Pemburu Bentuk', 'Shape Hunter'),
    benefit: Bi('Mengenal bentuk pada benda sebenar di rumah.', 'Spotting shapes in real things at home.'),
    safety: Bi('Pastikan anak tidak mengambil objek kecil, tajam atau berat.', 'Make sure your child does not pick up small, sharp or heavy objects.'),
    steps: [
      ActivityStep(Bi('Jom cari sesuatu yang bulat, macam bola atau pinggan.', 'Find something round, like a ball or a plate.'), dim: true),
      ActivityStep(Bi('Hebat! Sekarang cari sesuatu yang segi empat, macam buku atau kotak.', 'Great! Now find something square, like a book or a box.'), dim: true),
      ActivityStep(Bi('Yang paling susah, cari sesuatu yang segi tiga!', 'The hardest one, find something shaped like a triangle!'), dim: true),
      ActivityStep(Bi('Bulat, segi empat, segi tiga. Kamu memang pemburu bentuk!', 'Round, square, triangle. You are a real shape hunter!'), seconds: 6),
    ],
  ),
  Activity(id: 'sudu-tuala', module: ActivityModule.scavenger, kind: ActivityKind.locked, free: false,
      title: Bi('Sudu Sejuk vs Tuala Suam', 'Cold Spoon vs Warm Towel'), benefit: Bi('Beza haba.', 'Hot and cold.')),
  Activity(id: 'buku-tisu', module: ActivityModule.scavenger, kind: ActivityKind.locked, free: false,
      title: Bi('Buku Berat vs Tisu Ringan', 'Heavy Book vs Light Tissue'), benefit: Bi('Deria berat badan.', 'Sense of weight.')),
  Activity(id: 'sudu-periuk', module: ActivityModule.scavenger, kind: ActivityKind.locked, free: false,
      title: Bi('Sudu Kayu vs Periuk Besi', 'Wooden Spoon vs Metal Pot'), benefit: Bi('Beza bunyi.', 'Hearing differences.')),
  Activity(id: 'span-daun', module: ActivityModule.scavenger, kind: ActivityKind.locked, free: false,
      title: Bi('Span Kasar vs Daun Licin', 'Rough Sponge vs Smooth Leaf'), benefit: Bi('Tekstur.', 'Textures.')),

  // Module 3: Gross motor
  Activity(
    id: 'lompat-katak',
    module: ActivityModule.grossMotor,
    kind: ActivityKind.animalMove,
    emoji: '🐸', token: Token('🐸', Bi('Lencana Katak Lompat', 'Jumping Frog Badge')),
    title: Bi('Lompat Katak Kolam', 'Pond Frog Jumps'),
    benefit: Bi('Otot kaki dan imbangan.', 'Leg muscles and balance.'),
    safety: Bi('Pilih ruang lapang tanpa bucu tajam. Lantai jangan licin.', 'Use a clear space with no sharp corners and a non-slip floor.'),
    steps: [
      ActivityStep(Bi('Jom jadi katak! Duduk mencangkung seperti katak di tepi kolam.', "Let's be frogs! Squat down like a frog by the pond."), seconds: 8, dim: true),
      ActivityStep(Bi('Lompat! Kwak kwak! Lompat lagi!', 'Jump! Ribbit ribbit! Jump again!'), seconds: 30, dim: true),
      ActivityStep(Bi('Katak berehat atas daun teratai. Tarik nafas.', 'Frog rests on a lily pad. Take a breath.'), seconds: 15, dim: true),
      ActivityStep(Bi('Lompat ke kiri! Lompat ke kanan!', 'Jump to the left! Jump to the right!'), seconds: 30, dim: true),
      ActivityStep(Bi('Berehat sekejap. Hebat!', 'Rest for a moment. Great!'), seconds: 15, dim: true),
      ActivityStep(Bi('Lompatan terakhir, lompat setinggi-tingginya!', 'Last jumps, jump as high as you can!'), seconds: 30, dim: true),
      ActivityStep(Bi('Hebat! Katak sudah penat. Jom duduk dan peluk ibu atau ayah.', 'Well done! The frog is tired. Sit down and hug mummy or daddy.'), seconds: 5),
    ],
  ),
  Activity(
    id: 'bangau-satu-kaki',
    module: ActivityModule.grossMotor,
    kind: ActivityKind.animalMove,
    minAgeMonths: 36, emoji: '🦩', token: Token('🦩', Bi('Lencana Bangau', 'Heron Badge')),
    title: Bi('Bangau Satu Kaki', 'One-Leg Heron'),
    benefit: Bi('Imbangan dan kestabilan badan.', 'Balance and body stability.'),
    safety: Bi('Ibu atau ayah berdiri di sebelah dan pegang tangan anak.', 'Stand next to your child and hold their hand.'),
    steps: [
      ActivityStep(Bi('Jom jadi burung bangau. Berdiri tegak sebelah ibu atau ayah.', "Let's be herons. Stand tall next to mummy or daddy."), seconds: 5, dim: true),
      ActivityStep(Bi('Angkat satu kaki. Satu, dua, tiga! Turun.', 'Lift one leg. One, two, three! Down.'), seconds: 4, dim: true),
      ActivityStep(Bi('Tukar kaki. Satu, dua, tiga! Turun.', 'Other leg. One, two, three! Down.'), seconds: 4, dim: true),
      ActivityStep(Bi('Depakan tangan macam sayap. Angkat kaki. Satu, dua, tiga!', 'Spread your arms like wings. Lift a leg. One, two, three!'), seconds: 4, dim: true),
      ActivityStep(Bi('Tukar kaki. Satu, dua, tiga!', 'Other leg. One, two, three!'), seconds: 4, dim: true),
      ActivityStep(Bi('Bangau terbang pulang. Hebat!', 'The heron flies home. Well done!'), seconds: 4),
    ],
  ),
  Activity(id: 'langkah-gajah', module: ActivityModule.grossMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Langkah Gajah Belum', 'Belum Elephant Steps'), benefit: Bi('Langkah berat.', 'Heavy steps.')),
  Activity(id: 'jambatan-manusia', module: ActivityModule.grossMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Jambatan Manusia', 'Parent Bridge'), benefit: Bi('Merangkak bersama.', 'Crawling together.')),
  Activity(id: 'pasir-jerlus', module: ActivityModule.grossMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Lantai Pasir Jerlus', 'Quicksand Floor'), benefit: Bi('Langkah berhati-hati.', 'Careful steps.')),
  Activity(id: 'sampan-ombak', module: ActivityModule.grossMotor, kind: ActivityKind.locked, free: false,
      title: Bi('Kayuhan Sampan Ombak', 'Rowing the Boat'), benefit: Bi('Hayun mengikut lagu.', 'Rocking to a song.')),

  // Module: Draw & think (short on-screen play, owner request 9 Dec 2026)
  Activity(
    id: 'lukis-titik',
    module: ActivityModule.play,
    kind: ActivityKind.trace,
    levels: 3,
    emoji: '✏️',
    token: Token('🖍️', Bi('Lencana Pelukis Cilik', 'Little Artist Badge')),
    title: Bi('Lukis Ikut Titik', 'Trace the Dots'),
    benefit: Bi('Jari mengikut garis putus-putus melatih kawalan tangan sebelum menulis.', 'Tracing dotted lines with a finger builds hand control for writing.'),
  ),
  Activity(
    id: 'pop-belon',
    module: ActivityModule.play,
    kind: ActivityKind.balloons,
    levels: 3,
    minAgeMonths: 12,
    maxAgeMonths: 71,
    emoji: '🎈',
    token: Token('🎈', Bi('Lencana Belon', 'Balloon Badge')),
    title: Bi('Pop Belon', 'Pop the Balloons'),
    benefit: Bi('Mata dan jari bekerjasama: sentuh belon yang terapung.', 'Eyes and fingers work together to tap floating balloons.'),
  ),
  Activity(
    id: 'padan-bayang',
    module: ActivityModule.play,
    kind: ActivityKind.shadow,
    levels: 3,
    minAgeMonths: 36,
    emoji: '🔦',
    token: Token('🔦', Bi('Lencana Detektif Bayang', 'Shadow Detective Badge')),
    title: Bi('Teka Bayang', 'Guess the Shadow'),
    benefit: Bi('Memadankan bentuk melatih pemerhatian visual.', 'Matching shapes trains careful looking.'),
  ),
  Activity(
    id: 'kad-memori',
    module: ActivityModule.play,
    kind: ActivityKind.memory,
    levels: 3,
    minAgeMonths: 48,
    emoji: '🃏',
    token: Token('🧠', Bi('Lencana Ingatan Hebat', 'Super Memory Badge')),
    title: Bi('Kad Memori', 'Memory Cards'),
    benefit: Bi('Mencari pasangan gambar melatih ingatan dan sabar menunggu giliran.', 'Finding matching pairs trains memory and taking turns.'),
  ),

  // Module 4: Calm & bedtime
  Activity(
    id: 'hidu-bunga',
    module: ActivityModule.calm,
    kind: ActivityKind.breathing,
    emoji: '🌸', token: Token('🌸', Bi('Lencana Bunga', 'Flower Badge')),
    title: Bi('Hidu Bunga, Tiup Sup', 'Smell the Flower, Blow the Soup'),
    benefit: Bi('Nafas perlahan menenangkan degupan jantung.', 'Slow breathing calms the heartbeat.'),
  ),
  Activity(
    id: 'hujan-atap-zink',
    module: ActivityModule.calm,
    kind: ActivityKind.rain,
    minAgeMonths: 0, emoji: '🌧️', token: Token('🌙', Bi('Lencana Bulan Tidur', 'Sleepy Moon Badge')),
    title: Bi('Hujan Atap Zink', 'Rain on a Tin Roof'),
    benefit: Bi('Bunyi hujan lembut, berhenti sendiri selepas 5 minit.', 'Gentle rain that stops by itself after 5 minutes.'),
  ),
  Activity(id: 'pelukan-beruang', module: ActivityModule.calm, kind: ActivityKind.locked, free: false,
      title: Bi('Pelukan Beruang Ais', 'Polar Bear Hug'), benefit: Bi('Dakapan menenangkan.', 'A calming hug.')),
  Activity(id: 'goncang-beku', module: ActivityModule.calm, kind: ActivityKind.locked, free: false,
      title: Bi('Goncang & Beku', 'Shake & Freeze'), benefit: Bi('Lepaskan tantrum.', 'Shake off a tantrum.')),
  Activity(id: 'rimba-belum', module: ActivityModule.calm, kind: ActivityKind.locked, free: false,
      title: Bi('Skap Rimba Royal Belum', 'Royal Belum Rainforest'), benefit: Bi('Bunyi hutan malam.', 'Night forest sounds.')),
  Activity(id: 'dongeng-tidur', module: ActivityModule.calm, kind: ActivityKind.locked, free: false,
      title: Bi('Dongeng Tidur', 'Bedtime Story'), benefit: Bi('Cerita audio sahaja.', 'Audio-only stories.')),
];
