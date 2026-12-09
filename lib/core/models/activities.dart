/// Activity matrix from the Master Dossier section 2.1.
library;

enum ActivityModule { oralMotor, scavenger, grossMotor, calm }

enum ActivityKind { candle, owl, scavenger, animalMove, breathing, rain, locked }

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
}

const moduleTitles = {
  ActivityModule.oralMotor: Bi('Tiup & Sebut', 'Blow & Speak'),
  ActivityModule.scavenger: Bi('Pemburu Deria', 'Sensory Hunt'),
  ActivityModule.grossMotor: Bi('Gerak Haiwan', 'Animal Moves'),
  ActivityModule.calm: Bi('Bertenang & Tidur', 'Calm & Sleep'),
};

const activities = <Activity>[
  // Module 1: Oral-motor
  Activity(
    id: 'tiup-lilin',
    module: ActivityModule.oralMotor,
    kind: ActivityKind.candle,
    title: Bi('Tiup Lilin Hari Jadi', 'Blow the Birthday Candle'),
    benefit: Bi('Hembusan pendek bertenaga melatih otot bibir.', 'Short strong puffs train the lip muscles.'),
  ),
  Activity(
    id: 'burung-hantu',
    module: ActivityModule.oralMotor,
    kind: ActivityKind.owl,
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
    title: Bi('Logam Sejuk Dapur', 'Cold Kitchen Metal'),
    benefit: Bi('Merasai beza suhu pada kulit.', 'Feeling temperature on the skin.'),
    safety: Bi('Ibu atau ayah ambil sudu besi bersama anak. Jangan guna pisau atau garpu tajam.', 'Fetch a metal spoon together. No knives or sharp forks.'),
    steps: [
      ActivityStep(Bi('Jom ke dapur bersama ibu atau ayah. Cari sebatang sudu besi.', "Let's go to the kitchen with mummy or daddy and find a metal spoon."), dim: true),
      ActivityStep(Bi('Pegang sudu itu. Sejuk, kan? Sekarang pegang tangan ibu atau ayah. Mana yang lebih sejuk?', 'Hold the spoon. Cold, right? Now hold mummy or daddy\'s hand. Which one is colder?'), seconds: 25, dim: true),
      ActivityStep(Bi('Letak sudu pada lengan. Rasa sejuk itu perlahan-lahan hilang.', 'Rest the spoon on your arm. Feel the cold slowly fade.'), seconds: 20, dim: true),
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

  // Module 4: Calm & bedtime
  Activity(
    id: 'hidu-bunga',
    module: ActivityModule.calm,
    kind: ActivityKind.breathing,
    title: Bi('Hidu Bunga, Tiup Sup', 'Smell the Flower, Blow the Soup'),
    benefit: Bi('Nafas perlahan menenangkan degupan jantung.', 'Slow breathing calms the heartbeat.'),
  ),
  Activity(
    id: 'hujan-atap-zink',
    module: ActivityModule.calm,
    kind: ActivityKind.rain,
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
