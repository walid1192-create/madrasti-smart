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
  int? lastPraise;
  int? lastTry;

  final praise = [
    'واااو! أحسنت يا بطل!',
    'رائع جداً! أنا فخورة بك!',
    'يا سلام! إجابة ممتازة!',
    'برافو! أنت نجم!',
    'مذهل! استمر يا صديقي!',
    'أحسنت! أنت بطل اليوم!',
    'عبقري صغير! أحسنت!',
  ];

  final tryAgain = [
    'لا بأس يا بطل، حاول مرة أخرى!',
    'اقتربت! أنت تستطيع!',
    'هيا نفكر معاً!',
    'محاولة جميلة! جرب مرة أخرى!',
    'أنا أثق بك! حاول من جديد!',
  ];

  Future<void> say(
    String text, {
    String language = 'ar',
  }) async {
    if (!enabled || text.trim().isEmpty) return;

    try {
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.36);
      await tts.setPitch(1.12);
      await tts.setVolume(1.0);
      await tts.awaitSpeakCompletion(true);
      await tts.speak(text);
    } catch (_) {}
  }

  Future<void> sayEnglish(String text) =>
      say(text, language: 'en-US');

  Future<void> pause() =>
      Future.delayed(const Duration(milliseconds: 450));

  Future<void> sayPraise() async {
    int i;
    do {
      i = random.nextInt(praise.length);
    } while (i == lastPraise && praise.length > 1);
    lastPraise = i;
    await say(praise[i]);
  }

  Future<void> sayTryAgain() async {
    int i;
    do {
      i = random.nextInt(tryAgain.length);
    } while (i == lastTry && tryAgain.length > 1);
    lastTry = i;
    await say(tryAgain[i]);
  }

  Future<void> sayAnimalArabic(String name) async {
    await say(name);
  }

  Future<void> sayAnimalEnglish(
    String name,
    String sentence,
  ) async {
    await sayEnglish(name);
    await pause();
    await sayEnglish(sentence);
  }

  Future<void> sayLetter(
    String letter,
    String word,
    String language,
  ) async {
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
        scaffoldBackgroundColor: const Color(0xFFF3F7FF),
      ),
      home: const HomePage(),
    );
  }
}

// ================= الصفحة الرئيسية =================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String childName = '';
  int age = 6, stars = 0, completed = 0;
  bool sound = true, loading = true;

  @override
  void initState() {
    super.initState();
    _load();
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
                  if (v != null) {
                    refresh(() => chosenAge = v);
                  }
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
      MaterialPageRoute(
        builder: (_) => LessonShell(title: title, child: page),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <_Tile>[
      _Tile('الحروف واللغات', '🔤', const Color(0xFFE3F2FD),
          () => _open('الحروف واللغات', const LettersPage())),
      _Tile('الأرقام من 0 إلى 100', '🔢', const Color(0xFFFFF3E0),
          () => _open('الأرقام', const NumbersPage())),
      _Tile('الحساب والألعاب', '➕', const Color(0xFFE8F5E9),
          () => _open('الحساب', MathPage(onCorrect: _reward))),
      _Tile('عالم الحيوانات', '🐾', const Color(0xFFF3E5F5),
          () => _open('الحيوانات', const AnimalsPage())),
      _Tile('الألوان والأشكال والفواكه', '🎨', const Color(0xFFFFEBEE),
          () => _open('الألوان والأشكال', SkillsPage(onCorrect: _reward))),
      _Tile('النظافة والسلامة والآداب', '🧼', const Color(0xFFE0F7FA),
          () => _open('حياتي الجميلة', const ValuesPage())),
      _Tile('قصص مصورة', '📖', const Color(0xFFFFF8E1),
          () => _open('قصص صغيرة', const StoriesPage())),
      _Tile('الذاكرة والتركيز', '🧠', const Color(0xFFEDE7F6),
          () => _open('لعبة الذاكرة', MemoryPage(onCorrect: _reward))),
      _Tile('إنجازاتي ومتابعة الأولياء', '🏆', const Color(0xFFE8EAF6),
          () => _open('لوحة الإنجازات', ProgressPage(
                stars: stars,
                completed: completed,
                name: childName,
              ))),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎓 مدرستي الذكية'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _profile(),
            icon: const Icon(Icons.account_circle),
          ),
          IconButton(
            onPressed: _toggleSound,
            icon: Icon(sound ? Icons.volume_up : Icons.volume_off),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFB3E5FC),
                        Color(0xFFFFE0B2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Text('🌈 📚 ✏️ ⭐',
                          style: TextStyle(fontSize: 32)),
                      Text(
                        childName.isEmpty
                            ? 'مرحباً بك في مدرستي الذكية!'
                            : 'مرحباً يا $childName! هيا نتعلم ونلعب!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('العمر: $age سنوات     ⭐ $stars نجمة'),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: tiles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.13,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (_, i) => Card(
                      color: tiles[i].color,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: tiles[i].action,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(tiles[i].emoji,
                                  style: const TextStyle(fontSize: 42)),
                              const SizedBox(height: 8),
                              Text(
                                tiles[i].title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _exit,
        icon: const Icon(Icons.exit_to_app),
        label: const Text('خروج'),
        backgroundColor: const Color(0xFFFFCDD2),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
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
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌟🎉👏', style: TextStyle(fontSize: 45)),
            const SizedBox(height: 12),
            Text(
              streak >= 3 ? 'ثلاث إجابات رائعة! أنت بطل!' : 'إجابة صحيحة! أحسنت!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('⭐ ⭐ ⭐', style: TextStyle(fontSize: 28)),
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
            decoration: const InputDecoration(labelText: 'اكتب الإجابة'),
            onSubmitted: (_) => check(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: answered ? null : check,
            child: const Text('تحقق من الإجابة'),
          ),
          Center(
            child: Text(message, style: const TextStyle(fontSize: 20)),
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

// ================= الحيوانات =================

class AnimalsPage extends StatelessWidget {
  const AnimalsPage({super.key});

  Widget _animalGrid(BuildContext context, bool english) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: animals.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.95,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final x = animals[i];
        return Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(x[2], style: const TextStyle(fontSize: 44)),
                const SizedBox(height: 6),
                Text(
                  english ? x[1] : x[0],
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (english)
                  Text(
                    x[3],
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 12),
                  ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => english
                      ? speech.sayAnimalEnglish(x[1], x[3])
                      : speech.sayAnimalArabic(x[0]),
                  icon: const Icon(Icons.volume_up),
                  label: Text(english ? 'Listen' : 'استمع'),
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
                  _animalGrid(context, false),
                  _animalGrid(context, true),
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
            leading: Text(x[0], style: const TextStyle(fontSize: 34)),
            title: Text(x[1]),
            subtitle: Text(x[2]),
            onTap: () => speech.say('${x[1]}. ${x[2]}'),
          ),
        )).toList(),
      );
}

// ================= القصص =================

class StoriesPage extends StatelessWidget {
  const StoriesPage({super.key});

  static const stories = [
    ['🐜', 'النملة المجتهدة', 'كانت نملة صغيرة تجمع الطعام. ساعدت صديقاتها، فامتلأ البيت بالطعام. نتعلم التعاون والاجتهاد.'],
    ['🐢', 'السلحفاة والصبر', 'سارت السلحفاة بهدوء ولم تستسلم. وصلت إلى هدفها لأنها واصلت المحاولة.'],
    ['🌱', 'البذرة الصغيرة', 'زرع طفل بذرة وسقاها كل يوم. كبرت البذرة وأصبحت نبتة جميلة.'],
    ['🤗', 'الكلمة الطيبة', 'قالت مريم لصديقتها: من فضلك وشكراً. فرحت الصديقة وأصبحتا سعيدتين.'],
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(12),
        children: stories.map((s) => Card(
          child: ListTile(
            leading: Text(s[0], style: const TextStyle(fontSize: 36)),
            title: Text(s[1]),
            subtitle: Text(s[2]),
            trailing: const Icon(Icons.volume_up),
            onTap: () => speech.say('${s[1]}. ${s[2]}'),
          ),
        )).toList(),
      );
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
              content: const Text('لقد أكملت لعبة الذاكرة! أنت بطل!'),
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
                const Text('🏆', style: TextStyle(fontSize: 72)),
                Text(
                  name.isEmpty ? 'إنجازاتي' : 'إنجازات $name',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text('⭐ $stars نجمة',
                    style: const TextStyle(fontSize: 25)),
                Text('📚 $completed إجابة صحيحة',
                    style: const TextStyle(fontSize: 20)),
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
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 46)),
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
