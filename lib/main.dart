import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MadrastiApp());

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'مدرستي الذكية',
        theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3978C5)), fontFamily: 'Roboto'),
        home: const HomePage(),
      );
}

class Lesson {
  final String title, subtitle, language;
  final List<Map<String, String>> items;
  const Lesson(this.title, this.subtitle, this.language, this.items);
}

const arabicLessons = <Lesson>[
  Lesson('الحروف العربية', 'استمع إلى الحرف وتعرّف على كلمة تبدأ به', 'ar', [
    {'symbol':'أ','word':'أسد','meaning':'Lion'}, {'symbol':'ب','word':'بطة','meaning':'Duck'}, {'symbol':'ت','word':'تفاحة','meaning':'Apple'}, {'symbol':'ث','word':'ثعلب','meaning':'Fox'}, {'symbol':'ج','word':'جمل','meaning':'Camel'}, {'symbol':'ح','word':'حصان','meaning':'Horse'},
  ]),
  Lesson('الأرقام', 'تعلّم العد من واحد إلى عشرة', 'ar', [
    {'symbol':'١','word':'واحد','meaning':'One'}, {'symbol':'٢','word':'اثنان','meaning':'Two'}, {'symbol':'٣','word':'ثلاثة','meaning':'Three'}, {'symbol':'٤','word':'أربعة','meaning':'Four'}, {'symbol':'٥','word':'خمسة','meaning':'Five'},
  ]),
];
const englishLessons = <Lesson>[
  Lesson('English Alphabet', 'Listen and repeat the letters and words', 'en', [
    {'symbol':'A','word':'Apple','meaning':'تفاحة'}, {'symbol':'B','word':'Ball','meaning':'كرة'}, {'symbol':'C','word':'Cat','meaning':'قطة'}, {'symbol':'D','word':'Dog','meaning':'كلب'}, {'symbol':'E','word':'Elephant','meaning':'فيل'}, {'symbol':'F','word':'Fish','meaning':'سمكة'},
  ]),
  Lesson('Numbers', 'Learn to count from one to five', 'en', [
    {'symbol':'1','word':'One','meaning':'واحد'}, {'symbol':'2','word':'Two','meaning':'اثنان'}, {'symbol':'3','word':'Three','meaning':'ثلاثة'}, {'symbol':'4','word':'Four','meaning':'أربعة'}, {'symbol':'5','word':'Five','meaning':'خمسة'},
  ]),
];

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  final FlutterTts tts = FlutterTts();
  String status = 'اضغط على مكبر الصوت للاستماع';
  int stars = 0;
  Future<void> speak(String text, String lang) async {
    try {
      await tts.stop();
      await tts.setLanguage(lang == 'ar' ? 'ar-SA' : 'en-US');
      await tts.setSpeechRate(0.38);
      await tts.setPitch(1.0);
      await tts.speak(text);
      if (mounted) setState(() => status = lang == 'ar' ? 'استمع وكرّر بالعربية' : 'Listen and repeat in English');
    } catch (_) {
      if (mounted) setState(() => status = 'تعذّر تشغيل الصوت. تحقّق من تثبيت محرك تحويل النص إلى كلام في إعدادات الهاتف.');
    }
  }
  @override void dispose() { tts.stop(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🎓 مدرستي الذكية'), centerTitle: true, backgroundColor: const Color(0xFFE8F2FF)),
    body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFFE8F2FF), borderRadius: BorderRadius.circular(22)), child: const Column(children: [Text('مرحباً يا بطل! 🌟', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('تعلّم والعب واستمع بالعربية والإنجليزية', textAlign: TextAlign.center, style: TextStyle(fontSize: 17))])),
      const SizedBox(height: 14),
      Card(child: ListTile(leading: const Icon(Icons.star, color: Colors.amber, size: 34), title: const Text('نجومك'), subtitle: Text('$stars نجمة'), trailing: const Text('⭐'))),
      const SizedBox(height: 10),
      _section('🇩🇿 اللغة العربية', arabicLessons),
      const SizedBox(height: 14),
      _section('🇬🇧 English', englishLessons),
      const SizedBox(height: 18),
      Card(color: const Color(0xFFFFF5D9), child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [const Icon(Icons.volume_up, size: 32), Text(status, textAlign: TextAlign.center)]))),
      const SizedBox(height: 12),
      const Text('ملاحظة: يحتاج الصوت إلى توفر صوت عربي وإنجليزي في إعدادات تحويل النص إلى كلام على الهاتف.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
    ])),
  );
  Widget _section(String heading, List<Lesson> lessons) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(heading, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 8), ...lessons.map((l) => Card(child: ListTile(leading: CircleAvatar(child: Text(l.language == 'ar' ? 'أ' : 'A')), title: Text(l.title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(l.subtitle), trailing: const Icon(Icons.arrow_forward_ios), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(lesson: l, onSpeak: speak, onStar: () => setState(() => stars++))))))]);
}

class LessonPage extends StatefulWidget {
  final Lesson lesson; final Future<void> Function(String, String) onSpeak; final VoidCallback onStar;
  const LessonPage({super.key, required this.lesson, required this.onSpeak, required this.onStar});
  @override State<LessonPage> createState() => _LessonPageState();
}
class _LessonPageState extends State<LessonPage> {
  int index = 0; bool answered = false;
  @override Widget build(BuildContext context) {
    final item = widget.lesson.items[index]; final ar = widget.lesson.language == 'ar';
    return Scaffold(appBar: AppBar(title: Text(widget.lesson.title)), body: Directionality(textDirection: ar ? TextDirection.rtl : TextDirection.ltr, child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      LinearProgressIndicator(value: (index + 1) / widget.lesson.items.length), const SizedBox(height: 24),
      Text('${index + 1} / ${widget.lesson.items.length}', style: const TextStyle(color: Colors.black54)), const Spacer(),
      Container(width: 190, height: 170, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFE8F2FF), borderRadius: BorderRadius.circular(28)), child: Text(item['symbol']!, style: const TextStyle(fontSize: 88, fontWeight: FontWeight.bold, color: Color(0xFF245B9A)))),
      const SizedBox(height: 18), Text(item['word']!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)), Text(item['meaning']!, style: const TextStyle(fontSize: 21, color: Colors.black54)), const SizedBox(height: 20),
      FilledButton.icon(onPressed: () => widget.onSpeak(item['word']!, widget.lesson.language), icon: const Icon(Icons.volume_up), label: Text(ar ? 'استمع إلى النطق' : 'Listen to pronunciation')),
      const Spacer(), Row(children: [if (index > 0) OutlinedButton(onPressed: () => setState(() { index--; answered = false; }), child: const Text('السابق')), const Spacer(), FilledButton(onPressed: () { if (index < widget.lesson.items.length - 1) { setState(() { index++; answered = false; }); } else { widget.onStar(); showDialog(context: context, builder: (_) => AlertDialog(title: const Text('أحسنت! 🌟'), content: const Text('أنهيت الدرس وربحت نجمة!'), actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('حسناً'))])); } }, child: Text(index == widget.lesson.items.length - 1 ? 'إنهاء الدرس' : 'التالي'))]),
    ]))));
  }
}
