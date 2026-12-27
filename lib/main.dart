
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MadrastiApp());

const navy = Color(0xFF173B63);
const blue = Color(0xFF2878B9);
const paleBlue = Color(0xFFEAF4FC);
const green = Color(0xFF2D9B69);
const orange = Color(0xFFF2A93B);

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مدرستي الذكية',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF7FAFD),
        fontFamily: 'Arial',
      ),
      home: const HomePage(),
    );
  }
}

class Lesson {
  final String title;
  final String subject;
  final String icon;
  final Color color;
  final String arDescription;
  final String enDescription;
  final List<String> arPoints;
  final List<String> enPoints;

  const Lesson({
    required this.title,
    required this.subject,
    required this.icon,
    required this.color,
    required this.arDescription,
    required this.enDescription,
    required this.arPoints,
    required this.enPoints,
  });
}

const lessons = <Lesson>[
  Lesson(
    title: 'الحروف أ، ب، ت',
    subject: 'اللغة العربية',
    icon: '🔤',
    color: Color(0xFFEAF3FF),
    arDescription: 'نتعلم الحروف ونميز أصواتها ونقرأ كلمات بسيطة.',
    enDescription: 'Learn the Arabic letters Alif, Ba and Ta.',
    arPoints: ['أ مثل أسد 🦁', 'ب مثل بطة 🦆', 'ت مثل تفاحة 🍎'],
    enPoints: ['Alif: Asad (Lion)', 'Ba: Batta (Duck)', 'Ta: Tuffaha (Apple)'],
  ),
  Lesson(
    title: 'الحروف ث، ج، ح',
    subject: 'اللغة العربية',
    icon: '📖',
    color: Color(0xFFEAF3FF),
    arDescription: 'نتعرف على ثلاثة حروف جديدة.',
    enDescription: 'Learn three more Arabic letters.',
    arPoints: ['ث مثل ثعلب 🦊', 'ج مثل جمل 🐪', 'ح مثل حصان 🐎'],
    enPoints: ['Tha: Thaalaab (Fox)', 'Jeem: Jamal (Camel)', 'Ha: Hisan (Horse)'],
  ),
  Lesson(
    title: 'الحركات القصيرة',
    subject: 'اللغة العربية',
    icon: '✏️',
    color: Color(0xFFEAF3FF),
    arDescription: 'نتعلم الفتحة والضمة والكسرة.',
    enDescription: 'Learn the short Arabic vowel sounds.',
    arPoints: ['الفتحة: بَ', 'الضمة: بُ', 'الكسرة: بِ'],
    enPoints: ['Fatha: Ba', 'Damma: Bu', 'Kasra: Bi'],
  ),
  Lesson(
    title: 'قراءة كلمات بسيطة',
    subject: 'اللغة العربية',
    icon: '📚',
    color: Color(0xFFEAF3FF),
    arDescription: 'نقرأ كلمات سهلة ونفهم معناها.',
    enDescription: 'Read simple Arabic words.',
    arPoints: ['باب 🚪', 'بيت 🏠', 'قلم ✏️', 'كتاب 📘'],
    enPoints: ['Baab means Door', 'Bayt means House', 'Qalam means Pen', 'Kitaab means Book'],
  ),
  Lesson(
    title: 'الأعداد من 1 إلى 5',
    subject: 'الرياضيات',
    icon: '🔢',
    color: Color(0xFFFFF3DF),
    arDescription: 'نتعلم العد من واحد إلى خمسة.',
    enDescription: 'Count from one to five.',
    arPoints: ['1 واحد 🍎', '2 اثنان 🍎🍎', '3 ثلاثة ⭐⭐⭐', '4 أربعة 🐥🐥🐥🐥', '5 خمسة 🌸🌸🌸🌸🌸'],
    enPoints: ['One: 1', 'Two: 2', 'Three: 3', 'Four: 4', 'Five: 5'],
  ),
  Lesson(
    title: 'الأعداد من 6 إلى 10',
    subject: 'الرياضيات',
    icon: '🔢',
    color: Color(0xFFFFF3DF),
    arDescription: 'نتعلم الأعداد من ستة إلى عشرة.',
    enDescription: 'Count from six to ten.',
    arPoints: ['6 ستة', '7 سبعة', '8 ثمانية', '9 تسعة', '10 عشرة'],
    enPoints: ['Six: 6', 'Seven: 7', 'Eight: 8', 'Nine: 9', 'Ten: 10'],
  ),
  Lesson(
    title: 'الجمع البسيط',
    subject: 'الرياضيات',
    icon: '➕',
    color: Color(0xFFFFF3DF),
    arDescription: 'الجمع يعني إضافة عدد إلى عدد آخر.',
    enDescription: 'Addition means putting numbers together.',
    arPoints: ['1 + 1 = 2', '2 + 1 = 3', '3 + 2 = 5', '4 + 1 = 5'],
    enPoints: ['One plus one equals two', 'Two plus one equals three', 'Three plus two equals five', 'Four plus one equals five'],
  ),
  Lesson(
    title: 'الطرح البسيط',
    subject: 'الرياضيات',
    icon: '➖',
    color: Color(0xFFFFF3DF),
    arDescription: 'الطرح يعني إنقاص عدد من عدد آخر.',
    enDescription: 'Subtraction means taking away.',
    arPoints: ['3 - 1 = 2', '5 - 2 = 3', '4 - 1 = 3', '5 - 3 = 2'],
    enPoints: ['Three minus one equals two', 'Five minus two equals three', 'Four minus one equals three', 'Five minus three equals two'],
  ),
  Lesson(
    title: 'الأشكال الهندسية',
    subject: 'الرياضيات',
    icon: '🔺',
    color: Color(0xFFFFF3DF),
    arDescription: 'نتعرف على الأشكال الهندسية.',
    enDescription: 'Learn basic geometric shapes.',
    arPoints: ['الدائرة ⚪', 'المربع 🟦', 'المثلث 🔺', 'المستطيل ▭'],
    enPoints: ['Circle', 'Square', 'Triangle', 'Rectangle'],
  ),
  Lesson(
    title: 'جسم الإنسان',
    subject: 'التربية العلمية',
    icon: '🧒',
    color: Color(0xFFEAF8EF),
    arDescription: 'نتعرف على أعضاء جسم الإنسان.',
    enDescription: 'Learn about parts of the human body.',
    arPoints: ['العينان 👀 للرؤية', 'الأذنان 👂 للسمع', 'الأنف 👃 للشم', 'اليدان للتصفيق'],
    enPoints: ['Eyes help us see', 'Ears help us hear', 'Nose helps us smell', 'Hands help us clap'],
  ),
  Lesson(
    title: 'الحواس الخمس',
    subject: 'التربية العلمية',
    icon: '👁️',
    color: Color(0xFFEAF8EF),
    arDescription: 'نتعلم الحواس الخمس ووظائفها.',
    enDescription: 'Learn the five senses.',
    arPoints: ['البصر 👀', 'السمع 👂', 'الشم 👃', 'الذوق 👅', 'اللمس ✋'],
    enPoints: ['Sight', 'Hearing', 'Smell', 'Taste', 'Touch'],
  ),
  Lesson(
    title: 'الحيوانات',
    subject: 'التربية العلمية',
    icon: '🐾',
    color: Color(0xFFEAF8EF),
    arDescription: 'نتعرف على الحيوانات وأماكن عيشها.',
    enDescription: 'Learn about animals.',
    arPoints: ['القط 🐱', 'الكلب 🐶', 'السمكة 🐟', 'العصفور 🐦'],
    enPoints: ['Cat', 'Dog', 'Fish', 'Bird'],
  ),
  Lesson(
    title: 'النباتات',
    subject: 'التربية العلمية',
    icon: '🌱',
    color: Color(0xFFEAF8EF),
    arDescription: 'نتعرف على أجزاء النبات وما يحتاج إليه.',
    enDescription: 'Learn about plants and what they need.',
    arPoints: ['الجذر', 'الساق', 'الأوراق 🍃', 'الماء والشمس يساعدان النبات على النمو'],
    enPoints: ['Root', 'Stem', 'Leaves', 'Plants need water and sunlight'],
  ),
  Lesson(
    title: 'الألوان',
    subject: 'اللغة الإنجليزية',
    icon: '🎨',
    color: Color(0xFFF6ECFF),
    arDescription: 'نتعلم أسماء الألوان بالإنجليزية.',
    enDescription: 'Learn the names of colors in English.',
    arPoints: ['أحمر 🔴', 'أزرق 🔵', 'أصفر 🟡', 'أخضر 🟢'],
    enPoints: ['Red', 'Blue', 'Yellow', 'Green'],
  ),
  Lesson(
    title: 'الحروف الإنجليزية',
    subject: 'اللغة الإنجليزية',
    icon: '🔠',
    color: Color(0xFFF6ECFF),
    arDescription: 'نتعلم الحروف الإنجليزية الأولى.',
    enDescription: 'Learn the first English letters.',
    arPoints: ['A مثل Apple 🍎', 'B مثل Ball ⚽', 'C مثل Cat 🐱', 'D مثل Dog 🐶'],
    enPoints: ['A for Apple', 'B for Ball', 'C for Cat', 'D for Dog'],
  ),
  Lesson(
    title: 'الأرقام بالإنجليزية',
    subject: 'اللغة الإنجليزية',
    icon: '🔢',
    color: Color(0xFFF6ECFF),
    arDescription: 'نتعلم نطق الأرقام بالإنجليزية.',
    enDescription: 'Learn numbers in English.',
    arPoints: ['واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة'],
    enPoints: ['One', 'Two', 'Three', 'Four', 'Five'],
  ),
  Lesson(
    title: 'التحيات بالإنجليزية',
    subject: 'اللغة الإنجليزية',
    icon: '👋',
    color: Color(0xFFF6ECFF),
    arDescription: 'نتعلم كيف نحيي الآخرين باللغة الإنجليزية.',
    enDescription: 'Learn simple greetings in English.',
    arPoints: ['مرحباً', 'صباح الخير', 'كيف حالك؟', 'إلى اللقاء'],
    enPoints: ['Hello', 'Good morning', 'How are you?', 'Goodbye'],
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int completed = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      LessonsPage(onComplete: () => setState(() => completed++)),
      QuizPage(onScore: (score) {
        if (score > 0) setState(() => completed++);
      }),
      ProgressPage(completed: completed),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: pages[tab]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'الدروس'),
            NavigationDestination(icon: Icon(Icons.edit_note), label: 'التمارين'),
            NavigationDestination(icon: Icon(Icons.emoji_events), label: 'إنجازاتي'),
          ],
        ),
      ),
    );
  }

  Widget _home() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Row(
          children: [
            Icon(Icons.school, color: blue, size: 42),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مدرستي الذكية',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: navy)),
                  Text('نتعلم ونكتشف وننجح ✨'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [blue, navy]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('مرحباً يا بطل! 👋',
                  style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('هيا نتعلم شيئاً جديداً اليوم.',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              SizedBox(height: 12),
              Text('السنة الأولى ابتدائي - الجزائر',
                  style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('موادنا التعليمية',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 12),
        _subject('🔤', 'اللغة العربية', 'الحروف والقراءة', Color(0xFFEAF3FF)),
        _subject('🔢', 'الرياضيات', 'الأعداد والحساب', Color(0xFFFFF3DF)),
        _subject('🌱', 'التربية العلمية', 'الإنسان والطبيعة', Color(0xFFEAF8EF)),
        _subject('🇬🇧', 'اللغة الإنجليزية', 'الحروف والكلمات', Color(0xFFF6ECFF)),
        const SizedBox(height: 15),
        Card(
          child: ListTile(
            leading: const Icon(Icons.star, color: orange, size: 32),
            title: const Text('إنجازاتك'),
            subtitle: Text('أنجزت $completed نشاطاً'),
            onTap: () => setState(() => tab = 3),
          ),
        ),
      ],
    );
  }

  Widget _subject(String icon, String title, String subtitle, Color color) {
    return Card(
      color: color,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 30)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_back_ios, size: 16),
        onTap: () => setState(() => tab = 1),
      ),
    );
  }
}

class LessonsPage extends StatefulWidget {
  final VoidCallback onComplete;
  const LessonsPage({super.key, required this.onComplete});

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  String filter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final subjects = ['الكل', 'اللغة العربية', 'الرياضيات', 'التربية العلمية', 'اللغة الإنجليزية'];
    final shown = filter == 'الكل'
        ? lessons
        : lessons.where((l) => l.subject == filter).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const PageHeading(title: 'الدروس التعليمية', subtitle: 'اختر درساً وابدأ التعلم بالصوت والصورة 📚'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: subjects.map((s) => ChoiceChip(
            label: Text(s),
            selected: filter == s,
            onSelected: (_) => setState(() => filter = s),
          )).toList(),
        ),
        const SizedBox(height: 14),
        Text('عدد الدروس: ${shown.length}', style: const TextStyle(color: navy)),
        const SizedBox(height: 8),
        ...shown.map((lesson) => Card(
          elevation: 0,
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(
              backgroundColor: lesson.color,
              child: Text(lesson.icon, style: const TextStyle(fontSize: 24)),
            ),
            title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(lesson.subject),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => LessonDetail(lesson: lesson, onComplete: widget.onComplete),
            )),
          ),
        )),
      ],
    );
  }
}

class LessonDetail extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onComplete;

  const LessonDetail({super.key, required this.lesson, required this.onComplete});

  @override
  State<LessonDetail> createState() => _LessonDetailState();
}

class _LessonDetailState extends State<LessonDetail> {
  final FlutterTts tts = FlutterTts();
  bool speaking = false;
  String? currentLanguage;

  @override
  void initState() {
    super.initState();
    tts.setStartHandler(() {
      if (mounted) setState(() => speaking = true);
    });
    tts.setCompletionHandler(() {
      if (mounted) setState(() => speaking = false);
    });
    tts.setCancelHandler(() {
      if (mounted) setState(() => speaking = false);
    });
    tts.setErrorHandler((message) {
      if (mounted) setState(() => speaking = false);
    });
  }

  Future<void> speak(String text, String language) async {
    if (text.trim().isEmpty) return;

    try {
      await tts.stop();

      // إعداد محرك النطق قبل تشغيل النص
      await tts.setSpeechRate(0.38);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);
      await tts.awaitSpeakCompletion(true);

      final code = language == 'ar' ? 'ar-SA' : 'en-US';
      final result = await tts.setLanguage(code);

      if (!mounted) return;

      currentLanguage = language;
      await tts.speak(text);

      if (result == null) {
        showMessage('تعذر ضبط لغة الصوت. تحقق من بيانات النطق في الهاتف.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => speaking = false);
      showMessage('تعذر تشغيل الصوت. تحقق من محرك تحويل النص إلى كلام.');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> stopSpeech() async {
    await tts.stop();
    if (mounted) setState(() => speaking = false);
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(lesson.subject)),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: lesson.color,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Text(lesson.icon, style: const TextStyle(fontSize: 55)),
                  const SizedBox(height: 8),
                  Text(lesson.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('هدف الدرس بالعربية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(lesson.arDescription, style: const TextStyle(fontSize: 17, height: 1.6)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => speak(
                '${lesson.title}. ${lesson.arDescription}. ${lesson.arPoints.join('. ')}',
                'ar',
              ),
              icon: const Icon(Icons.volume_up),
              label: const Text('استمع بالعربية'),
            ),
            const SizedBox(height: 8),
            const Text('هدف الدرس بالإنجليزية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(lesson.enDescription,
                  style: const TextStyle(fontSize: 17, height: 1.6)),
            ),
            FilledButton.icon(
              onPressed: () => speak(
                '${lesson.enDescription}. ${lesson.enPoints.join('. ')}',
                'en',
              ),
              icon: const Icon(Icons.volume_up),
              label: const Text('Listen in English'),
            ),
            const SizedBox(height: 18),
            const Text('نتعلم خطوة بخطوة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 10),
            ...List.generate(lesson.arPoints.length, (i) => Card(
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                title: Text(lesson.arPoints[i],
                    style: const TextStyle(fontSize: 18)),
                subtitle: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(lesson.enPoints[i],
                        style: const TextStyle(fontSize: 16, color: blue)),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.volume_up, color: blue),
                  onPressed: () => speak(lesson.arPoints[i], 'ar'),
                ),
              ),
            )),
            const SizedBox(height: 12),
            if (speaking)
              OutlinedButton.icon(
                onPressed: stopSpeech,
                icon: const Icon(Icons.stop),
                label: const Text('إيقاف الصوت'),
              ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: green),
              onPressed: () {
                widget.onComplete();
                showMessage('أحسنت! تم تسجيل إكمال الدرس ⭐');
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('أنهيت الدرس'),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  final ValueChanged<int> onScore;
  const QuizPage({super.key, required this.onScore});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int index = 0;
  int score = 0;
  String? selected;
  bool checked = false;

  final questions = const [
    Q('أي كلمة تبدأ بحرف أ؟', ['أسد 🦁', 'بطة 🦆', 'تفاحة 🍎'], 'أسد 🦁', 'أسد تبدأ بحرف أ.'),
    Q('كم يساوي 2 + 1؟', ['2', '3', '4'], '3', 'اثنان زائد واحد يساوي ثلاثة.'),
    Q('كم يساوي 5 - 2؟', ['2', '3', '4'], '3', 'خمسة ناقص اثنان يساوي ثلاثة.'),
    Q('أين تعيش السمكة؟', ['في الماء 💧', 'في الشجرة 🌳', 'في البيت'], 'في الماء 💧', 'تعيش السمكة في الماء.'),
    Q('ما العضو الذي نرى به؟', ['العين 👀', 'الأذن 👂', 'الأنف'], 'العين 👀', 'نرى بأعيننا.'),
    Q('What is A for?', ['Apple 🍎', 'Ball ⚽', 'Cat 🐱'], 'Apple 🍎', 'A is for Apple.'),
    Q('What color is the sun?', ['Yellow', 'Blue', 'Green'], 'Yellow', 'The sun looks yellow.'),
    Q('How do we say 2 in English?', ['One', 'Two', 'Three'], 'Two', 'Two means 2.'),
    Q('ما الشكل الذي له ثلاثة أضلاع؟', ['الدائرة', 'المثلث', 'المربع'], 'المثلث', 'للمثلث ثلاثة أضلاع.'),
    Q('ماذا يحتاج النبات لينمو؟', ['الماء والشمس', 'الحجارة فقط', 'الألعاب'], 'الماء والشمس', 'يحتاج النبات إلى الماء والضوء.'),
  ];

  void check() {
    if (selected == null || checked) return;
    setState(() {
      checked = true;
      if (selected == questions[index].answer) score++;
    });
  }

  void next() {
    if (index == questions.length - 1) {
      widget.onScore(score);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('أحسنت! انتهى التمرين 🎉'),
          content: Text('نتيجتك: $score من ${questions.length}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  index = 0;
                  score = 0;
                  selected = null;
                  checked = false;
                });
              },
              child: const Text('إعادة التمرين'),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        index++;
        selected = null;
        checked = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[index];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(title: 'تمارين تفاعلية', subtitle: 'اختبر معلوماتك واختر الإجابة الصحيحة ✏️'),
        const SizedBox(height: 18),
        LinearProgressIndicator(
          value: (index + 1) / questions.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 12),
        Text('السؤال ${index + 1} من ${questions.length}'),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(20)),
          child: Text(q.prompt,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
        ),
        const SizedBox(height: 15),
        ...q.options.map((option) {
          final right = checked && option == q.answer;
          final wrong = checked && selected == option && option != q.answer;
          return Card(
            color: right ? const Color(0xFFE6F7ED) : (wrong ? const Color(0xFFFFE9E7) : Colors.white),
            child: RadioListTile<String>(
              value: option,
              groupValue: selected,
              onChanged: checked ? null : (v) => setState(() => selected = v),
              title: Text(option, style: const TextStyle(fontSize: 18)),
            ),
          );
        }),
        if (checked)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4D9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(q.explanation),
          ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: selected == null ? null : (checked ? next : check),
          child: Text(checked
              ? (index == questions.length - 1 ? 'عرض النتيجة' : 'السؤال التالي')
              : 'تحقق من الإجابة'),
        ),
      ],
    );
  }
}

class Q {
  final String prompt;
  final List<String> options;
  final String answer;
  final String explanation;

  const Q(this.prompt, this.options, this.answer, this.explanation);
}

class ProgressPage extends StatelessWidget {
  final int completed;
  const ProgressPage({super.key, required this.completed});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const PageHeading(title: 'إنجازاتي 🏆', subtitle: 'كل خطوة تقربك من النجاح'),
        const SizedBox(height: 20),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 52)),
                Text('$completed',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: blue)),
                const Text('نشاط مكتمل'),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: (completed / lessons.length).clamp(0.0, 1.0),
                  minHeight: 9,
                ),
                const SizedBox(height: 10),
                const Text('واصل التعلم لتحصل على نجوم أكثر!'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Card(
          child: ListTile(
            leading: Icon(Icons.lightbulb, color: orange),
            title: Text('نصيحة اليوم'),
            subtitle: Text('خصص وقتاً قصيراً كل يوم للمراجعة والقراءة.'),
          ),
        ),
      ],
    );
  }
}

class PageHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const PageHeading({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: navy)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 14)),
      ],
    );
  }
}
