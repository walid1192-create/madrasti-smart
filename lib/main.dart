import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

final SpeechTeacher speech = SpeechTeacher();

class SpeechTeacher {
  final FlutterTts tts = FlutterTts();
  bool enabled = true;
  final Random random = Random();

  final praise = [
    'واااو! أحسنت يا بطل!',
    'رائع جداً! أنا فخورة بك!',
    'يا سلام! إجابة ممتازة!',
    'برافو! أنت نجم!',
    'مذهل! استمر يا صديقي!',
  ];

  final tryAgain = [
    'لا بأس يا بطل، حاول مرة أخرى!',
    'اقتربت! أنت تستطيع!',
    'هيا نفكر معاً!',
    'محاولة جميلة! جرب مرة أخرى!',
  ];

  Future<void> say(String text, {String language = 'ar'}) async {
    if (!enabled || text.trim().isEmpty) return;
    try {
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.36);
      await tts.setPitch(1.12);
      await tts.setVolume(1);
      await tts.awaitSpeakCompletion(true);
      await tts.speak(text);
    } catch (_) {}
  }

  Future<void> sayEnglish(String text) =>
      say(text, language: 'en-US');

  Future<void> pause() =>
      Future.delayed(const Duration(milliseconds: 450));

  Future<void> sayPraise() async {
    await say(praise[random.nextInt(praise.length)]);
  }

  Future<void> sayTryAgain() async {
    await say(tryAgain[random.nextInt(tryAgain.length)]);
  }

  Future<void> sayAnimalArabic(String name) => say(name);

  Future<void> sayAnimalEnglish(String name, String sentence) async {
    await sayEnglish(name);
    await pause();
    await sayEnglish(sentence);
  }

  Future<void> sayLetter(
      String letter, String word, String language) async {
    if (language == 'ar') {
      await say('$letter ... $word');
    } else {
      await sayEnglish('$letter ... $word');
    }
  }
}

// ================= الحروف العربية =================

const arabicLetters = [
  ['أ', 'أسد', '🦁'], ['ب', 'بيت', '🏠'],
  ['ت', 'تمر', '🌴'], ['ث', 'ثوب', '👕'],
  ['ج', 'جمل', '🐪'], ['ح', 'حليب', '🥛'],
  ['خ', 'خبز', '🍞'], ['د', 'دب', '🐻'],
  ['ذ', 'ذهب', '✨'], ['ر', 'رمان', '🍎'],
  ['ز', 'زيتون', '🫒'], ['س', 'سمكة', '🐟'],
  ['ش', 'شمس', '☀️'], ['ص', 'صقر', '🦅'],
  ['ض', 'ضفدع', '🐸'], ['ط', 'طائرة', '✈️'],
  ['ظ', 'ظل', '🌳'], ['ع', 'عنب', '🍇'],
  ['غ', 'غيمة', '☁️'], ['ف', 'فراشة', '🦋'],
  ['ق', 'قلم', '✏️'], ['ك', 'كتاب', '📘'],
  ['ل', 'ليمون', '🍋'], ['م', 'موز', '🍌'],
  ['ن', 'نحلة', '🐝'], ['ه', 'هدية', '🎁'],
  ['و', 'وردة', '🌹'], ['ي', 'يد', '✋'],
];

// ================= الحروف الإنجليزية =================

const englishLetters = [
  ['A', 'Apple', '🍎'], ['B', 'Ball', '⚽'],
  ['C', 'Cat', '🐱'], ['D', 'Dog', '🐶'],
  ['E', 'Elephant', '🐘'], ['F', 'Fish', '🐟'],
  ['G', 'Goat', '🐐'], ['H', 'House', '🏠'],
  ['I', 'Ice cream', '🍦'], ['J', 'Juice', '🧃'],
  ['K', 'Kite', '🪁'], ['L', 'Lion', '🦁'],
  ['M', 'Moon', '🌙'], ['N', 'Nest', '🪺'],
  ['O', 'Orange', '🍊'], ['P', 'Pencil', '✏️'],
  ['Q', 'Queen', '👑'], ['R', 'Rabbit', '🐰'],
  ['S', 'Sun', '☀️'], ['T', 'Tiger', '🐯'],
  ['U', 'Umbrella', '☂️'], ['V', 'Van', '🚐'],
  ['W', 'Whale', '🐳'], ['X', 'Xylophone', '🎵'],
  ['Y', 'Yo-yo', '🪀'], ['Z', 'Zebra', '🦓'],
];

// ================= الحيوانات =================

const animals = [
  ['الأسد', 'Lion', '🦁', 'A lion is a wild mammal.'],
  ['الفيل', 'Elephant', '🐘', 'An elephant is a large mammal.'],
  ['الزرافة', 'Giraffe', '🦒', 'A giraffe has a long neck.'],
  ['القرد', 'Monkey', '🐒', 'A monkey can climb trees.'],
  ['الحصان', 'Horse', '🐎', 'A horse can run fast.'],
  ['البقرة', 'Cow', '🐄', 'A cow gives us milk.'],
  ['الخروف', 'Sheep', '🐑', 'A sheep has wool.'],
  ['الأرنب', 'Rabbit', '🐇', 'A rabbit has long ears.'],
  ['الدلفين', 'Dolphin', '🐬', 'A dolphin lives in the sea.'],
  ['السمكة', 'Fish', '🐠', 'A fish lives in water.'],
  ['السلحفاة', 'Turtle', '🐢', 'A turtle has a hard shell.'],
  ['النسر', 'Eagle', '🦅', 'An eagle is a bird of prey.'],
  ['الببغاء', 'Parrot', '🦜', 'A parrot can imitate sounds.'],
  ['البطريق', 'Penguin', '🐧', 'A penguin cannot fly.'],
  ['الفراشة', 'Butterfly', '🦋', 'A butterfly has colorful wings.'],
  ['النحلة', 'Bee', '🐝', 'A bee makes honey.'],
];

// ================= التطبيق =================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MadrastiApp());
}

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مدرستي الذكية',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769AA),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5E5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFF1D6),
          foregroundColor: Color(0xFF174A78),
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ================= الصفحة الرئيسية: الكتاب =================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  String childName = '';
  int age = 6, stars = 0, completed = 0;
  bool sound = true, loading = true, opened = false;

  late AnimationController bookController;
  late Animation<double> bookAnimation;

  @override
  void initState() {
    super.initState();

    bookController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    bookAnimation = CurvedAnimation(
      parent: bookController,
      curve: Curves.easeInOutCubic,
    );

    _load();
  }

  @override
  void dispose() {
    bookController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();

    childName = p.getString('child_name') ?? '';
    age = p.getInt('child_age') ?? 6;
    stars = p.getInt('stars') ?? 0;
    completed = p.getInt('completed') ?? 0;
    sound = p.getBool('sound') ?? true;
    speech.enabled = sound;

    if (mounted) setState(() => loading = false);

    if (childName.isEmpty && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _profile(first: true);
      });
    }
  }

  Future<void> _profile({bool first = false}) async {
    final name = TextEditingController(text: childName);
    int chosenAge = age;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: !first,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('لنتعرف عليك! 👋'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  labelText: 'اسم الطفل',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButton<int>(
                value: chosenAge,
                isExpanded: true,
                items: List.generate(8, (i) => i + 5)
                    .map((v) => DropdownMenuItem(
                          value: v,
                          child: Text('$v سنوات'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) refresh(() => chosenAge = v);
                },
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (result == true && name.text.trim().isNotEmpty) {
      final p = await SharedPreferences.getInstance();
      childName = name.text.trim();
      age = chosenAge;
      await p.setString('child_name', childName);
      await p.setInt('child_age', age);
      if (mounted) setState(() {});
      await speech.say('أهلاً يا $childName! هيا نتعلم ونمرح!');
    } else if (first && mounted && childName.isEmpty) {
      await _profile(first: true);
    }

    name.dispose();
  }

  Future<void> _reward() async {
    final p = await SharedPreferences.getInstance();
    stars++;
    completed++;
    await p.setInt('stars', stars);
    await p.setInt('completed', completed);
    if (mounted) setState(() {});
  }

  Future<void> _toggleSound() async {
    sound = !sound;
    speech.enabled = sound;
    final p = await SharedPreferences.getInstance();
    await p.setBool('sound', sound);
    if (!sound) await speech.tts.stop();
    if (mounted) setState(() {});
  }

  Future<void> _exit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('هل تريد الخروج؟'),
        content: const Text('سنراك قريباً يا بطل! 🌟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('البقاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await speech.tts.stop();
      await SystemNavigator.pop();
    }
  }

  void _open(String title, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, animation, secondaryAnimation) =>
            LessonShell(title: title, child: page),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final rotate = Tween<double>(
            begin: pi / 2,
            end: 0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ));

          return AnimatedBuilder(
            animation: rotate,
            child: child,
            builder: (_, child) {
              return Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..rotateY(rotate.value),
                child: child,
              );
            },
          );
        },
      ),
    );
  }

  void _openBook() {
    if (opened) return;
    setState(() => opened = true);
    bookController.forward();
    speech.say('أهلاً يا بطل! افتح كتابك ولنبدأ التعلم!');
  }

  List<_Tile> _tiles() => [
        _Tile('الحروف واللغات', '🔤', const Color(0xFFFFD8EE),
            () => _open('الحروف واللغات', const LettersPage())),
        _Tile('الأرقام من 0 إلى 100', '🔢', const Color(0xFFFFE7A8),
            () => _open('الأرقام', const NumbersPage())),
        _Tile('الحساب والألعاب', '➕', const Color(0xFFD5F5B9),
            () => _open('الحساب', MathPage(onCorrect: _reward))),
        _Tile('عالم الحيوانات', '🦁', const Color(0xFFE8D2FF),
            () => _open('عالم الحيوانات', const AnimalsPage())),
        _Tile('الألوان والأشكال والفواكه', '🍎',
            const Color(0xFFCDEEFF),
            () => _open('الألوان والأشكال',
                SkillsPage(onCorrect: _reward))),
        _Tile('النظافة والسلامة والآداب', '🧼',
            const Color(0xFFCFF5E9),
            () => _open('حياتي الجميلة', const ValuesPage())),
        _Tile('قصص مصورة ثلاثية الأبعاد', '📖',
            const Color(0xFFFFD6B5),
            () => _open('قصص مصورة', const StoriesPage())),
        _Tile('الذاكرة والتركيز', '🧠', const Color(0xFFE2D7FF),
            () => _open('لعبة الذاكرة', MemoryPage(onCorrect: _reward))),
        _Tile('إنجازاتي ومتابعة الأولياء', '🏆',
            const Color(0xFFFFE0E0),
            () => _open('لوحة الإنجازات', ProgressPage(
                  stars: stars,
                  completed: completed,
                  name: childName,
                ))),
      ];

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF62C6F5),
              Color(0xFFFFE7B5),
              Color(0xFFFFF4DB),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _topBar(),
              Expanded(
                child: AnimatedBuilder(
                  animation: bookAnimation,
                  builder: (context, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        if (bookAnimation.value > 0.35)
                          Opacity(
                            opacity: ((bookAnimation.value - 0.35) / 0.65)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                            child: _buildOpenBook(),
                          ),
                        if (bookAnimation.value < 0.85)
                          Transform(
                            alignment: Alignment.centerLeft,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0015)
                              ..rotateY(-bookAnimation.value * pi / 2),
                            child: Opacity(
                              opacity: (1 - bookAnimation.value * 1.4)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                              child: _cover(),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
      child: Row(
        children: [
          Expanded(
            child: _smallBadge(
              '👋 ${childName.isEmpty ? 'أهلاً يا بطل!' : childName}',
            ),
          ),
          const SizedBox(width: 5),
          _smallBadge('⭐ $stars'),
          const SizedBox(width: 5),
          IconButton.filled(
            onPressed: _toggleSound,
            style: IconButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
            icon: Icon(sound ? Icons.volume_up : Icons.volume_off),
          ),
          IconButton.filled(
            onPressed: () => _profile(),
            style: IconButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
    );
  }

  Widget _smallBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5D9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF68421D),
        ),
      ),
    );
  }

  Widget _cover() {
    return GestureDetector(
      onTap: _openBook,
      child: Container(
        width: 310,
        height: 470,
        margin: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD45C), Color(0xFFFF9D36)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFF9A5423), width: 7),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 22,
              offset: Offset(9, 13),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white.withOpacity(0.8),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(19),
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 25,
              right: 20,
              child: Text('⭐ ✨ ⭐',
                  style: TextStyle(fontSize: 27)),
            ),
            const Positioned(
              top: 62,
              left: 0,
              right: 0,
              child: Text(
                'مدرستي\nالذكية',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 45,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0754A2),
                  shadows: [
                    Shadow(
                      color: Colors.white,
                      blurRadius: 3,
                      offset: Offset(2, 3),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 175,
              left: 0,
              right: 0,
              child: Text(
                '👧🏻',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 125),
              ),
            ),
            Positioned(
              bottom: 95,
              left: 10,
              right: 10,
              child: Text(
                childName.isEmpty
                    ? 'مرحباً بك يا بطل!'
                    : 'مرحباً يا $childName!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF693A12),
                ),
              ),
            ),
            Positioned(
              bottom: 28,
              left: 25,
              right: 25,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: const Color(0xFF0873C9),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  '📖 اضغط لفتح الكتاب',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // تم تغيير الاسم لتجنب التعارض مع دالة فتح الكتاب _openBook.
  Widget _buildOpenBook() {
    final tiles = _tiles();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E7),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFF9C693E), width: 5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 18,
            offset: Offset(4, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFFFE2A8),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(17),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📚 ', style: TextStyle(fontSize: 24)),
                const Text(
                  'فهرس كتابي الجميل',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF70421F),
                  ),
                ),
                const Text(' 🌈', style: TextStyle(fontSize: 24)),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0D6),
                      border: Border(
                        right: BorderSide(
                          color: Colors.brown.shade200,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('👧🏻',
                            style: TextStyle(fontSize: 72)),
                        const Text(
                          'هيا نتعلم ونلعب!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF7B431E),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('⭐ $stars نجمة',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        const Text('كل صفحة مغامرة جديدة!',
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(7),
                    itemCount: tiles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.12,
                      crossAxisSpacing: 7,
                      mainAxisSpacing: 7,
                    ),
                    itemBuilder: (_, i) => _BookTile(
                      tile: tiles[i],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6337D8),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                if (!opened) {
                  _openBook();
                } else {
                  setState(() => opened = false);
                  bookController.reverse();
                }
              },
              icon: Icon(opened ? Icons.menu_book : Icons.home),
              label: Text(opened ? 'الغلاف' : 'افتح الكتاب'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE83B70),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: _exit,
              icon: const Icon(Icons.exit_to_app),
              label: const Text('خروج'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile {
  final String title, emoji;
  final Color color;
  final VoidCallback action;

  _Tile(this.title, this.emoji, this.color, this.action);
}

class _BookTile extends StatelessWidget {
  final _Tile tile;
  const _BookTile({required this.tile});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tile.color,
      elevation: 4,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: tile.action,
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tile.emoji,
                  style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 5),
              Text(
                tile.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF49351F),
                ),
              ),
              const Icon(Icons.play_circle_fill,
                  color: Colors.deepPurple, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= إطار الدروس =================

class LessonShell extends StatelessWidget {
  final String title;
  final Widget child;

  const LessonShell({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF8E9), Color(0xFFE6F5FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: child,
      ),
    );
  }
}

// ================= الحروف =================

class LettersPage extends StatelessWidget {
  const LettersPage({super.key});

  Widget _letterGrid(List<List<String>> data, String language) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: data.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.05,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final x = data[i];
        return _LearnCard(
          emoji: x[2],
          title: x[0],
          subtitle: x[1],
          onTap: () => speech.sayLetter(x[0], x[1], language),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const Material(
              color: Colors.white,
              child: TabBar(
                tabs: [
                  Tab(text: 'العربية'),
                  Tab(text: 'English'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _letterGrid(arabicLetters, 'ar'),
                  _letterGrid(englishLetters, 'en'),
                ],
              ),
            ),
          ],
        ),
      );
}

// ================= الأرقام =================

class NumbersPage extends StatelessWidget {
  const NumbersPage({super.key});

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: 101,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          childAspectRatio: 1.2,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemBuilder: (_, i) => Card(
          color: i.isEven
              ? Colors.lightBlue.shade50
              : Colors.orange.shade50,
          child: InkWell(
            onTap: () => speech.say('$i'),
            child: Center(
              child: Text(
                '$i',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
}

// ================= الحساب =================

class MathPage extends StatefulWidget {
  final VoidCallback onCorrect;
  const MathPage({super.key, required this.onCorrect});

  @override
  State<MathPage> createState() => _MathPageState();
}

class _MathPageState extends State<MathPage> {
  final random = Random();
  final answer = TextEditingController();

  int a = 4, b = 3, score = 0;
  String op = '+', message = '';
  bool answered = false;
  int streak = 0;

  int get result => op == '+'
      ? a + b
      : op == '−'
          ? a - b
          : op == '×'
              ? a * b
              : a ~/ b;

  void next() {
    setState(() {
      if (op == '÷') {
        b = random.nextInt(9) + 1;
        a = b * (random.nextInt(10) + 1);
      } else if (op == '−') {
        a = random.nextInt(20) + 1;
        b = random.nextInt(a + 1);
      } else {
        a = random.nextInt(10) + 1;
        b = random.nextInt(10) + 1;
      }
      answer.clear();
      message = '';
      answered = false;
    });
  }

  Future<void> celebrate() async {
    if (!mounted) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌟🎉👏',
                style: TextStyle(fontSize: 45)),
            const SizedBox(height: 12),
            Text(
              streak >= 3
                  ? 'ثلاث إجابات رائعة! أنت بطل!'
                  : 'إجابة صحيحة! أحسنت!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('⭐ ⭐ ⭐',
                style: TextStyle(fontSize: 28)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('هيا نكمل'),
          ),
        ],
      ),
    );

    await speech.sayPraise();
  }

  Future<void> check() async {
    if (answered) return;

    if (int.tryParse(answer.text.trim()) == result) {
      setState(() {
        answered = true;
        score++;
        streak++;
        message = 'أحسنت! إجابة صحيحة ⭐';
      });
      widget.onCorrect();
      await celebrate();
    } else {
      setState(() {
        streak = 0;
        message = 'حاول مرة أخرى، أنت تستطيع 💪';
      });
      await speech.sayTryAgain();
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Wrap(
            spacing: 8,
            children: ['+', '−', '×', '÷']
                .map(
                  (x) => ChoiceChip(
                    label: Text(x),
                    selected: op == x,
                    onSelected: (_) {
                      setState(() => op = x);
                      next();
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 25),
          Text(
            '$a  $op  $b  =  ؟',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextField(
            controller: answer,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration:
                const InputDecoration(labelText: 'اكتب الإجابة'),
            onSubmitted: (_) => check(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: answered ? null : check,
            child: const Text('تحقق من الإجابة'),
          ),
          Center(
            child: Text(message,
                style: const TextStyle(fontSize: 20)),
          ),
          OutlinedButton(
            onPressed: next,
            child: const Text('سؤال جديد'),
          ),
          Center(child: Text('نقاط هذه الجولة: $score')),
        ],
      );

  @override
  void dispose() {
    answer.dispose();
    super.dispose();
  }
}

// ================= مشهد الحيوانات ثلاثي الأبعاد =================

class PopUpAnimal extends StatefulWidget {
  final String emoji;
  final String name;
  final Color color;

  const PopUpAnimal({
    super.key,
    required this.emoji,
    required this.name,
    required this.color,
  });

  @override
  State<PopUpAnimal> createState() => _PopUpAnimalState();
}

class _PopUpAnimalState extends State<PopUpAnimal>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> scale;
  late Animation<double> rotation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    scale = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );

    rotation = Tween<double>(begin: -0.18, end: 0).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Container(
        height: 145,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.color, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(0.6),
              blurRadius: 9,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 12,
              child: Container(
                width: 90,
                height: 17,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateX(-0.12)
                ..rotateZ(rotation.value)
                ..scale(scale.value),
              child: Text(
                widget.emoji,
                style: const TextStyle(
                  fontSize: 83,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 9,
                      offset: Offset(5, 8),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              child: Text(
                widget.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= الحيوانات =================

class AnimalsPage extends StatelessWidget {
  const AnimalsPage({super.key});

  Widget _animalGrid(bool english) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: animals.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final x = animals[i];
        final colors = [
          const Color(0xFFFFE3B5),
          const Color(0xFFD6F1FF),
          const Color(0xFFE8D8FF),
          const Color(0xFFD8F5DC),
        ];

        return Card(
          elevation: 5,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              children: [
                Expanded(
                  child: PopUpAnimal(
                    emoji: x[2],
                    name: english ? x[1] : x[0],
                    color: colors[i % colors.length],
                  ),
                ),
                const SizedBox(height: 6),
                if (english)
                  Text(
                    x[3],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 11),
                  ),
                const SizedBox(height: 5),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: () => english
                        ? speech.sayAnimalEnglish(x[1], x[3])
                        : speech.sayAnimalArabic(x[0]),
                    icon: const Icon(Icons.volume_up, size: 17),
                    label: Text(english ? 'Listen' : 'استمع'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const Material(
              color: Colors.white,
              child: TabBar(
                tabs: [
                  Tab(text: 'الحيوانات بالعربية'),
                  Tab(text: 'Animals in English'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _animalGrid(false),
                  _animalGrid(true),
                ],
              ),
            ),
          ],
        ),
      );
}

// ================= الألوان والأشكال والفواكه =================

class SkillsPage extends StatelessWidget {
  final VoidCallback onCorrect;
  const SkillsPage({super.key, required this.onCorrect});

  static const items = [
    ['🔴', 'الأحمر', 'Red'],
    ['🟡', 'الأصفر', 'Yellow'],
    ['🔵', 'الأزرق', 'Blue'],
    ['🟢', 'الأخضر', 'Green'],
    ['⚪', 'الدائرة', 'Circle'],
    ['🟦', 'المربع', 'Square'],
    ['🔺', 'المثلث', 'Triangle'],
    ['⭐', 'النجمة', 'Star'],
    ['🍎', 'التفاح', 'Apple'],
    ['🍌', 'الموز', 'Banana'],
    ['🍊', 'البرتقال', 'Orange'],
    ['🍇', 'العنب', 'Grapes'],
    ['🥕', 'الجزر', 'Carrot'],
    ['🥒', 'الخيار', 'Cucumber'],
    ['🍅', 'الطماطم', 'Tomato'],
    ['🥬', 'الخس', 'Lettuce'],
    ['📅', 'أيام الأسبوع', 'Days of the week'],
  ];

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (_, i) {
          final x = items[i];
          return _LearnCard(
            emoji: x[0],
            title: x[1],
            subtitle: x[2],
            onTap: () async {
              await speech.say(x[1]);
              await speech.pause();
              await speech.sayEnglish(x[2]);
            },
          );
        },
      );
}

// ================= القيم والمهارات الحياتية =================

class ValuesPage extends StatelessWidget {
  const ValuesPage({super.key});

  static const lessons = [
    ['🧼', 'غسل اليدين', 'نغسل أيدينا بالماء والصابون قبل الطعام وبعد اللعب.'],
    ['🪥', 'تنظيف الأسنان', 'ننظف أسناننا صباحاً ومساءً.'],
    ['🚦', 'السلامة المرورية', 'نتوقف عند الإشارة الحمراء ونعبر مع شخص بالغ.'],
    ['🤝', 'احترام الآخرين', 'نستمع إلى الآخرين ونستخدم كلمات من فضلك وشكراً.'],
    ['🥗', 'الغذاء الصحي', 'نأكل الفواكه والخضر ونشرب الماء.'],
    ['🧸', 'ترتيب الألعاب', 'نعيد ألعابنا إلى مكانها بعد الانتهاء.'],
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(12),
        children: lessons.map((x) => Card(
          child: ListTile(
            leading: Text(x[0],
                style: const TextStyle(fontSize: 34)),
            title: Text(x[1]),
            subtitle: Text(x[2]),
            onTap: () => speech.say('${x[1]}. ${x[2]}'),
          ),
        )).toList(),
      );
}

// ================= القصص المصورة ثلاثية الأبعاد =================

class _Story {
  final String emoji;
  final String title;
  final String text;
  final List<String> scene;

  const _Story(this.emoji, this.title, this.text, this.scene);
}

class StoriesPage extends StatelessWidget {
  const StoriesPage({super.key});

  static const stories = [
    _Story(
      '🐜',
      'النملة المجتهدة',
      'كانت نملة صغيرة تجمع الطعام. ساعدت صديقاتها، فامتلأ البيت بالطعام. نتعلم التعاون والاجتهاد.',
      ['🌳', '🐜', '🌼', '🏡'],
    ),
    _Story(
      '🐢',
      'السلحفاة والصبر',
      'سارت السلحفاة بهدوء ولم تستسلم. وصلت إلى هدفها لأنها واصلت المحاولة.',
      ['🌴', '🐢', '🏁', '☀️'],
    ),
    _Story(
      '🌱',
      'البذرة الصغيرة',
      'زرع طفل بذرة وسقاها كل يوم. كبرت البذرة وأصبحت نبتة جميلة.',
      ['👦', '🌱', '🌻', '🌳'],
    ),
    _Story(
      '🤗',
      'الكلمة الطيبة',
      'قالت مريم لصديقتها: من فضلك وشكراً. فرحت الصديقة وأصبحتا سعيدتين.',
      ['👧', '💬', '👧', '❤️'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            '🌟 افتح قصة جديدة واكتشف عالم الحكايات!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...stories.map(
          (story) => _StoryBookCard(story: story),
        ),
      ],
    );
  }
}

class _StoryBookCard extends StatelessWidget {
  final _Story story;
  const _StoryBookCard({required this.story});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 7,
      margin: const EdgeInsets.symmetric(vertical: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 650),
              pageBuilder: (_, animation, secondaryAnimation) =>
                  StoryDetailPage(story: story),
              transitionsBuilder: (_, animation, secondaryAnimation, child) {
                final rotation = Tween<double>(
                  begin: pi / 2,
                  end: 0,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ));

                return AnimatedBuilder(
                  animation: rotation,
                  child: child,
                  builder: (_, child) => Transform(
                    alignment: Alignment.centerLeft,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0015)
                      ..rotateY(rotation.value),
                    child: child,
                  ),
                );
              },
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                child: _PopUpScene(scene: story.scene, compact: true),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    Text(story.emoji,
                        style: const TextStyle(fontSize: 34)),
                    Text(
                      story.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'اضغط لفتح القصة 📖',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.deepPurple),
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
}

class _PopUpScene extends StatefulWidget {
  final List<String> scene;
  final bool compact;

  const _PopUpScene({
    required this.scene,
    this.compact = false,
  });

  @override
  State<_PopUpScene> createState() => _PopUpSceneState();
}

class _PopUpSceneState extends State<_PopUpScene>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> pop;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    pop = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pop,
      builder: (_, __) => Container(
        height: widget.compact ? 125 : 250,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFB9E8FF), Color(0xFFFFF0BD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 8,
              left: 5,
              right: 5,
              child: Container(
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF8CCB73),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            if (widget.scene.isNotEmpty)
              Positioned(
                bottom: 23,
                left: 8,
                child: Transform.scale(
                  scale: pop.value,
                  child: Text(
                    widget.scene[0],
                    style: TextStyle(
                      fontSize: widget.compact ? 29 : 48,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 7,
                          offset: Offset(4, 5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.scene.length > 1)
              Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateX(-0.18)
                  ..scale(pop.value),
                child: Text(
                  widget.scene[1],
                  style: TextStyle(
                    fontSize: widget.compact ? 45 : 85,
                    shadows: const [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(5, 7),
                      ),
                    ],
                  ),
                ),
              ),
            if (widget.scene.length > 2)
              Positioned(
                top: 12,
                right: 12,
                child: Transform.scale(
                  scale: pop.value,
                  child: Text(
                    widget.scene[2],
                    style: TextStyle(
                      fontSize: widget.compact ? 27 : 48,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 7,
                          offset: Offset(4, 5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.scene.length > 3)
              Positioned(
                top: 15,
                left: 12,
                child: Transform.scale(
                  scale: pop.value,
                  child: Text(
                    widget.scene[3],
                    style: TextStyle(
                      fontSize: widget.compact ? 25 : 45,
                      shadows: const [
                        Shadow(
                          color: Colors.black26,
                          blurRadius: 7,
                          offset: Offset(4, 5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StoryDetailPage extends StatelessWidget {
  final _Story story;
  const StoryDetailPage({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(story.title),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF2D8), Color(0xFFDDF2FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(15),
          children: [
            _PopUpScene(scene: story.scene),
            const SizedBox(height: 18),
            Text(
              story.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Color(0xFF6A3B91),
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                story.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  height: 1.8,
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => speech.say(story.text),
              icon: const Icon(Icons.volume_up),
              label: const Text('استمع إلى القصة'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('العودة إلى القصص'),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= لعبة الذاكرة =================

class MemoryPage extends StatefulWidget {
  final VoidCallback onCorrect;
  const MemoryPage({super.key, required this.onCorrect});

  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  final icons = ['🐶', '🐱', '🦁', '🐸', '🐼', '🐵'];

  late List<String> cards;
  int? first;
  int? second;
  final Set<int> matched = {};
  bool locked = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    cards = [...icons, ...icons]..shuffle();
    first = null;
    second = null;
    matched.clear();
    locked = false;
  }

  Future<void> _tap(int i) async {
    if (locked || matched.contains(i) || first == i) return;

    setState(() {
      if (first == null) {
        first = i;
      } else {
        second = i;
      }
    });

    if (first != null && second != null) {
      locked = true;

      if (cards[first!] == cards[second!]) {
        await Future.delayed(const Duration(milliseconds: 350));
        if (!mounted) return;

        setState(() {
          matched.add(first!);
          matched.add(second!);
          first = null;
          second = null;
          locked = false;
        });

        widget.onCorrect();
        await speech.sayPraise();

        if (matched.length == cards.length && mounted) {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('🏆 أحسنت!'),
              content:
                  const Text('لقد أكملت لعبة الذاكرة! أنت بطل!'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('رائع!'),
                ),
              ],
            ),
          );
        }
      } else {
        await Future.delayed(const Duration(milliseconds: 900));
        if (!mounted) return;

        setState(() {
          first = null;
          second = null;
          locked = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'اكشف البطاقات واعثر على الصور المتشابهة! ${matched.length ~/ 2} من 6',
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: cards.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (_, i) {
                final shown =
                    matched.contains(i) || first == i || second == i;
                return Card(
                  color: shown
                      ? Colors.lightBlue.shade50
                      : Colors.indigo.shade100,
                  child: InkWell(
                    onTap: () => _tap(i),
                    child: Center(
                      child: Text(
                        shown ? cards[i] : '❔',
                        style: const TextStyle(fontSize: 42),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          FilledButton.icon(
            onPressed: () => setState(_reset),
            icon: const Icon(Icons.refresh),
            label: const Text('لعبة جديدة'),
          ),
          const SizedBox(height: 12),
        ],
      );
}

// ================= لوحة الإنجازات =================

class ProgressPage extends StatelessWidget {
  final int stars, completed;
  final String name;

  const ProgressPage({
    super.key,
    required this.stars,
    required this.completed,
    required this.name,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Card(
          margin: const EdgeInsets.all(22),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆',
                    style: TextStyle(fontSize: 72)),
                Text(
                  name.isEmpty ? 'إنجازاتي' : 'إنجازات $name',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '⭐ $stars نجمة',
                  style: const TextStyle(fontSize: 25),
                ),
                Text(
                  '📚 $completed إجابة صحيحة',
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 12),
                const Text(
                  'واصل التعلم كل يوم! أنت تستطيع أن تصبح نجماً! 🌟',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
}

// ================= البطاقة التعليمية =================

class _LearnCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final VoidCallback onTap;

  const _LearnCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji,
                    style: const TextStyle(fontSize: 46)),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const Icon(Icons.volume_up, size: 18),
              ],
            ),
          ),
        ),
      );
}
