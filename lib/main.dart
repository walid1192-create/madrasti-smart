
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

final SpeechTeacher speechTeacher = SpeechTeacher();

class SpeechTeacher {
  final FlutterTts _tts = FlutterTts();
  bool enabled = true;
  bool _ready = false;

  Future<void> init() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.38);
      await _tts.setPitch(1.18);
      await _tts.setVolume(1.0);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  Future<void> say(String text, {required bool english}) async {
    if (!enabled || text.trim().isEmpty) return;
    try {
      if (!_ready) await init();
      await _tts.stop();
      await _tts.setLanguage(english ? 'en-US' : 'ar');
      await _tts.setSpeechRate(0.38);
      await _tts.setPitch(1.18);
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() => _tts.stop();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  speechTeacher.init();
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
          seedColor: const Color(0xFF2878C8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F8FC),
      ),
      home: const MainPage(),
    );
  }
}

class ChildProfile {
  final String name;
  final int age;

  const ChildProfile({required this.name, required this.age});
}

class ProfileStorage {
  static Future<ChildProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('child_name');
    final age = prefs.getInt('child_age');

    if (name == null || age == null || name.isEmpty) return null;

    return ChildProfile(name: name, age: age);
  }

  static Future<void> save(ChildProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('child_name', profile.name);
    await prefs.setInt('child_age', profile.age);
  }
}

class LetterItem {
  final String ar, en, wordAr, wordEn, picture;

  const LetterItem(
    this.ar,
    this.en,
    this.wordAr,
    this.wordEn,
    this.picture,
  );
}

const List<LetterItem> letters = [
  LetterItem('أ', 'A', 'أسد', 'Lion', '🦁'),
  LetterItem('ب', 'B', 'بطة', 'Duck', '🦆'),
  LetterItem('ت', 'T', 'تفاحة', 'Apple', '🍎'),
  LetterItem('ث', 'Th', 'ثعلب', 'Fox', '🦊'),
  LetterItem('ج', 'J', 'جمل', 'Camel', '🐪'),
  LetterItem('ح', 'H', 'حصان', 'Horse', '🐎'),
  LetterItem('خ', 'Kh', 'خروف', 'Sheep', '🐑'),
  LetterItem('د', 'D', 'دب', 'Bear', '🐻'),
  LetterItem('ذ', 'Dh', 'ذرة', 'Corn', '🌽'),
  LetterItem('ر', 'R', 'رمان', 'Pomegranate', '🍎'),
  LetterItem('ز', 'Z', 'زهرة', 'Flower', '🌼'),
  LetterItem('س', 'S', 'سمكة', 'Fish', '🐟'),
  LetterItem('ش', 'Sh', 'شمس', 'Sun', '☀️'),
  LetterItem('ص', 'S', 'صقر', 'Falcon', '🦅'),
  LetterItem('ض', 'D', 'ضفدع', 'Frog', '🐸'),
  LetterItem('ط', 'T', 'طائرة', 'Airplane', '✈️'),
  LetterItem('ظ', 'Z', 'ظبي', 'Gazelle', '🦌'),
  LetterItem('ع', 'A', 'عنب', 'Grapes', '🍇'),
  LetterItem('غ', 'Gh', 'غزال', 'Gazelle', '🦌'),
  LetterItem('ف', 'F', 'فراشة', 'Butterfly', '🦋'),
  LetterItem('ق', 'Q', 'قمر', 'Moon', '🌙'),
  LetterItem('ك', 'K', 'كتاب', 'Book', '📘'),
  LetterItem('ل', 'L', 'ليمون', 'Lemon', '🍋'),
  LetterItem('م', 'M', 'موز', 'Banana', '🍌'),
  LetterItem('ن', 'N', 'نحلة', 'Bee', '🐝'),
  LetterItem('ه', 'H', 'هلال', 'Crescent', '🌙'),
  LetterItem('و', 'W', 'وردة', 'Rose', '🌹'),
  LetterItem('ي', 'Y', 'يد', 'Hand', '✋'),
];

class AnimalItem {
  final String ar, en, emoji, group, exampleEn;

  const AnimalItem(
    this.ar,
    this.en,
    this.emoji,
    this.group,
    this.exampleEn,
  );
}

const List<AnimalItem> animals = [
  AnimalItem('الأسد', 'Lion', '🦁', 'ثدييات', 'A lion is a wild mammal.'),
  AnimalItem('الفيل', 'Elephant', '🐘', 'ثدييات', 'An elephant is a large mammal.'),
  AnimalItem('الزرافة', 'Giraffe', '🦒', 'ثدييات', 'A giraffe has a long neck.'),
  AnimalItem('القرد', 'Monkey', '🐒', 'ثدييات', 'A monkey can climb trees.'),
  AnimalItem('الحصان', 'Horse', '🐎', 'ثدييات', 'A horse can run fast.'),
  AnimalItem('البقرة', 'Cow', '🐄', 'ثدييات', 'A cow gives us milk.'),
  AnimalItem('الخروف', 'Sheep', '🐑', 'ثدييات', 'A sheep has wool.'),
  AnimalItem('الأرنب', 'Rabbit', '🐇', 'ثدييات', 'A rabbit has long ears.'),
  AnimalItem('الدب', 'Bear', '🐻', 'ثدييات', 'A bear is a strong mammal.'),
  AnimalItem('الثعلب', 'Fox', '🦊', 'ثدييات', 'A fox has a bushy tail.'),
  AnimalItem('الدلفين', 'Dolphin', '🐬', 'مائية', 'A dolphin lives in the sea.'),
  AnimalItem('الحوت', 'Whale', '🐳', 'مائية', 'A whale is a large sea mammal.'),
  AnimalItem('القرش', 'Shark', '🦈', 'مائية', 'A shark is a fish.'),
  AnimalItem('الأخطبوط', 'Octopus', '🐙', 'مائية', 'An octopus has eight arms.'),
  AnimalItem('السمكة', 'Fish', '🐠', 'مائية', 'A fish breathes through gills.'),
  AnimalItem('السلحفاة', 'Turtle', '🐢', 'زواحف', 'A turtle has a hard shell.'),
  AnimalItem('التمساح', 'Crocodile', '🐊', 'زواحف', 'A crocodile lives near water.'),
  AnimalItem('الثعبان', 'Snake', '🐍', 'زواحف', 'A snake has no legs.'),
  AnimalItem('السحلية', 'Lizard', '🦎', 'زواحف', 'A lizard is a reptile.'),
  AnimalItem('النسر', 'Eagle', '🦅', 'طيور', 'An eagle is a bird of prey.'),
  AnimalItem('الببغاء', 'Parrot', '🦜', 'طيور', 'A parrot can imitate sounds.'),
  AnimalItem('البطريق', 'Penguin', '🐧', 'طيور', 'A penguin is a bird that cannot fly.'),
  AnimalItem('البطة', 'Duck', '🦆', 'طيور', 'A duck can swim.'),
  AnimalItem('البومة', 'Owl', '🦉', 'طيور', 'An owl can see well at night.'),
  AnimalItem('الفراشة', 'Butterfly', '🦋', 'حشرات', 'A butterfly has colorful wings.'),
  AnimalItem('النحلة', 'Bee', '🐝', 'حشرات', 'A bee makes honey.'),
  AnimalItem('النملة', 'Ant', '🐜', 'حشرات', 'An ant is a small insect.'),
  AnimalItem('الدعسوقة', 'Ladybug', '🐞', 'حشرات', 'A ladybug often has black spots.'),
];

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int page = 0;
  bool english = false;
  ChildProfile? profile;
  bool loadingProfile = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startApplication();
    });
  }

  Future<void> startApplication() async {
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const WelcomeDialog(),
    );

    if (!mounted) return;

    final savedProfile = await ProfileStorage.load();

    if (!mounted) return;

    if (savedProfile == null) {
      await editProfile(firstTime: true);
    } else {
      setState(() {
        profile = savedProfile;
        loadingProfile = false;
      });
      speechTeacher.say(
        'أهلاً بك يا ${savedProfile.name}! سعيدون بعودتك إلى مدرستي الذكية!',
        english: false,
      );
    }
  }

  Future<void> editProfile({bool firstTime = false}) async {
    final result = await showDialog<ChildProfile>(
      context: context,
      barrierDismissible: !firstTime,
      builder: (_) => ProfileDialog(
        initialProfile: profile,
        firstTime: firstTime,
      ),
    );

    if (result != null) {
      await ProfileStorage.save(result);
      if (!mounted) return;

      setState(() {
        profile = result;
        loadingProfile = false;
      });

      speechTeacher.say(
        'أهلاً يا ${result.name}! هيا نبدأ التعلم والمرح!',
        english: false,
      );
    } else if (firstTime && mounted) {
      // لا نسمح بتجاوز إدخال البيانات في أول تشغيل.
      await editProfile(firstTime: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      LettersPage(english: english),
      NumbersPage(english: english),
      ArithmeticPage(english: english),
      AnimalsPage(english: english),
      LifeSkillsPage(english: english),
    ];

    return Directionality(
      textDirection: english ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            english ? 'Smart School' : '🎓 مدرستي الذكية',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: english ? 'My profile' : 'ملفي الشخصي',
              onPressed: () => editProfile(),
              icon: const Icon(Icons.account_circle),
            ),
            IconButton(
              tooltip: english ? 'Sound on/off' : 'تشغيل أو إيقاف الصوت',
              onPressed: () {
                setState(() {
                  speechTeacher.enabled = !speechTeacher.enabled;
                  if (!speechTeacher.enabled) speechTeacher.stop();
                });
              },
              icon: Icon(
                speechTeacher.enabled ? Icons.volume_up : Icons.volume_off,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => english = !english),
              child: Text(english ? 'العربية' : 'English'),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFDDF2FF), Color(0xFFFFF0CF)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    loadingProfile
                        ? (english ? 'Welcome!' : 'مرحباً بك!')
                        : english
                            ? 'Welcome, ${profile!.name}! Let’s learn and have fun! 🌟'
                            : 'مرحباً يا ${profile!.name}! هيا نتعلم ونمرح! 🌟',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (profile != null)
                    Text(
                      english
                          ? 'Age: ${profile!.age}'
                          : 'العمر: ${profile!.age} سنوات',
                      style: const TextStyle(fontSize: 13),
                    ),
                ],
              ),
            ),
            Expanded(child: pages[page]),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: page,
          onDestinationSelected: (value) => setState(() => page = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.menu_book),
              label: english ? 'Letters' : 'الحروف',
            ),
            NavigationDestination(
              icon: const Icon(Icons.numbers),
              label: english ? 'Numbers' : 'الأرقام',
            ),
            NavigationDestination(
              icon: const Icon(Icons.calculate),
              label: english ? 'Math' : 'الحساب',
            ),
            NavigationDestination(
              icon: const Icon(Icons.pets),
              label: english ? 'Animals' : 'الحيوانات',
            ),
            NavigationDestination(
              icon: const Icon(Icons.lightbulb),
              label: english ? 'Life' : 'مهارات',
            ),
          ],
        ),
      ),
    );
  }
}

class WelcomeDialog extends StatefulWidget {
  const WelcomeDialog({super.key});

  @override
  State<WelcomeDialog> createState() => _WelcomeDialogState();
}

class _WelcomeDialogState extends State<WelcomeDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      speechTeacher.say(
        'مرحباً يا أصدقائي! أهلاً بكم في مدرستي الذكية! هيا نتعلم ونمرح معاً!',
        english: false,
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE2F4FF), Colors.white],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -8 * sin(controller.value * pi)),
                  child: child,
                );
              },
              child: const Text(
                '🎈 🌟 🎒',
                style: TextStyle(fontSize: 42),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'مرحباً بك في',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const Text(
              'مدرستي الذكية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2878C8),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '📚 🧸 🧒 🌈',
              style: TextStyle(fontSize: 38),
            ),
            const SizedBox(height: 12),
            const Text(
              'هيا نتعلم ونلعب ونكتشف أشياء جديدة!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  speechTeacher.stop();
                  speechTeacher.say(
                    'هيا بنا! ستكون رحلة رائعة!',
                    english: false,
                  );
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.rocket_launch),
                label: const Text(
                  'هيا نبدأ!',
                  style: TextStyle(fontSize: 20),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(14),
                  backgroundColor: const Color(0xFF2878C8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDialog extends StatefulWidget {
  final ChildProfile? initialProfile;
  final bool firstTime;

  const ProfileDialog({
    super.key,
    this.initialProfile,
    this.firstTime = false,
  });

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late int age;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: widget.initialProfile?.name ?? '',
    );
    age = widget.initialProfile?.age ?? 6;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void saveProfile() {
    if (!formKey.currentState!.validate()) return;

    final name = nameController.text.trim();

    Navigator.pop(
      context,
      ChildProfile(name: name, age: age),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('👋 🌈 🧒', style: TextStyle(fontSize: 42)),
              const SizedBox(height: 10),
              Text(
                widget.firstTime ? 'لنتعرف عليك!' : 'تعديل الملف الشخصي',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF16845B),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'ما اسم بطلنا الصغير؟',
                style: TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: nameController,
                textAlign: TextAlign.center,
                maxLength: 30,
                decoration: InputDecoration(
                  hintText: 'اكتب اسمك هنا',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك اكتب الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'كم عمرك؟',
                style: TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: age,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.cake),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: List.generate(8, (index) => index + 5)
                    .map(
                      (number) => DropdownMenuItem(
                        value: number,
                        child: Text('$number سنوات'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => age = value);
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: saveProfile,
                  icon: const Icon(Icons.check_circle),
                  label: const Text(
                    'ابدأ رحلتك التعليمية ⭐',
                    style: TextStyle(fontSize: 17),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF16845B),
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
              if (!widget.firstTime)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
              const SizedBox(height: 6),
              const Text(
                'تُحفظ هذه المعلومات على هذا الهاتف فقط.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LettersPage extends StatelessWidget {
  final bool english;

  const LettersPage({super.key, required this.english});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: letters.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.08,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final item = letters[index];
        return AnimatedPictureCard(
          picture: item.picture,
          title: '${item.ar}  •  ${item.en}',
          subtitle: english ? item.wordEn : item.wordAr,
          color: Colors.primaries[index % Colors.primaries.length].shade50,
          onTap: () {
            speechTeacher.say(
              english
                  ? '${item.en}. ${item.wordEn}'
                  : '${item.ar}. ${item.wordAr}',
              english: english,
            );
          },
        );
      },
    );
  }
}

class NumbersPage extends StatelessWidget {
  final bool english;

  const NumbersPage({super.key, required this.english});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            english ? 'Numbers from 0 to 100' : 'الأرقام من 0 إلى 100',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: 101,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              childAspectRatio: 1.25,
              crossAxisSpacing: 7,
              mainAxisSpacing: 7,
            ),
            itemBuilder: (context, index) {
              return Card(
                color: index.isEven ? Colors.blue.shade50 : Colors.orange.shade50,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => speechTeacher.say('$index', english: english),
                  child: Center(
                    child: Text(
                      '$index',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ArithmeticPage extends StatefulWidget {
  final bool english;

  const ArithmeticPage({super.key, required this.english});

  @override
  State<ArithmeticPage> createState() => _ArithmeticPageState();
}

class _ArithmeticPageState extends State<ArithmeticPage> {
  final Random random = Random();
  String operation = '+';
  late int a;
  late int b;
  final TextEditingController answerController = TextEditingController();
  String feedback = '';

  @override
  void initState() {
    super.initState();
    generateQuestion();
  }

  int get result {
    switch (operation) {
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return a ~/ b;
      default:
        return a + b;
    }
  }

  void generateQuestion() {
    if (operation == '÷') {
      b = random.nextInt(9) + 1;
      a = b * (random.nextInt(10) + 1);
    } else if (operation == '-') {
      a = random.nextInt(20) + 1;
      b = random.nextInt(a + 1);
    } else if (operation == '×') {
      a = random.nextInt(10) + 1;
      b = random.nextInt(10) + 1;
    } else {
      a = random.nextInt(50);
      b = random.nextInt(51);
    }
  }

  void newQuestion() {
    setState(() {
      generateQuestion();
      answerController.clear();
      feedback = '';
    });
  }

  void checkAnswer() {
    final entered = int.tryParse(answerController.text.trim());
    final correct = entered == result;

    const arabicPraise = [
      'أحسنت يا بطل! إجابة رائعة!',
      'واو! ممتاز! أنت ذكي!',
      'برافو! استمر يا بطل!',
      'رائع جداً! أنا فخور بك!',
      'يا سلام! إجابة صحيحة!',
    ];

    const englishPraise = [
      'Wow! Excellent! Great job!',
      'Well done, little star!',
      'Amazing! You are so clever!',
      'Fantastic! Keep it up!',
      'Brilliant! You did it!',
    ];

    setState(() {
      feedback = correct
          ? (widget.english
              ? 'Correct! Well done! ⭐🎉'
              : 'إجابة صحيحة! أحسنت! ⭐🎉')
          : (widget.english
              ? 'Try again! You can do it! 💪'
              : 'حاول مرة أخرى! أنت تستطيع! 💪');
    });

    final praise = widget.english
        ? englishPraise[random.nextInt(englishPraise.length)]
        : arabicPraise[random.nextInt(arabicPraise.length)];

    speechTeacher.say(
      correct
          ? praise
          : (widget.english
              ? 'Try again. You can do it!'
              : 'لا بأس! حاول مرة أخرى، أنت تستطيع!'),
      english: widget.english,
    );
  }

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.english
        ? {
            '+': 'Addition',
            '-': 'Subtraction',
            '×': 'Multiplication',
            '÷': 'Division',
          }
        : {
            '+': 'الجمع',
            '-': 'الطرح',
            '×': 'الضرب',
            '÷': 'القسمة',
          };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          widget.english ? 'Choose an operation' : 'اختر العملية الحسابية',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: labels.entries.map((entry) {
            return ChoiceChip(
              label: Text('${entry.key}  ${entry.value}'),
              selected: operation == entry.key,
              onSelected: (_) {
                setState(() => operation = entry.key);
                newQuestion();
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Text(
                  '$a  $operation  $b  =  ?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: answerController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: widget.english ? 'Your answer' : 'اكتب الإجابة',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: checkAnswer,
                    child: Text(
                      widget.english ? 'Check answer' : 'تحقق من الإجابة',
                    ),
                  ),
                ),
                if (feedback.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      feedback,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: newQuestion,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    widget.english ? 'New question' : 'تمرين جديد',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.english
              ? 'Division questions have whole-number answers.'
              : 'في تمارين القسمة تكون الإجابة عدداً صحيحاً دون كسور.',
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
}

class AnimalsPage extends StatefulWidget {
  final bool english;

  const AnimalsPage({super.key, required this.english});

  @override
  State<AnimalsPage> createState() => _AnimalsPageState();
}

class _AnimalsPageState extends State<AnimalsPage> {
  String selected = 'الكل';

  final Map<String, String> englishGroups = {
    'الكل': 'All',
    'ثدييات': 'Mammals',
    'طيور': 'Birds',
    'زواحف': 'Reptiles',
    'مائية': 'Aquatic',
    'حشرات': 'Insects',
  };

  @override
  Widget build(BuildContext context) {
    final visible = animals
        .where((animal) => selected == 'الكل' || animal.group == selected)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Wrap(
            spacing: 7,
            runSpacing: 7,
            children: englishGroups.entries.map((entry) {
              return ChoiceChip(
                label: Text(widget.english ? entry.value : entry.key),
                selected: selected == entry.key,
                onSelected: (_) => setState(() => selected = entry.key),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: visible.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: widget.english ? 0.82 : 1.05,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final animal = visible[index];
              return AnimatedPictureCard(
                picture: animal.emoji,
                title: widget.english ? animal.en : animal.ar,
                subtitle: widget.english
                    ? '${englishGroups[animal.group]}\n${animal.exampleEn}'
                    : animal.group,
                color: Colors.green.shade50,
                onTap: () {
                  speechTeacher.say(
                    widget.english
                        ? '${animal.en}. ${animal.exampleEn}'
                        : '${animal.ar}.',
                    english: widget.english,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class LifeSkillsPage extends StatelessWidget {
  final bool english;

  const LifeSkillsPage({super.key, required this.english});

  static const List<List<String>> lessons = [
    ['الألوان', 'Colors', '🔴 🟡 🔵 🟢', 'تعرف على الألوان الأساسية.'],
    ['الأشكال', 'Shapes', '🔺 🟦 ⚪ ⭐', 'الدائرة والمربع والمثلث والنجمة.'],
    ['الفواكه', 'Fruits', '🍎 🍌 🍊 🍇', 'تعرف على الفواكه الصحية.'],
    ['الخضر', 'Vegetables', '🥕 🥒 🍅 🥬', 'تناول الخضر المفيدة لصحتك.'],
    ['أيام الأسبوع', 'Days of the week', '📅', 'تعلم أيام الأسبوع بالترتيب.'],
    ['النظافة', 'Hygiene', '🧼 🪥 🚿', 'اغسل يديك ونظف أسنانك كل يوم.'],
    ['السلامة', 'Safety', '🚦 🚸', 'انتبه إلى إشارات المرور واعبر مع الكبار.'],
    ['الوقت', 'Time', '⏰ 🕒', 'تعرف على الساعة والوقت.'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        final lesson = lessons[index];
        return Card(
          color: Colors.white,
          child: ListTile(
            leading: Text(lesson[2], style: const TextStyle(fontSize: 28)),
            title: Text(
              english ? lesson[1] : lesson[0],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(english ? lesson[1] : lesson[3]),
            trailing: const Icon(Icons.volume_up),
            onTap: () {
              speechTeacher.say(
                english ? lesson[1] : '${lesson[0]}. ${lesson[3]}',
                english: english,
              );
            },
          ),
        );
      },
    );
  }
}

class AnimatedPictureCard extends StatefulWidget {
  final String picture;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const AnimatedPictureCard({
    super.key,
    required this.picture,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  State<AnimatedPictureCard> createState() => _AnimatedPictureCardState();
}

class _AnimatedPictureCardState extends State<AnimatedPictureCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: widget.color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, -6 * sin(controller.value * pi)),
                    child: Transform.rotate(
                      angle: 0.035 * sin(controller.value * 2 * pi),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  widget.picture,
                  style: const TextStyle(fontSize: 54),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
