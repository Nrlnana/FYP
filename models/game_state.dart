import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

// ── Maklumat Tahap (MoLIB Pemulihan Khas) ─────────────────────────────────────
class LevelInfo {
  final int level;
  final String title, subtitle, emoji, focusLabel, focusDesc, kpCode;
  final Color tabColor;
  LevelInfo({
    required this.level, required this.title, required this.subtitle,
    required this.emoji, required this.focusLabel, required this.focusDesc,
    required this.kpCode, required this.tabColor,
  });
}

final List<LevelInfo> allLevels = [
  LevelInfo(level:1, title:'Tahap 1', subtitle:'Huruf Vokal',      emoji:'🔤', kpCode:'KP1',
    focusLabel:'KP1 — HURUF VOKAL',
    focusDesc:'Mengenal huruf vokal: a, e, i, o, u',
    tabColor: const Color(0xFFFFC107)),
  LevelInfo(level:2, title:'Tahap 2', subtitle:'Huruf Konsonan',   emoji:'🅰️', kpCode:'KP2',
    focusLabel:'KP2 — HURUF KECIL KONSONAN',
    focusDesc:'Mengenal huruf kecil: b, c, d, f, g, h...',
    tabColor: const Color(0xFF7C4DFF)),
  LevelInfo(level:3, title:'Tahap 3', subtitle:'Suku Kata KV',     emoji:'🔡', kpCode:'KP4',
    focusLabel:'KP4 — SUKU KATA KV',
    focusDesc:'Membatang suku kata terbuka: ba, ca, du, ka...',
    tabColor: const Color(0xFF4CAF50)),
  LevelInfo(level:4, title:'Tahap 4', subtitle:'Perkataan KV+KV',  emoji:'📖', kpCode:'KP5',
    focusLabel:'KP5 — PERKATAAN KV+KV',
    focusDesc:'buku, jari, roti, mata, kuda, topi, ceri, meja',
    tabColor: const Color(0xFF2196F3)),
  LevelInfo(level:5, title:'Tahap 5', subtitle:'Perkataan V+KV',   emoji:'🌟', kpCode:'KP6',
    focusLabel:'KP6 — PERKATAAN V+KV',
    focusDesc:'ubi, ibu, api, alu, ikan, itik, obor, emak',
    tabColor: const Color(0xFFFF5722)),
  LevelInfo(level:6, title:'Tahap 6', subtitle:'Suku Kata KVK',    emoji:'💡', kpCode:'KP9',
    focusLabel:'KP9 — SUKU KATA KVK',
    focusDesc:'ketam, gajah, botol, pokok, kasut, kokok',
    tabColor: const Color(0xFF009688)),
  LevelInfo(level:7, title:'Tahap 7', subtitle:'Perkataan KV+KVK', emoji:'🏅', kpCode:'KP11',
    focusLabel:'KP11 — PERKATAAN KV+KVK',
    focusDesc:'katak, kotak, belon, kasut, sikat',
    tabColor: const Color(0xFFE91E63)),
  LevelInfo(level:8, title:'Tahap 8', subtitle:'Perkataan KVK+KVK',emoji:'🔱', kpCode:'KP13',
    focusLabel:'KP13 — PERKATAAN KVK+KVK',
    focusDesc:'rumput, coklat, cermin, sampan, biskut',
    tabColor: const Color(0xFF795548)),
  LevelInfo(level:9, title:'Tahap 9', subtitle:'KV+KV+KV',         emoji:'🏆', kpCode:'KP7',
    focusLabel:'KP7 — PERKATAAN KV+KV+KV',
    focusDesc:'kereta, kelapa, pelita, menara, kerusi',
    tabColor: const Color(0xFF673AB7)),
  LevelInfo(level:10, title:'Tahap 10', subtitle:'Perkataan KV+KVKK',emoji:'🎓', kpCode:'KP18',
    focusLabel:'KP18 — PERKATAAN KV+KVKK',
    focusDesc:'payung, kucing, pisang, jagung',
    tabColor: const Color(0xFF00BCD4)),
  LevelInfo(level:11, title:'Tahap 11', subtitle:'Ayat Mudah',     emoji:'📚', kpCode:'KP31',
    focusLabel:'KP31 — MEMBACA AYAT MUDAH',
    focusDesc:'Membaca dan membina ayat mudah',
    tabColor: const Color(0xFFFF9800)),
];

// ── Perkataan TEPAT dari MoLIB Pemulihan Khas ─────────────────────────────────
const Map<int, List<String>> allWords = {

  // KP1 — Huruf Vokal: gambar bermula dengan vokal a/e/i/o/u
  1: [
    'ayam','api','abu','awan','adik',        // a
    'emak','epal','enam','ekor','empat',     // e
    'ikan','itik','ibu','isi','intan',       // i
    'obor','otak','orkid','obek','ombak',    // o
    'ubat','unta','ulat','uban','ubi',       // u
  ],

  // KP2 — Huruf Kecil Konsonan: perkataan mudah 1 suku kata bermula konsonan
  2: [
    'baju','bola','buku','batu','babi',
    'cari','cari','cuba','cuka','cita',
    'dadu','dahi','daki','dara','dato',
    'gula','gali','guna','gigi','guru',
    'hati','hari','haba','hati','huhu',
    'jari','jaga','jala','jamu','judi',
  ],

  // KP4 — Suku Kata KV: perkataan 2 suku kata terbuka
  3: [
    'batu','beca','beki','duka','daki',
    'kaki','kuda','kuku','kali','kamu',
    'tali','tapi','tahu','taga','tiba',
    'lagi','luka','lidi','lama','laju',
    'susu','suka','sapa','siri','satu',
    'nasi','naga','nuri','naik','nota',
  ],

  // KP5 — Perkataan KV+KV (tepat dari MoLIB KP5)
  4: [
    'buku','jari','roti','mata','kuda',
    'topi','ceri','meja','bola','kaki',
    'susu','nasi','gula','baju','muka',
    'bata','lidi','paku','pita','siku',
    'bubu','kuku','tali','dadu','hati',
  ],

  // KP6 — Perkataan V+KV (tepat dari MoLIB KP6)
  5: [
    'ubi','ibu','api','alu','ikan',
    'itik','obor','emak','epal','enam',
    'ekor','otak','ubat','unta','ulat',
    'adik','awan','ayam','abah','usia',
  ],

  // KP9 — Suku Kata KVK: perkataan dari aktiviti MoLIB KP9
  6: [
    'ketam','gajah','botol','kasut','kokok',
    'pokok','bantal','kantal','botak','katak',
    'campur','tanduk','langit','pantai','padang',
    'mangga','rambut','cangkul','bungkus','tangan',
  ],

  // KP11 — Perkataan KV+KVK (tepat dari MoLIB KP11)
  7: [
    'katak','kotak','belon','kasut','sikat',
    'bayam','cawan','dawat','faham','galah',
    'harap','ikrar','jalur','kanan','lapan',
    'mawar','nampak','olah','pasar','ramai',
  ],

  // KP13 — Perkataan KVK+KVK (tepat dari MoLIB KP13)
  8: [
    'rumput','coklat','cermin','sampan','biskut',
    'bantal','cangkul','gergaji','hambat','kacang',
    'lompat','mungkin','nampak','pantun','rambut',
    'sambut','tunduk','umpan','zaman','tanduk',
  ],

  // KP7 — Perkataan KV+KV+KV (tepat dari MoLIB KP7)
  9: [
    'kereta','kelapa','pelita','menara','kerusi',
    'keliru','perahu','selalu','telaga','belanga',
    'gelama','kemudi','penari','seraya','tilam',
    'kolam','terima','saloma','melodi','gelora',
  ],

  // KP18 — Perkataan KV+KVKK (tepat dari MoLIB KP18)
  10: [
    'payung','kucing','pisang','jagung','kuning',
    'panjang','bintang','sarang','ranting','lalang',
    'cacing','dacing','kancing','lalang','patung',
    'lodang','loteng','puding','lading','ladang',
  ],

  // KP31 — Perkataan dalam ayat mudah (tepat dari MoLIB KP31)
  11: [
    'roti','kaya','makan','suka','adik',
    'kek','keju','Raju','tanam','pokok',
    'udang','beli','pasar','Chan','nuri',
    'burung','dahan','hinggap','sampah','hitam',
  ],
};

// ── Peta Emoji (sesuai dengan perkataan MoLIB) ────────────────────────────────
final Map<String, String> wordEmoji = {
  // KP1 — Vokal
  'ayam':'🐔','api':'🔥','abu':'🌫️','awan':'☁️','adik':'👦',
  'emak':'👩','epal':'🍎','enam':'6️⃣','ekor':'🦊','empat':'4️⃣',
  'ikan':'🐟','itik':'🦆','ibu':'👩','isi':'📦','intan':'💎',
  'obor':'🔦','otak':'🧠','orkid':'🌸','obek':'⚓','ombak':'🌊',
  'ubat':'💊','unta':'🐪','ulat':'🐛','uban':'👴','ubi':'🍠',
  // KP2 — Konsonan
  'baju':'👕','bola':'⚽','buku':'📚','batu':'🪨','babi':'🐷',
  'cari':'🔍','cuba':'💪','cuka':'🧴','cita':'💭',
  'dadu':'🎲','dahi':'😮','daki':'⛰️','dara':'👧','dato':'👴',
  'gula':'🍬','gali':'⛏️','guna':'🔧','gigi':'🦷','guru':'👩‍🏫',
  'hati':'💗','hari':'☀️','haba':'🌡️','huhu':'🦉',
  'jari':'☝️','jaga':'👀','jala':'🎣','jamu':'🌿','judi':'🎰',
  // KP4 — Suku Kata KV
  'batu':'🪨','beca':'🛺','beki':'🔔','duka':'😢','daki':'⛰️',
  'kaki':'🦶','kuda':'🐴','kuku':'💅','kali':'🌊','kamu':'👤',
  'tali':'🪢','tapi':'🚪','tahu':'🫛','tiba':'🚀',
  'lagi':'🔄','luka':'🩹','lidi':'🪄','lama':'⏳','laju':'💨',
  'suka':'❤️','sapa':'👋','siri':'📺','satu':'1️⃣',
  'nasi':'🍚','naga':'🐉','nuri':'🦜','naik':'⬆️','nota':'📝',
  // KP5 — KV+KV
  'roti':'🍞','mata':'👁️','topi':'🧢','ceri':'🍒','meja':'🪑',
  'susu':'🥛','gula':'🍬','baju':'👕','muka':'😊','bata':'🧱',
  'lidi':'🪄','paku':'🔩','pita':'🎀','siku':'💪',
  'bubu':'🎣','kuku':'💅','tali':'🪢','dadu':'🎲','hati':'💗',
  // KP6 — V+KV
  'ubi':'🍠','api':'🔥','alu':'🥣','obor':'🔦','emak':'👩',
  'epal':'🍎','ekor':'🦊','otak':'🧠','ubat':'💊','unta':'🐪',
  'ulat':'🐛','abah':'👨','awan':'☁️','ayam':'🐔','usia':'⏳',
  // KP9 — KVK
  'ketam':'🦀','gajah':'🐘','botol':'🧴','kasut':'👟','kokok':'🐓',
  'pokok':'🌳','bantal':'🛏️','botak':'👴','campur':'🍲','tanduk':'🦌',
  'langit':'⛅','pantai':'🏖️','padang':'🌾','mangga':'🥭','rambut':'💇',
  'tangan':'🤲',
  // KP11 — KV+KVK
  'katak':'🐸','kotak':'📦','belon':'🎈','sikat':'🪮','bayam':'🥬',
  'cawan':'☕','dawat':'🖊️','faham':'🤔','galah':'🏑','harap':'🙏',
  'jalur':'📏','kanan':'➡️','lapan':'8️⃣','mawar':'🌹','nampak':'👁️',
  'olah':'🤸','pasar':'🏪','ramai':'👥',
  // KP13 — KVK+KVK
  'rumput':'🌿','coklat':'🍫','cermin':'🪞','sampan':'🚣','biskut':'🍪',
  'bantal':'🛏️','cangkul':'⛏️','hambat':'🏃','kacang':'🥜',
  'lompat':'🦘','rambut':'💇','sambut':'🎊','tanduk':'🦌',
  // KP7 — KV+KV+KV
  'kereta':'🚗','kelapa':'🥥','pelita':'🕯️','menara':'🗼','kerusi':'🪑',
  'keliru':'😵','perahu':'🚣','selalu':'🔄','telaga':'🪣','belanga':'🫕',
  'gelama':'🐟','kemudi':'⚙️','penari':'💃','terima':'🙏',
  // KP18 — KV+KVKK
  'payung':'☂️','kucing':'🐱','pisang':'🍌','jagung':'🌽','kuning':'🟡',
  'panjang':'📏','bintang':'⭐','sarang':'🪺','ranting':'🌿','lalang':'🌾',
  'cacing':'🪱','dacing':'⚖️','kancing':'🔘','patung':'🪆','lodang':'🪣',
  // KP31 — Ayat mudah
  'roti':'🍞','kaya':'💰','makan':'🍽️','suka':'❤️',
  'kek':'🎂','keju':'🧀','tanam':'🌱','pokok':'🌳',
  'udang':'🦐','beli':'🛒','pasar':'🏪',
  'nuri':'🦜','burung':'🐦','dahan':'🌿','hinggap':'🐦',
  'sampah':'🗑️','hitam':'⬛',
};

String emojiFor(String word) => wordEmoji[word] ?? '📝';

// ── Tutorial setiap tahap (MoLIB) ─────────────────────────────────────────────
final Map<int, Map<String, dynamic>> levelTutorial = {
  1: {
    'title': 'KP1 — Huruf Vokal: a, e, i, o, u',
    'steps': [
      '1.  Dalam Bahasa Melayu ada 5 huruf vokal: a, e, i, o, u',
      '2.  Huruf vokal boleh berdiri sendiri sebagai perkataan',
      '3.  Vokal "a" — ayam, api, abu, awan, adik',
      '4.  Vokal "e" — emak, epal, enam, ekor, empat',
      '5.  Vokal "i" — ikan, itik, ibu, isi, intan',
      '6.  Vokal "o" — obor, otak, orkid, ombak',
      '7.  Vokal "u" — ubat, unta, ulat, uban, ubi',
    ],
    'tip': 'Ingat: a-e-i-o-u boleh dinyanyikan! Cuba nyanyi bersama guru.',
  },
  2: {
    'title': 'KP2 — Huruf Kecil Konsonan',
    'steps': [
      '1.  Huruf konsonan = semua huruf SELAIN a, e, i, o, u',
      '2.  Ada 21 huruf konsonan dalam Bahasa Melayu',
      '3.  b, c, d, f, g, h, j, k, l, m, n, p, r, s, t, v, w, x, y, z',
      '4.  Jangan keliru: huruf b dan d, p dan q',
      '5.  Huruf b — perutnya di sebelah kanan: baju, bola, buku',
      '6.  Huruf d — perutnya di sebelah kiri: dadu, dahi, dara',
    ],
    'tip': 'Cara ingat b dan d: tulis "bed" - b ada perut kanan, d ada perut kiri.',
  },
  3: {
    'title': 'KP4 — Suku Kata KV (Konsonan + Vokal)',
    'steps': [
      '1.  Suku kata KV = 1 konsonan + 1 vokal',
      '2.  Contoh: ba, ca, du, ka, ta, la, su, na, ki, lu',
      '3.  Cara baca bergred: b...a = ba, k...a = ka',
      '4.  Gabung 2 suku kata: ba+tu = batu, su+su = susu',
      '5.  Cuba: ka+ki = kaki, na+si = nasi, ku+da = kuda',
    ],
    'tip': 'Suku kata KV adalah asas bacaan BM. Kuasai ini dulu sebelum maju!',
  },
  4: {
    'title': 'KP5 — Perkataan KV+KV',
    'steps': [
      '1.  Perkataan KV+KV ada 2 suku kata terbuka',
      '2.  bu+ku = buku, ja+ri = jari (SAGA)',
      '3.  ro+ti = roti, ma+ta = mata, ku+da = kuda (WIRA)',
      '4.  to+pi = topi, ce+ri = ceri, me+ja = meja (WAJA)',
      '5.  Baca bergred: bu...ku, bu-ku, buku!',
    ],
    'tip': 'Tepuk tangan ikut suku kata: bu (tepuk) ku (tepuk) = buku!',
  },
  5: {
    'title': 'KP6 — Perkataan V+KV (Bermula Vokal)',
    'steps': [
      '1.  Perkataan ini bermula dengan huruf VOKAL',
      '2.  u+bi = ubi, i+bu = ibu, a+pi = api (SAGA)',
      '3.  a+lu = alu, i+kan = ikan, i+tik = itik (WIRA)',
      '4.  o+bor = obor, e+mak = emak, e+pal = epal (WAJA)',
      '5.  Dengar baik-baik bunyi vokal di hadapan!',
    ],
    'tip': 'Vokal di hadapan berbunyi kuat: "IKAN", "IBU", "API"!',
  },
  6: {
    'title': 'KP9 — Suku Kata KVK (Tertutup)',
    'steps': [
      '1.  Suku kata KVK = konsonan + vokal + konsonan',
      '2.  Suku kata "tertutup" sebab berakhir dengan konsonan',
      '3.  Contoh dari MoLIB: tam, jah, sut, tol, kok, tak',
      '4.  Gabung: ke+tam = ketam, bo+tol = botol',
      '5.  ka+tak = katak, ga+jah = gajah, po+kok = pokok',
    ],
    'tip': 'Bunyi akhir KVK tersekat di tekak - "ketAM", "botOL"!',
  },
  7: {
    'title': 'KP11 — Perkataan KV+KVK',
    'steps': [
      '1.  Gabungan suku kata terbuka (KV) + tertutup (KVK)',
      '2.  ka+tak = katak, ko+tak = kotak (SAGA)',
      '3.  be+lon = belon, ka+sut = kasut (WIRA)',
      '4.  si+kat = sikat, ba+yam = bayam (WAJA)',
      '5.  Eja bergred: ka...tak, ka-tak, katak!',
    ],
    'tip': 'Bahagian pertama terbuka, kedua tertutup. Cuba dengar perbezaannya!',
  },
  8: {
    'title': 'KP13 — Perkataan KVK+KVK',
    'steps': [
      '1.  Perkataan ini ada 2 suku kata tertutup',
      '2.  rum+put = rumput, cok+lat = coklat (SAGA)',
      '3.  cer+min = cermin, sam+pan = sampan (WIRA)',
      '4.  bis+kut = biskut (WAJA)',
      '5.  Imlak: guru sebut, murid tulis perkataan',
    ],
    'tip': 'Kedua-dua suku kata tertutup - "RUMput", "COKlat"!',
  },
  9: {
    'title': 'KP7 — Perkataan KV+KV+KV (3 Suku Kata)',
    'steps': [
      '1.  Perkataan ini ada 3 suku kata terbuka',
      '2.  ke+re+ta = kereta, ke+la+pa = kelapa (SAGA)',
      '3.  pe+li+ta = pelita (WIRA)',
      '4.  me+na+ra = menara, ke+ru+si = kerusi (WAJA)',
      '5.  3 tepukan: ke (tepuk) re (tepuk) ta (tepuk) = kereta!',
    ],
    'tip': 'Tepuk tangan 3 kali ikut suku kata: ke-re-ta!',
  },
  10: {
    'title': 'KP18 — Perkataan KV+KVKK',
    'steps': [
      '1.  Suku kata kedua berakhir dengan 2 konsonan (KK)',
      '2.  pa+yung = payung, ku+cing = kucing (SAGA)',
      '3.  pi+sang = pisang (WIRA)',
      '4.  ja+gung = jagung, ku+ning = kuning (WAJA)',
      '5.  Ayat: "Ini kucing.", "Ini payung ibu.", "Pisang masak warna kuning."',
    ],
    'tip': 'Bunyi akhir -ng, -ng mesti jelas: "pisANG", "jagUNG"!',
  },
  11: {
    'title': 'KP31 — Membaca dan Membina Ayat Mudah',
    'steps': [
      '1.  Ayat mudah dari MoLIB: Adik suka roti kaya.',
      '2.  Raju makan kek keju.',
      '3.  Haji Rani tanam pokok kelapa.',
      '4.  Burung nuri hinggap di dahan.',
      '5.  Chan Ho beli udang di pasar.',
      '6.  Tong sampah itu warna hitam.',
      '7.  Salmah beli belimbing madu.',
    ],
    'tip': 'Tahniah! Kamu sudah boleh membaca ayat penuh seperti buku!',
  },
};

// ── Bina Soalan dengan Distraktor Bijak ───────────────────────────────────────
List<WordQuestion> buildQuestions(int level) {
  final wordsForLevel = List<String>.from(allWords[level]!);
  wordsForLevel.shuffle();

  return wordsForLevel.take(5).map((w) {
    final pool = List<String>.from(allWords[level]!)..remove(w);
    final diffLength = pool.where((p) => p.length != w.length).toList()..shuffle();
    final diffFirst  = pool.where((p) => p.length == w.length && p[0] != w[0]).toList()..shuffle();
    final rest       = pool.where((p) => p.length == w.length && p[0] == w[0]).toList()..shuffle();

    final distractors = <String>[];
    for (final src in [diffLength, diffFirst, rest]) {
      for (final d in src) {
        if (!distractors.contains(d) && distractors.length < 3) distractors.add(d);
      }
      if (distractors.length == 3) break;
    }
    for (final p in pool) {
      if (!distractors.contains(p) && distractors.length < 3) distractors.add(p);
    }

    final choices = ([w, distractors[0], distractors[1], distractors[2]]..shuffle());

    // Tile bank — makin banyak huruf extra mengikut tahap
    final allLetters = ['m','b','s','k','p','r','t','d','n','l','g','h','c','j','f','z','y','e','a','i','u','o'];
    allLetters.shuffle();
    final wordLetters = w.split('');
    final extraCount = level <= 3 ? 2 : level <= 6 ? 4 : 6;
    final extras = allLetters.where((e) => !wordLetters.contains(e)).take(extraCount).toList();
    final tileBank = [...wordLetters, ...extras]..shuffle();

    // Hint huruf pertama hanya untuk tahap 1-6
    final showHint = level <= 6;

    return WordQuestion(word: w, emoji: emojiFor(w), choices: choices,
      tileBank: tileBank, showHint: showHint);
  }).toList();
}

class WordQuestion {
  final String word, emoji;
  final List<String> choices, tileBank;
  final bool showHint;
  WordQuestion({required this.word, required this.emoji,
    required this.choices, required this.tileBank, this.showHint = true});
}

// ── Game State ─────────────────────────────────────────────────────────────────
class GameState extends ChangeNotifier {
  String _playerName = 'Pelajar';
  String _playerEmoji = '👦';
  int _xp = 0, _appLevel = 1, _activityCount = 0, _badgeCount = 0, _streakCount = 0;
  final Map<int, int> _levelProgress = {for (int i = 1; i <= 11; i++) i: 0};
  final List<String> _unlockedBadges = [];
  bool _loaded = false;

  GameState() { _loadFromPrefs(); }

  String get playerName  => _playerName;
  String get playerEmoji => _playerEmoji;
  int get xp             => _xp;
  int get appLevel       => _appLevel;
  int get activityCount  => _activityCount;
  int get badgeCount     => _badgeCount;
  int get streakCount    => _streakCount;
  bool get loaded        => _loaded;
  Map<int, int> get levelProgress => _levelProgress;
  List<String> get unlockedBadges => _unlockedBadges;
  double get xpBarProgress => (_xp % 300) / 300;

  bool isLevelUnlocked(int lvl) {
    if (lvl == 1) return true;
    return (_levelProgress[lvl - 1] ?? 0) >= 20;
  }
  int progressOf(int lvl) => _levelProgress[lvl] ?? 0;

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _playerName    = prefs.getString('playerName') ?? 'Pelajar';
    _playerEmoji   = prefs.getString('playerEmoji') ?? '👦';
    _xp            = prefs.getInt('xp') ?? 0;
    _appLevel      = prefs.getInt('appLevel') ?? 1;
    _activityCount = prefs.getInt('activityCount') ?? 0;
    _badgeCount    = prefs.getInt('badgeCount') ?? 0;
    _streakCount   = prefs.getInt('streakCount') ?? 0;
    for (int i = 1; i <= 11; i++) {
      _levelProgress[i] = prefs.getInt('levelProgress_$i') ?? 0;
    }
    _unlockedBadges..clear()..addAll(prefs.getStringList('unlockedBadges') ?? []);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', _playerName);
    await prefs.setString('playerEmoji', _playerEmoji);
    await prefs.setInt('xp', _xp);
    await prefs.setInt('appLevel', _appLevel);
    await prefs.setInt('activityCount', _activityCount);
    await prefs.setInt('badgeCount', _badgeCount);
    await prefs.setInt('streakCount', _streakCount);
    for (int i = 1; i <= 11; i++) {
      await prefs.setInt('levelProgress_$i', _levelProgress[i] ?? 0);
    }
    await prefs.setStringList('unlockedBadges', _unlockedBadges);
  }

  Future<void> setPlayerName(String name, String emoji) async {
    _playerName  = name.trim().isEmpty ? 'Pelajar' : name.trim();
    _playerEmoji = emoji;
    await _saveToPrefs(); notifyListeners();
  }

  void addXp(int amount) {
    _xp += amount; _appLevel = (_xp ~/ 300) + 1; _activityCount++;
    _saveToPrefs(); notifyListeners();
  }

  void incrementStreak() { _streakCount++; _saveToPrefs(); notifyListeners(); }
  void resetStreak()     { _streakCount = 0; _saveToPrefs(); notifyListeners(); }

  void updateLevelProgress(int lvl, int delta) {
    final current = _levelProgress[lvl] ?? 0;
    _levelProgress[lvl] = (current + delta).clamp(0, 100);
    if ((_levelProgress[lvl] ?? 0) >= 100) {
      final badgeName = allLevels[lvl - 1].subtitle;
      if (!_unlockedBadges.contains(badgeName)) {
        _unlockedBadges.add(badgeName); _badgeCount++;
      }
    }
    _saveToPrefs(); notifyListeners();
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _playerName = 'Pelajar'; _playerEmoji = '👦';
    _xp = 0; _appLevel = 1; _activityCount = 0; _badgeCount = 0; _streakCount = 0;
    _levelProgress.updateAll((_, __) => 0); _unlockedBadges.clear();
    notifyListeners();
  }
}
