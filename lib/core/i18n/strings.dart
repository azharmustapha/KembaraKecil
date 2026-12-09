/// UI text in Bahasa Melayu and English (UR-01). Activity text lives in activities.dart.
class S {
  const S(this.lang);
  final String lang;
  bool get en => lang == 'en';

  String get appName => 'KembaraKecil';
  String get tagline => en ? 'Less screen, more touch' : 'Kurang skrin, lebih sentuhan';
  String get switchLang => en ? 'BM' : 'EN';
  String get switchLangLabel => en ? 'Tukar ke Bahasa Melayu' : 'Switch to English';
  String get parentZone => en ? 'Parent zone' : 'Zon ibu bapa';
  String hello(String name) => en ? 'Hi, $name!' : 'Hai, $name!';
  String get free => en ? 'Free' : 'Percuma';
  String get premium => en ? 'Family Pass' : 'Family Pass';
  String get premiumSoon => en
      ? 'This activity is part of the Kembara Family Pass, coming soon.'
      : 'Aktiviti ini sebahagian daripada Kembara Family Pass, akan datang.';
  String get babyNote => en
      ? 'Baby activities are coming in a later update. These activities are designed for age 2 and up, so play them together and adjust to your child.'
      : 'Aktiviti bayi akan datang dalam kemas kini seterusnya. Aktiviti ini direka untuk umur 2 tahun ke atas, jadi main bersama dan sesuaikan dengan anak anda.';
  String get start => en ? 'Start' : 'Mula';
  String get close => en ? 'Close' : 'Tutup';
  String get again => en ? 'Play again' : 'Main lagi';
  String get done => en ? 'Done' : 'Selesai';
  String get found => en ? 'Found it!' : 'Dah Jumpa!';
  String get next => en ? 'Next' : 'Seterusnya';
  String get adultFirst => en ? 'Adult first' : 'Untuk ibu bapa dahulu';
  String get screenSleepHint => en
      ? 'The screen dims so your child looks at you, not the phone. Tap to wake it.'
      : 'Skrin akan malap supaya anak melihat anda, bukan telefon. Ketik untuk cerahkan.';
  String get micNeeded => en
      ? 'This game listens to breath and voice through the microphone. Sound is checked on this phone only and never recorded.'
      : 'Permainan ini mendengar tiupan dan suara melalui mikrofon. Bunyi diproses dalam telefon ini sahaja dan tidak dirakam.';
  String get allowMic => en ? 'Allow microphone' : 'Benarkan mikrofon';
  String get micDenied => en
      ? 'The microphone is off. Turn it on in phone settings to play this game.'
      : 'Mikrofon tidak dibenarkan. Hidupkan dalam tetapan telefon untuk main permainan ini.';
  String get calibrating => en ? 'Shh… listening to the room' : 'Shh… mendengar bunyi bilik';
  String get blowNow => en ? 'Blow!' : 'Tiup!';
  String get sayAaa => en ? 'Say "Aaaaa"' : 'Sebut "Aaaaa"';
  String get welldone => en ? 'Well done!' : 'Hebat!';
  String get inhale => en ? 'Smell the flower…' : 'Hidu bunga…';
  String get exhale => en ? 'Blow the soup…' : 'Tiup sup…';
  String rainLeft(String t) => en ? 'Rain stops in $t' : 'Hujan berhenti dalam $t';
  String get rainOver => en ? 'The rain has stopped. Sleep tight.' : 'Hujan sudah berhenti. Selamat tidur.';
  String get stop => en ? 'Stop' : 'Berhenti';

  // Sign-in (beta 1: no accounts yet)
  String get betaLabel => en ? 'Beta 1' : 'Versi Beta 1';
  String get welcomeTitle => en ? 'Little Explorer' : 'Kembara Kecil';
  String get welcomeSub => en ? "Let's touch, listen, move and play together!" : 'Jom sentuh, dengar, bergerak dan main bersama!';
  String get signIn => en ? "Let's go!" : 'Jom Masuk!';
  String get signInNote => en ? 'No password needed in this beta.' : 'Tiada kata laluan diperlukan dalam versi beta ini.';
  String get whoPlays => en ? 'Who is playing today?' : 'Siapa nak main hari ini?';
  String get switchChild => en ? 'Switch child' : 'Tukar anak';
  String get signOut => en ? 'Sign out' : 'Keluar';
  String get pickAvatar => en ? 'Pick a character' : 'Pilih watak';
  String get profileFull => en ? 'This beta allows up to 3 children.' : 'Versi beta ini membenarkan sehingga 3 anak.';

  // Dashboard and tokens
  String get myTokens => en ? 'My badge collection' : 'Koleksi Lencana Saya';
  String get seeAll => en ? 'See all' : 'Lihat semua';
  String get noTokens => en ? 'Finish an activity to win your first badge!' : 'Habiskan satu aktiviti untuk dapat lencana pertama!';
  String nextMilestone(int left, String name) =>
      en ? '$left more to win $name!' : 'Lagi $left aktiviti untuk dapat $name!';
  String tokenCount(int n) => en ? '$n badges' : '$n lencana';
  String get comingSoon => en ? 'Coming soon' : 'Akan datang';
  String levels(int n) => en ? '$n levels' : '$n tahap';
  String level(int n, int of) => en ? 'Level $n of $of' : 'Tahap $n daripada $of';
  String get newToken => en ? 'New badge!' : 'Lencana baharu!';
  String get toDashboard => en ? 'Back to dashboard' : 'Ke dashboard';
  String get collected => en ? 'Collected' : 'Dikumpul';
  String get notYet => en ? 'Not yet' : 'Belum';
  String get milestonesTitle => en ? 'Special badges' : 'Lencana istimewa';
  String needActivities(int n) => en ? 'Finish $n activities' : 'Habiskan $n aktiviti';

  // Draw & think
  String get traceNow => en ? 'Follow the dots with your finger' : 'Ikut titik dengan jari';
  String popped(int n, int of) => en ? '$n of $of popped' : '$n daripada $of pecah';
  String get whoseShadow => en ? 'Whose shadow is this?' : 'Bayang siapa ini?';
  String get findPairs => en ? 'Find the pairs' : 'Cari pasangan';

  // Profiles
  String get newProfile => en ? 'Who is playing?' : 'Siapa yang bermain?';
  String get nickname => en ? "Child's nickname" : 'Nama panggilan anak';
  String get nicknameHelp => en ? 'A nickname is enough. No full name needed.' : 'Nama panggilan sudah cukup. Tidak perlu nama penuh.';
  String get birthMonth => en ? 'Birth month and year' : 'Bulan dan tahun lahir';
  String get save => en ? 'Save' : 'Simpan';
  String get nicknameError => en ? 'Please enter a nickname.' : 'Sila isi nama panggilan.';
  String get birthError => en ? 'Birth date cannot be in the future.' : 'Tarikh lahir tidak boleh pada masa depan.';
  String ageLabel(int months) {
    final y = months ~/ 12, m = months % 12;
    if (en) return y == 0 ? '$m months' : (m == 0 ? '$y years' : '$y yr $m mo');
    return y == 0 ? '$m bulan' : (m == 0 ? '$y tahun' : '$y tahun $m bulan');
  }

  // Parent gate & zone
  String get gateTitle => en ? 'For parents' : 'Untuk ibu bapa';
  String get gateHelp => en ? 'Type the answer in numbers.' : 'Taip jawapan dalam nombor.';
  String get gateWrong => en ? 'Not quite. Here is a new question.' : 'Belum tepat. Ini soalan baharu.';
  String get enter => en ? 'Enter' : 'Masuk';
  String get language => en ? 'Language' : 'Bahasa';
  String get children => en ? 'Children' : 'Anak-anak';
  String get addChild => en ? 'Add a child' : 'Tambah anak';
  String get freeOneProfile => en
      ? 'The free plan has 1 child profile. Family Pass allows up to 3.'
      : 'Pelan percuma ada 1 profil anak. Family Pass membenarkan sehingga 3.';
  String get deleteChild => en ? 'Delete' : 'Padam';
  String get familyPass => en ? 'Kembara Family Pass' : 'Kembara Family Pass';
  String get familyPassBody => en
      ? 'RM14.90 a month (7-day free trial) or RM99 a year. Subscriptions are not open yet.'
      : 'RM14.90 sebulan (percubaan percuma 7 hari) atau RM99 setahun. Langganan belum dibuka.';
  String get privacyTitle => en ? 'Privacy' : 'Privasi';
  String get privacyBody => en
      ? 'KembaraKecil stores only a nickname and birth month on this phone. Microphone sound is analysed on the phone and never recorded or sent anywhere. There are no ads.'
      : 'KembaraKecil hanya menyimpan nama panggilan dan bulan lahir dalam telefon ini. Bunyi mikrofon diproses dalam telefon dan tidak dirakam atau dihantar ke mana-mana. Tiada iklan.';
  String get tempVoice => en
      ? 'Voices in this preview use the phone\'s text-to-speech and will be replaced by real narrators.'
      : 'Suara dalam versi pratonton ini menggunakan suara telefon dan akan diganti dengan narator sebenar.';
}

const monthNamesMs = ['Jan', 'Feb', 'Mac', 'Apr', 'Mei', 'Jun', 'Jul', 'Ogo', 'Sep', 'Okt', 'Nov', 'Dis'];
const monthNamesEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
