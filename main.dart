import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MadrastiApp());

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'مدرستي الذكية',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2878C8)),
      fontFamily: null,
    ),
    home: const HomePage(),
  );
}

class Letter {
  final String ar, en, wordAr, wordEn, emoji;
  const Letter(this.ar, this.en, this.wordAr, this.wordEn, this.emoji);
}

const letters = <Letter>[
  Letter('أ','A','أسد','Lion','🦁'), Letter('ب','B','بطة','Duck','🦆'),
  Letter('ت','T','تفاحة','Apple','🍎'), Letter('ث','Th','ثعلب','Fox','🦊'),
  Letter('ج','J','جمل','Camel','🐪'), Letter('ح','H','حصان','Horse','🐎'),
  Letter('خ','Kh','خروف','Sheep','🐑'), Letter('د','D','دب','Bear','🐻'),
  Letter('ذ','Th','ذرة','Corn','🌽'), Letter('ر','R','رمان','Pomegranate','🍎'),
  Letter('ز','Z','زهرة','Flower','🌼'), Letter('س','S','سمكة','Fish','🐟'),
  Letter('ش','Sh','شمس','Sun','☀️'), Letter('ص','S','صقر','Falcon','🦅'),
  Letter('ض','D','ضفدع','Frog','🐸'), Letter('ط','T','طائرة','Airplane','✈️'),
  Letter('ظ','Z','ظبي','Gazelle','🦌'), Letter('ع','A','عنب','Grapes','🍇'),
  Letter('غ','Gh','غزال','Gazelle','🦌'), Letter('ف','F','فراشة','Butterfly','🦋'),
  Letter('ق','Q','قمر','Moon','🌙'), Letter('ك','K','كتاب','Book','📚'),
  Letter('ل','L','ليمون','Lemon','🍋'), Letter('م','M','موز','Banana','🍌'),
  Letter('ن','N','نحلة','Bee','🐝'), Letter('ه','H','هلال','Crescent','🌙'),
  Letter('و','W','وردة','Rose','🌹'), Letter('ي','Y','يد','Hand','✋'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final FlutterTts tts = FlutterTts();
  int tab = 0;
  bool english = false;
  bool soundReady = false;
  int numberA = 2, numberB = 3;
  int quizAnswer = -1;
  late final AnimationController bounce = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await tts.awaitSpeakCompletion(true);
      await tts.setSpeechRate(0.42);
      await tts.setVolume(1.0);
      await tts.setPitch(1.05);
      final langs = await tts.getLanguages;
      if (langs is List) {
        debugPrint('TTS languages: $langs');
      }
      if (mounted) setState(() => soundReady = true);
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  Future<void> speak(String ar, String en) async {
    try {
      await tts.stop();
      await tts.setLanguage(english ? 'en-US' : 'ar-SA');
      await tts.speak(english ? en : ar);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل الصوت. تحقق من تثبيت محرك تحويل النص إلى كلام في الهاتف.')),
      );
    }
  }

  @override
  void dispose() {
    tts.stop();
    bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _lettersPage(),
      _mathPage(),
      _animalsPage(),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('🎓 مدرستي الذكية', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          actions: [
            TextButton.icon(
              onPressed: () => setState(() => english = !english),
              icon: const Icon(Icons.language),
              label: Text(english ? 'العربية' : 'English'),
            ),
          ],
        ),
        body: Column(children: [
          Container(
            width: double.infinity, margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFDAF1FF), Color(0xFFFFF0CF)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              english ? 'Learn, play and discover every day!' : 'نتعلّم ونلعب ونكتشف كل يوم!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: pages[tab]),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'الحروف'),
            NavigationDestination(icon: Icon(Icons.calculate), label: 'الرياضيات'),
            NavigationDestination(icon: Icon(Icons.pets), label: 'الحيوانات'),
          ],
        ),
      ),
    );
  }

  Widget _lettersPage() => GridView.builder(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2, childAspectRatio: 1.12, crossAxisSpacing: 10, mainAxisSpacing: 10,
    ),
    itemCount: letters.length,
    itemBuilder: (context, i) {
      final l = letters[i];
      return Card(
        elevation: 2, clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => speak('${l.ar}. ${l.wordAr}', '${l.en}. ${l.wordEn}'),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(l.ar, style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFF1769AA))),
              Text(l.emoji, style: const TextStyle(fontSize: 34)),
              Text(english ? l.wordEn : l.wordAr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => speak('${l.ar}. ${l.wordAr}', '${l.en}. ${l.wordEn}'),
                icon: const Icon(Icons.volume_up, color: Colors.deepOrange),
                tooltip: 'استمع',
              ),
            ]),
          ),
        ),
      );
    },
  );

  Widget _mathPage() {
    final sum = numberA + numberB;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('➕ الجمع بالصور', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Text('$numberA  +  $numberB  =  ?', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.center, children: [
          ...List.generate(numberA, (_) => const Text('🍎', style: TextStyle(fontSize: 27))),
          const Text('  +  ', style: TextStyle(fontSize: 24)),
          ...List.generate(numberB, (_) => const Text('🍎', style: TextStyle(fontSize: 27))),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 10, children: List.generate(5, (i) => ElevatedButton(
          onPressed: () => setState(() => quizAnswer = i),
          child: Text('$i', style: const TextStyle(fontSize: 20)),
        ))),
        const SizedBox(height: 8),
        if (quizAnswer != -1)
          Text(quizAnswer == sum ? 'أحسنت! إجابة صحيحة ⭐' : 'حاول مرة أخرى 💪',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold,
              color: quizAnswer == sum ? Colors.green : Colors.deepOrange)),
        TextButton.icon(
          onPressed: () => setState(() {
            numberA = math.Random().nextInt(4) + 1;
            numberB = math.Random().nextInt(4) + 1;
            quizAnswer = -1;
          }),
          icon: const Icon(Icons.refresh), label: const Text('تمرين جديد'),
        ),
      ]))),
      const SizedBox(height: 18),
      const Text('🔢 تعرّف على الأعداد', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: List.generate(21, (i) => ActionChip(
        label: Text('$i', style: const TextStyle(fontSize: 20)),
        onPressed: () => speak('العدد $i', 'Number $i'),
      ))),
      const SizedBox(height: 18),
      const Text('➖ الطرح', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const Text('مثال: 🍊 🍊 🍊 − 🍊 = 🍊 🍊', style: TextStyle(fontSize: 24)),
      const Text('ثلاثة ناقص واحد يساوي اثنين.', style: TextStyle(fontSize: 18)),
    ]);
  }

  Widget _animalsPage() {
    const items = [
      ('🦁','الأسد','Lion'), ('🐘','الفيل','Elephant'), ('🐰','الأرنب','Rabbit'),
      ('🐢','السلحفاة','Turtle'), ('🐦','العصفور','Bird'), ('🐠','السمكة','Fish'),
      ('🐒','القرد','Monkey'), ('🦋','الفراشة','Butterfly'),
    ];
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 1.08, crossAxisSpacing: 10, mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return Card(child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => speak(item.$2, item.$3),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedBuilder(
              animation: bounce,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, -7 * math.sin(bounce.value * math.pi)),
                child: child,
              ),
              child: Text(item.$1, style: const TextStyle(fontSize: 60)),
            ),
            const SizedBox(height: 8),
            Text(english ? item.$3 : item.$2, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Icon(Icons.volume_up, color: Colors.deepOrange),
          ]),
        ));
      },
    );
  }
}
