
import 'package:flutter/material.dart';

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
  final String title, subject, description, icon, colorName;
  final Color color;
  final List<String> points;
  const Lesson(this.title, this.subject, this.description, this.icon,
      this.color, this.points, this.colorName);
}

const lessons = <Lesson>[
  Lesson('الحروف: أ، ب، ت', 'اللغة العربية', 'نتعرف على ثلاثة حروف وننطقها ونميز أشكالها.',
      '🔤', Color(0xFFEAF3FF), ['أ — أسد 🦁', 'ب — بطة 🦆', 'ت — تفاحة 🍎'], 'أزرق'),
  Lesson('الأعداد من 1 إلى 5', 'الرياضيات', 'نعد الأشياء ونربط العدد بالكمية المناسبة.',
      '🔢', Color(0xFFFFF3DF), ['1 — 🍎', '2 — 🍎🍎', '3 — ⭐⭐⭐'], 'برتقالي'),
  Lesson('الحيوانات من حولنا', 'التربية العلمية', 'نلاحظ بعض الحيوانات ونتعرف على أماكن عيشها.',
      '🐾', Color(0xFFEAF8EF), ['🐱 القط يعيش معنا في البيت.', '🐟 السمكة تعيش في الماء.', '🐦 الطائر له جناحان.'], 'أخضر'),
  Lesson('الألوان الأساسية', 'نشاط فني', 'نلاحظ الألوان ونسميها ونستعملها في التلوين.',
      '🎨', Color(0xFFF6ECFF), ['🔴 أحمر', '🟡 أصفر', '🔵 أزرق'], 'بنفسجي'),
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
      QuizPage(onScore: (score) => setState(() => completed += score > 0 ? 1 : 0)),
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
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'الدروس'),
            NavigationDestination(icon: Icon(Icons.edit_note_rounded), label: 'التمارين'),
            NavigationDestination(icon: Icon(Icons.emoji_events_rounded), label: 'إنجازاتي'),
          ],
        ),
      ),
    );
  }

  Widget _home() => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.school_rounded, color: blue, size: 29)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('مدرستي الذكية', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: navy)),
          Text('نتعلم ونكتشف وننجح ✨', style: TextStyle(color: Colors.black54)),
        ])),
      ]),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF2878B9), Color(0xFF174C7C)]),
          borderRadius: BorderRadius.circular(24)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('مرحباً يا بطل! 👋', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 7),
          Text('هيا نتعلم شيئاً جديداً اليوم.', style: TextStyle(color: Colors.white, fontSize: 15)),
          SizedBox(height: 15),
          Text('السنة الأولى ابتدائي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('ماذا تريد أن تتعلم؟', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy)),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.42,
        children: const [
          SubjectTile(icon: '🔤', title: 'اللغة العربية', subtitle: 'الحروف والقراءة', color: Color(0xFFEAF3FF)),
          SubjectTile(icon: '🔢', title: 'الرياضيات', subtitle: 'الأعداد والحساب', color: Color(0xFFFFF3DF)),
          SubjectTile(icon: '🌱', title: 'التربية العلمية', subtitle: 'الإنسان والطبيعة', color: Color(0xFFEAF8EF)),
          SubjectTile(icon: '🎨', title: 'أنشطة ممتعة', subtitle: 'ألوان وألعاب', color: Color(0xFFF6ECFF)),
        ],
      ),
      const SizedBox(height: 18),
      Card(
        elevation: 0, color: Colors.white,
        child: ListTile(
          leading: const CircleAvatar(backgroundColor: Color(0xFFFFF3DF), child: Text('⭐', style: TextStyle(fontSize: 22))),
          title: const Text('واصل التقدم!', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('أنجزت $completed نشاطاً في هذا النموذج.'),
          trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
          onTap: () => setState(() => tab = 3),
        ),
      ),
    ],
  );
}

class SubjectTile extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  const SubjectTile({super.key, required this.icon, required this.title, required this.subtitle, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(icon, style: const TextStyle(fontSize: 29)),
      const SizedBox(height: 5),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy, fontSize: 15)),
      Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}

class LessonsPage extends StatelessWidget {
  final VoidCallback onComplete;
  const LessonsPage({super.key, required this.onComplete});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const PageHeading(title: 'الدروس التعليمية', subtitle: 'دروس قصيرة مدعمة بالصور والأمثلة 📚'),
      const SizedBox(height: 14),
      ...lessons.map((lesson) => Card(
        elevation: 0, margin: const EdgeInsets.only(bottom: 12), color: Colors.white,
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(radius: 27, backgroundColor: lesson.color, child: Text(lesson.icon, style: const TextStyle(fontSize: 25))),
          title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(lesson.subject),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonDetail(lesson: lesson, onComplete: onComplete))),
        ),
      )),
    ],
  );
}

class LessonDetail extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onComplete;
  const LessonDetail({super.key, required this.lesson, required this.onComplete});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(lesson.subject)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: lesson.color, borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            Text(lesson.icon, style: const TextStyle(fontSize: 58)),
            const SizedBox(height: 8),
            Text(lesson.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy)),
          ])),
        const SizedBox(height: 20),
        const Text('هدف الدرس', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(lesson.description, style: const TextStyle(fontSize: 16, height: 1.6)),
        const SizedBox(height: 18),
        const Text('هيا نكتشف!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...lesson.points.map((p) => Card(elevation: 0, color: Colors.white, child: Padding(
          padding: const EdgeInsets.all(15), child: Text(p, style: const TextStyle(fontSize: 19, height: 1.5))))),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () { onComplete(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أحسنت! تم تسجيل إكمال الدرس ⭐'))); },
          icon: const Icon(Icons.check_circle_outline), label: const Text('أنهيت الدرس'),
        ),
      ]),
    ),
  );
}

class QuizPage extends StatefulWidget {
  final ValueChanged<int> onScore;
  const QuizPage({super.key, required this.onScore});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int index = 0, score = 0;
  String? selected;
  bool checked = false;
  final questions = const [
    Q('أي كلمة تبدأ بحرف أ؟', ['أسد 🦁', 'بطة 🦆', 'تفاحة 🍎'], 'أسد 🦁', 'حرف أ هو أول حرف في كلمة أسد.'),
    Q('كم تفاحة نرى؟ 🍎🍎', ['1', '2', '3'], '2', 'نعد التفاحتين: واحد، اثنان.'),
    Q('أين تعيش السمكة؟', ['في الماء 💧', 'في الشجرة 🌳', 'في الصحراء 🏜️'], 'في الماء 💧', 'تعيش السمكة في الماء وتتنفس بواسطة الخياشيم.'),
  ];

  void check() {
    if (selected == null || checked) return;
    setState(() { checked = true; if (selected == questions[index].answer) score++; });
  }
  void next() {
    if (index == questions.length - 1) {
      widget.onScore(score);
      showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('انتهى التمرين 🎉'),
        content: Text('نتيجتك: $score من ${questions.length}'),
        actions: [TextButton(onPressed: () { Navigator.pop(context); setState(() { index = 0; score = 0; selected = null; checked = false; }); }, child: const Text('إعادة التمرين'))],
      ));
    } else {
      setState(() { index++; selected = null; checked = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[index];
    return ListView(padding: const EdgeInsets.all(18), children: [
      const PageHeading(title: 'تمارين تفاعلية', subtitle: 'اختر الإجابة الصحيحة واكتشف نتيجتك ✏️'),
      const SizedBox(height: 18),
      LinearProgressIndicator(value: (index + 1) / questions.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
      const SizedBox(height: 10),
      Text('السؤال ${index + 1} من ${questions.length}', style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(22)),
        child: Text(q.prompt, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy))),
      const SizedBox(height: 16),
      ...q.options.map((option) {
        final isChosen = selected == option;
        final isRight = checked && option == q.answer;
        final bg = isRight ? const Color(0xFFE6F7ED) : (isChosen && checked ? const Color(0xFFFFE9E7) : Colors.white);
        return Card(elevation: 0, color: bg, margin: const EdgeInsets.only(bottom: 10),
          child: RadioListTile<String>(
            value: option, groupValue: selected, onChanged: checked ? null : (v) => setState(() => selected = v),
            title: Text(option, style: const TextStyle(fontSize: 18)),
            activeColor: blue,
          ));
      }),
      if (checked) Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF4D9), borderRadius: BorderRadius.circular(14)),
        child: Text(q.explanation, style: const TextStyle(fontSize: 15))),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: selected == null ? null : (checked ? next : check),
        child: Text(checked ? (index == questions.length - 1 ? 'عرض النتيجة' : 'السؤال التالي') : 'تحقق من الإجابة'),
      ),
    ]);
  }
}

class Q {
  final String prompt;
  final List<String> options;
  final String answer, explanation;
  const Q(this.prompt, this.options, this.answer, this.explanation);
}

class ProgressPage extends StatelessWidget {
  final int completed;
  const ProgressPage({super.key, required this.completed});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const PageHeading(title: 'إنجازاتي', subtitle: 'كل خطوة صغيرة تقربك من النجاح 🏆'),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        const Text('⭐', style: TextStyle(fontSize: 52)),
        Text('$completed', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: blue)),
        const Text('نشاط مكتمل', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 15),
        LinearProgressIndicator(value: (completed / 10).clamp(0.0, 1.0), minHeight: 9, borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 8),
        const Text('واصل التعلم لتحصل على نجوم أكثر!'),
      ])),
    const SizedBox(height: 14),
    const Card(elevation: 0, child: ListTile(leading: Icon(Icons.lightbulb, color: orange), title: Text('نصيحة اليوم'), subtitle: Text('خصص وقتاً قصيراً كل يوم للمراجعة والقراءة.'))),
  ]);
}

class PageHeading extends StatelessWidget {
  final String title, subtitle;
  const PageHeading({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 5),
    Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 14)),
  ]);
}
