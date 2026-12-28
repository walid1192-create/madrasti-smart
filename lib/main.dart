import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MadrastiApp());

class SpeechTeacher {
  final FlutterTts _tts = FlutterTts();
  bool enabled = true;
  String language = 'ar-DZ';

  Future<void> say(String text, {String? lang, double rate = 0.43}) async {
    if (!enabled || text.trim().isEmpty) return;
    try {
      await _tts.stop();
      await _tts.setLanguage(lang ?? language);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(1.08);
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try { await _tts.stop(); } catch (_) {}
  }
}

final SpeechTeacher speech = SpeechTeacher();

const Color navy = Color(0xFF26345D);
const Color purple = Color(0xFF7656D6);
const Color turquoise = Color(0xFF23B8A5);
const Color orange = Color(0xFFFFA63D);
const Color pink = Color(0xFFFF719A);
const Color paper = Color(0xFFF6F7FC);

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'مدرستي الذكية',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: purple),
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(
        backgroundColor: paper, foregroundColor: navy, centerTitle: true,
        elevation: 0, titleTextStyle: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: navy),
      ),
    ),
    home: const HomePage(),
  );
}

class AppStore extends ChangeNotifier {
  String childName = 'صديقي';
  int grade = 1;
  int stars = 0;
  int points = 0;
  bool sound = true;
  final Set<String> completed = {};
  final Map<String, String> answers = {};
  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    childName = p.getString('childName') ?? childName;
    grade = p.getInt('grade') ?? 1;
    stars = p.getInt('stars') ?? 0;
    points = p.getInt('points') ?? 0;
    sound = p.getBool('sound') ?? true;
    completed.addAll(p.getStringList('completed') ?? []);
    for (final key in p.getKeys()) {
      if (key.startsWith('answer_')) answers[key.substring(7)] = p.getString(key) ?? '';
    }
    loaded = true;
    speech.enabled = sound;
    notifyListeners();
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('childName', childName);
    await p.setInt('grade', grade);
    await p.setInt('stars', stars);
    await p.setInt('points', points);
    await p.setBool('sound', sound);
    await p.setStringList('completed', completed.toList());
    for (final e in answers.entries) { await p.setString('answer_${e.key}', e.value); }
  }

  void reward(String id, {int value = 1}) {
    if (completed.contains(id)) return;
    completed.add(id);
    stars += value;
    points += value * 10;
    save();
    notifyListeners();
  }

  void storeAnswer(String id, String value) {
    answers[id] = value;
    save();
  }

  void setGrade(int value) { grade = value; save(); notifyListeners(); }
  void setSound(bool value) { sound = value; speech.enabled = value; save(); notifyListeners(); }
}

final AppStore store = AppStore();

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() { super.initState(); store.load().then((_) { if (mounted) setState(() {}); }); }

  void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: purple.withOpacity(.12), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.school_rounded, color: purple, size: 29)),
                const SizedBox(width: 10),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('مدرستي الذكية', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: navy)),
                  Text('نتعلّم، نكتشف، ونبدع كل يوم ✨', style: TextStyle(color: Colors.black54, fontSize: 12)),
                ])),
                IconButton(onPressed: () => open(const SettingsPage()), icon: const Icon(Icons.settings_rounded, color: navy)),
              ]),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6957D9), Color(0xFF9A72E8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 16, offset: const Offset(0, 8))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('مرحباً ${store.childName}! 👋', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  const Text('رحلتك إلى المعرفة تبدأ بخطوة صغيرة.', style: TextStyle(color: Colors.white, fontSize: 13)),
                  const SizedBox(height: 16),
                  Row(children: [
                    _stat('⭐ ${store.stars}', 'نجمة'),
                    const SizedBox(width: 10),
                    _stat('🏆 ${store.points}', 'نقطة'),
                    const SizedBox(width: 10),
                    _stat('📚 ${store.completed.length}', 'إنجاز'),
                  ]),
                ]),
              ),
              const SizedBox(height: 18),
              const SectionHeading('بوابة السنوات الدراسية', subtitle: 'اختر سنتك وابدأ مغامرة التعلم'),
              GridView.count(
                crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: 1.48,
                children: [
                  _HomeTile('الطور الأول', 'السنة 1 و2', '🌱', const Color(0xFFE7F8F0), () => open(const StagesPage(initialStage: 1))),
                  _HomeTile('الطور الثاني', 'السنة 3 و4', '🚀', const Color(0xFFEAF1FF), () => open(const StagesPage(initialStage: 2))),
                  _HomeTile('الطور الثالث', 'السنة 5', '🏅', const Color(0xFFFFF1E2), () => open(const StagesPage(initialStage: 3))),
                  _HomeTile('مراجعة حرة', 'تدرّب كل يوم', '🧠', const Color(0xFFF7EAFE), () => open(const PracticeHubPage())),
                ],
              ),
              const SizedBox(height: 19),
              const SectionHeading('مدينة المعرفة', subtitle: 'عوالم صغيرة مليئة بالاكتشاف'),
              GridView.count(
                crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 9, mainAxisSpacing: 9, childAspectRatio: .94,
                children: [
                  _HomeTile('الحروف', 'عربي / English', '🔤', const Color(0xFFFFEAF0), () => open(const LettersPage())),
                  _HomeTile('الأرقام', '0 إلى 100', '🔢', const Color(0xFFE7F7FF), () => open(const NumbersPage())),
                  _HomeTile('الحيوانات', 'اكتشفها', '🦁', const Color(0xFFFFF3D9), () => open(const AnimalsPage())),
                  _HomeTile('الألوان', 'والأشكال', '🎨', const Color(0xFFF2EAFE), () => open(const ColorsShapesPage())),
                  _HomeTile('القصص', 'مكتبة مصوّرة', '📖', const Color(0xFFE6F7F0), () => open(const StoriesPage())),
                  _HomeTile('مختبر العلوم', 'جرّب ولاحظ', '🔬', const Color(0xFFE8F1FF), () => open(const ScienceLabPage())),
                ],
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _wideAction('🧮 الحساب الذكي', 'عمليات ومسائل', () => open(const MathPage()), purple)),
                const SizedBox(width: 10),
                Expanded(child: _wideAction('🧩 الذاكرة', 'درّب ذاكرتك', () => open(const MemoryPage()), turquoise)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _wideAction('🌟 مهاراتي وقيمي', 'سلوك وإبداع', () => open(const SkillsValuesPage()), orange)),
                const SizedBox(width: 10),
                Expanded(child: _wideAction('📊 إنجازاتي', 'تقدمي الدراسي', () => open(const ProgressPage()), pink)),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String value, String label) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(13)),
    child: Column(children: [Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11))]),
  ));
}

class SectionHeading extends StatelessWidget {
  final String title; final String? subtitle;
  const SectionHeading(this.title, {this.subtitle, super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w900)),
      if (subtitle != null) Text(subtitle!, style: const TextStyle(color: Colors.black45, fontSize: 12)),
    ]),
  );
}

class _HomeTile extends StatelessWidget {
  final String title, sub, emoji; final Color color; final VoidCallback onTap;
  const _HomeTile(this.title, this.sub, this.emoji, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => Material(
    color: color, borderRadius: BorderRadius.circular(19),
    child: InkWell(borderRadius: BorderRadius.circular(19), onTap: onTap, child: Padding(
      padding: const EdgeInsets.all(11),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 5),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: 13)),
        Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 10)),
      ]),
    )),
  );
}

Widget _wideAction(String title, String sub, VoidCallback onTap, Color color) => Expanded(child: Material(
  color: color.withOpacity(.11), borderRadius: BorderRadius.circular(17),
  child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17), child: Padding(
    padding: const EdgeInsets.all(13),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: 13)),
      Text(sub, style: const TextStyle(color: Colors.black54, fontSize: 11)),
    ]),
  )),
));

class StagesPage extends StatelessWidget {
  final int initialStage;
  const StagesPage({this.initialStage = 1, super.key});
  @override
  Widget build(BuildContext context) {
    final grades = initialStage == 1 ? [1, 2] : initialStage == 2 ? [3, 4] : [5];
    return Scaffold(appBar: AppBar(title: Text('الطور $initialStage')), body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('كل سنة تحمل مغامرات جديدة. اختر السنة الدراسية:', style: TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        ...grades.map((g) => _menuCard(context, 'السنة $g ابتدائي', '📘', 'دروس وتمارين جميع المواد', () {
          store.setGrade(g);
          Navigator.push(context, MaterialPageRoute(builder: (_) => GradePage(grade: g)));
        })),
      ],
    ));
  }
}

class SchoolLesson {
  final String title, explanation, language;
  final List<String> exercises;
  final String visual;
  const SchoolLesson(this.title, this.explanation, this.exercises, {this.language = 'ar-DZ', this.visual = '📚'});
}

class SchoolSubject {
  final String name, emoji;
  final Color color;
  final String language;
  final List<SchoolLesson> lessons;
  const SchoolSubject(this.name, this.emoji, this.color, this.lessons, {this.language = 'ar-DZ'});
}

List<SchoolSubject> subjectsForGrade(int g) {
  final ar = <SchoolLesson>[
    const SchoolLesson('أقرأ وأفهم', 'اقرأ النص بتركيز، ثم استخرج الفكرة العامة والشخصيات والأحداث.', ['اكتب جملة تلخص النص.', 'استخرج كلمتين جديدتين واشرح معناهما.'], visual: '📖'),
    const SchoolLesson('الحروف والكلمات', 'تتكون الكلمات من حروف مرتبة. غيّر ترتيب الحروف لتكوين كلمات مفيدة.', ['اكتب خمس كلمات تبدأ بحرف م.', 'كوّن جملة من ست كلمات.'], visual: '🔤'),
    const SchoolLesson('الجملة الاسمية والفعلية', 'الجملة الاسمية تبدأ باسم، والجملة الفعلية تبدأ بفعل.', ['اكتب جملتين اسميتين.', 'اكتب جملتين فعليتين وحدد الفعل.'], visual: '✍️'),
    const SchoolLesson('المفرد والمثنى والجمع', 'المفرد يدل على واحد، والمثنى على اثنين، والجمع على أكثر من اثنين.', ['حوّل كلمة كتاب إلى المثنى والجمع.', 'اكتب ثلاثة أمثلة من عندك.'], visual: '📚'),
    const SchoolLesson('الفاعل والمفعول به', 'الفاعل من قام بالفعل، والمفعول به من وقع عليه الفعل.', ['حلل: زرع الفلاح الشجرة.', 'اكتب جملة وحدد الفاعل والمفعول.'], visual: '🌳'),
    const SchoolLesson('التعبير الكتابي', 'رتب أفكارك: مقدمة قصيرة، أحداث مترابطة، ثم خاتمة.', ['اكتب فقرة عن مدرستك.', 'صف يوماً جميلاً في خمسة أسطر.'], visual: '📝'),
  ];
  final math = <SchoolLesson>[
    const SchoolLesson('الجمع', 'الجمع هو ضم كميات إلى بعضها. استعمل الرسم أو العد للتحقق.', ['27 + 16 = ؟', '145 + 238 = ؟', 'احسب مجموع 39 و 48 و 12.'], visual: '➕'),
    const SchoolLesson('الطرح', 'الطرح يعني إزالة كمية أو إيجاد الفرق بين عددين.', ['52 - 19 = ؟', '300 - 147 = ؟', 'كان معك 85 ديناراً وأنفقت 27. كم بقي؟'], visual: '➖'),
    const SchoolLesson('الضرب', 'الضرب جمع متكرر لمقادير متساوية.', ['7 × 8 = ؟', '14 × 6 = ؟', 'في 9 علب، 12 قلماً في كل علبة. احسب الكل.'], visual: '✖️'),
    const SchoolLesson('القسمة', 'القسمة توزيع متساوٍ أو تجميع في مجموعات متساوية.', ['72 ÷ 8 = ؟', '156 ÷ 12 = ؟', 'وزع 96 قطعة على 6 أطفال بالتساوي.'], visual: '➗'),
    const SchoolLesson('الأعداد والمراتب', 'لكل رقم قيمة بحسب موضعه: آحاد، عشرات، مئات، آلاف.', ['فكك العدد 4 582.', 'اكتب العدد السابق واللاحق لـ 999.', 'رتب 305 و 350 و 503 تصاعدياً.'], visual: '🔢'),
    const SchoolLesson('الكسور', 'الكسر يعبّر عن جزء من كل متساوٍ. المقام عدد الأجزاء والبسط الأجزاء المختارة.', ['ما نصف 18؟', 'قارن بين 1/2 و 1/4.', 'ارسم مستطيلاً يمثل ثلاثة أرباعه.'], visual: '🍕'),
    const SchoolLesson('القياس', 'نقيس الطول بالمتر والسنتيمتر، والكتلة بالكيلوغرام، والسعة باللتر.', ['حوّل 3 m إلى cm.', 'كم سنتيمتراً في 2 m و 35 cm؟', 'اختر وحدة مناسبة لقياس كتلة حقيبة.'], visual: '📏'),
    const SchoolLesson('الهندسة', 'الأشكال الهندسية لها خصائص مثل الأضلاع والرؤوس والزوايا.', ['كم ضلعاً للمضلع السداسي؟', 'ارسم مستطيلاً وحدد زواياه.', 'احسب محيط مربع ضلعه 7 cm.'], visual: '📐'),
    const SchoolLesson('المسائل المركبة', 'اقرأ المسألة، حدد المعطيات والمطلوب، ثم اختر العملية المناسبة بنفسك.', ['اشترت مدرسة 8 صناديق، في كل صندوق 24 دفتراً. وزعت 75 دفتراً. كم بقي؟', 'قطع مسافر 135 km صباحاً و 87 km مساءً. احسب المسافة الكلية.'], visual: '🧠'),
  ];
  final science = <SchoolLesson>[
    const SchoolLesson('النبات ونموه', 'يحتاج النبات إلى الماء والضوء والهواء وتربة مناسبة لينمو.', ['اذكر مراحل نمو نبتة من بذرة.', 'صمم تجربة لمعرفة أثر الضوء على النبات.'], visual: '🌱'),
    const SchoolLesson('الماء في الطبيعة', 'يتبخر الماء بالحرارة ثم يتكاثف ويعود إلى الأرض على شكل هطول.', ['اشرح دورة الماء بأسهم.', 'لماذا تجف الملابس تحت الشمس؟'], visual: '💧'),
    const SchoolLesson('الحواس الخمس', 'تساعدنا العين والأذن والأنف واللسان والجلد على اكتشاف العالم.', ['اربط كل حاسة بعضوها.', 'كيف نحمي السمع؟'], visual: '👁️'),
    const SchoolLesson('المادة وحالاتها', 'توجد المادة في حالات صلبة وسائلة وغازية، وقد تتغير بالتسخين والتبريد.', ['صنف الثلج والماء وبخار الماء.', 'اذكر مثالاً لتحول من سائل إلى غاز.'], visual: '🧊'),
    const SchoolLesson('الكهرباء والسلامة', 'الدائرة الكهربائية البسيطة تحتاج إلى مصدر طاقة وأسلاك وعنصر مستهلك. لا تلمس الكهرباء المنزلية.', ['ما وظيفة البطارية؟', 'اذكر ثلاث قواعد للسلامة الكهربائية.'], visual: '💡'),
    const SchoolLesson('البيئة والتوازن', 'تتفاعل الكائنات الحية مع محيطها، ويساعد الحفاظ على البيئة في استمرار الحياة.', ['اقترح ثلاث طرق لتقليل النفايات.', 'ماذا يحدث إذا اختفى نوع من السلسلة الغذائية؟'], visual: '🌍'),
    const SchoolLesson('جسم الإنسان والصحة', 'تعمل أعضاء الجسم معاً. الغذاء المتوازن والنوم والنظافة تدعم الصحة.', ['رتب خطوات غسل اليدين.', 'صنف وجبة صحية من اختيارك.'], visual: '🫀'),
  ];
  final islam = <SchoolLesson>[
    const SchoolLesson('الصدق والأمانة', 'الصدق قول الحقيقة، والأمانة حفظ الحقوق وأداء الواجب.', ['اكتب موقفاً تظهر فيه الأمانة.', 'لماذا يثق الناس بالصادق؟'], visual: '🤝'),
    const SchoolLesson('بر الوالدين', 'نحترم الوالدين ونساعدهما ونتحدث معهما بلطف.', ['اكتب ثلاث صور لبر الوالدين.', 'كيف تعتذر بأدب؟'], visual: '❤️'),
    const SchoolLesson('النظافة', 'النظافة سلوك يومي يحافظ على الجسم والمكان.', ['اكتب عادات تحافظ بها على نظافة القسم.', 'لماذا نغسل أيدينا؟'], visual: '🧼'),
  ];
  final civ = <SchoolLesson>[
    const SchoolLesson('حقوقي وواجباتي', 'لكل طفل حقوق مثل التعليم والحماية، وعليه واجبات مثل احترام الآخرين.', ['اذكر حقين وواجبين.', 'كيف تحترم حق زميلك في التعلم؟'], visual: '⚖️'),
    const SchoolLesson('المواطنة', 'المواطن يشارك بإيجابية ويحافظ على الممتلكات العامة والبيئة.', ['كيف تحافظ على مدرستك؟', 'اكتب سلوكاً يخدم الحي.'], visual: '🏫'),
  ];
  final arts = <SchoolLesson>[
    const SchoolLesson('الألوان والتكوين', 'تمنح الألوان العمل الفني إحساساً، ويمكن ترتيب الأشكال لصنع لوحة متوازنة.', ['ارسم منظراً طبيعياً بثلاثة ألوان.', 'ابتكر زخرفة من أشكال هندسية.'], visual: '🎨'),
    const SchoolLesson('الإيقاع والحركة', 'يتكون الإيقاع من تتابع أصوات أو حركات بنمط متكرر.', ['ابتكر إيقاعاً بالتصفيق.', 'ارسم حركة رياضية تحبها.'], visual: '🎵'),
  ];
  final subjects = <SchoolSubject>[
    SchoolSubject('اللغة العربية', '📚', const Color(0xFFFFEAF0), ar),
    SchoolSubject('الرياضيات', '🧮', const Color(0xFFEAF0FF), math),
    SchoolSubject('التربية العلمية والتكنولوجية', '🔬', const Color(0xFFE6F8F1), science),
    SchoolSubject('التربية الإسلامية', '🌙', const Color(0xFFFFF2DF), islam),
    SchoolSubject('التربية المدنية', '🏛️', const Color(0xFFF0EAFE), civ),
    SchoolSubject('التربية الفنية', '🎨', const Color(0xFFFFEAF4), arts),
  ];
  if (g >= 3) {
    subjects.add(SchoolSubject('اللغة الفرنسية', '🇫🇷', const Color(0xFFEAF1FF), [
      const SchoolLesson('Les salutations', 'Bonjour : صباح الخير. Bonsoir : مساء الخير. Au revoir : إلى اللقاء.', ['Écris trois salutations en français.', 'Présente-toi en deux phrases.'], language: 'fr-FR', visual: '👋'),
      const SchoolLesson('La famille', 'La famille : le père, la mère, le frère, la sœur.', ['Écris quatre mots de la famille.', 'Présente un membre de ta famille.'], language: 'fr-FR', visual: '👨‍👩‍👧'),
      const SchoolLesson('Les nombres', 'Apprends à lire et écrire les nombres en français.', ['Écris les nombres de 1 à 10 en lettres.', 'Calcule: douze + huit.'], language: 'fr-FR', visual: '🔢'),
    ], language: 'fr-FR'));
    subjects.add(SchoolSubject('اللغة الإنجليزية', '🇬🇧', const Color(0xFFE7F8F8), [
      const SchoolLesson('Greetings', 'Hello! Good morning! How are you? I am fine, thank you.', ['Write three greetings.', 'Introduce yourself in English.'], language: 'en-US', visual: '👋'),
      const SchoolLesson('My family', 'Family words: father, mother, brother, sister.', ['Write four family words.', 'Write two sentences about your family.'], language: 'en-US', visual: '👨‍👩‍👧'),
      const SchoolLesson('Numbers and colours', 'Learn number names and colour words in English.', ['Write numbers from one to ten.', 'Name five colours in English.'], language: 'en-US', visual: '🌈'),
    ], language: 'en-US'));
    subjects.add(SchoolSubject('التاريخ والجغرافيا', '🗺️', const Color(0xFFFFF0E5), [
      const SchoolLesson('الزمن والتاريخ', 'يساعدنا الخط الزمني على ترتيب الأحداث من الأقدم إلى الأحدث.', ['رتب ثلاثة أحداث من حياتك زمنياً.', 'ما فائدة دراسة التاريخ؟'], visual: '⏳'),
      const SchoolLesson('الخريطة والاتجاهات', 'الخريطة تمثيل مصغر لمكان، وتساعدنا الجهات الأصلية على تحديد المواقع.', ['ارسم الجهات الأربع.', 'حدد موقع مدرستك بالنسبة إلى منزلك.'], visual: '🧭'),
      const SchoolLesson('الجزائر وطبيعتها', 'تتنوع تضاريس الجزائر بين الساحل والجبال والهضاب والصحراء.', ['اذكر ثلاثة مظاهر طبيعية في الجزائر.', 'صف منطقة جزائرية تعرفها.'], visual: '🇩🇿'),
    ]));
  }
  return subjects;
}

class GradePage extends StatelessWidget {
  final int grade;
  const GradePage({required this.grade, super.key});
  @override
  Widget build(BuildContext context) {
    final subjects = subjectsForGrade(grade);
    return Scaffold(appBar: AppBar(title: Text('السنة $grade ابتدائي')), body: ListView(
      padding: const EdgeInsets.all(17),
      children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF9D7CEB)]), borderRadius: BorderRadius.circular(20)), child: Text('أهلاً بك في السنة $grade! اختر المادة التي تريد اكتشافها.', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
        const SizedBox(height: 15),
        ...subjects.map((s) => _menuCard(context, s.name, s.emoji, '${s.lessons.length} دروس وأنشطة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectPage(grade: grade, subject: s))))),
      ],
    ));
  }
}

Widget _menuCard(BuildContext context, String title, String emoji, String subtitle, VoidCallback onTap) => Card(
  color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: purple.withOpacity(.08))),
  child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7), leading: CircleAvatar(backgroundColor: purple.withOpacity(.10), child: Text(emoji, style: const TextStyle(fontSize: 23))), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: navy)), subtitle: Text(subtitle), trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: purple), onTap: onTap),
);

class SubjectPage extends StatelessWidget {
  final int grade; final SchoolSubject subject;
  const SubjectPage({required this.grade, required this.subject, super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(subject.name)), body: ListView(
    padding: const EdgeInsets.all(17),
    children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: subject.color, borderRadius: BorderRadius.circular(19)), child: Row(children: [Text(subject.emoji, style: const TextStyle(fontSize: 37)), const SizedBox(width: 12), Expanded(child: Text('السنة $grade • ${subject.lessons.length} وحدات تعليمية', style: const TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 16)))])),
      const SizedBox(height: 15),
      ...List.generate(subject.lessons.length, (i) {
        final l = subject.lessons[i];
        final id = 'g${grade}_${subject.name}_$i';
        return _menuCard(context, l.title, l.visual, store.completed.contains(id) ? 'مكتمل ⭐' : 'درس وتطبيقات عملية', () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(grade: grade, subject: subject, lesson: l, lessonId: id))));
      }),
    ],
  ));
}

class LessonPage extends StatefulWidget {
  final int grade; final SchoolSubject subject; final SchoolLesson lesson; final String lessonId;
  const LessonPage({required this.grade, required this.subject, required this.lesson, required this.lessonId, super.key});
  @override
  State<LessonPage> createState() => _LessonPageState();
}
class _LessonPageState extends State<LessonPage> {
  late final List<TextEditingController> controllers;
  bool checked = false;
  @override
  void initState() {
    super.initState();
    controllers = List.generate(widget.lesson.exercises.length, (i) => TextEditingController(text: store.answers['${widget.lessonId}_$i'] ?? ''));
  }
  @override
  void dispose() { for (final c in controllers) { c.dispose(); } super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.lesson.title), actions: [IconButton(onPressed: () => speech.say(widget.lesson.explanation, lang: widget.lesson.language), icon: const Icon(Icons.volume_up_rounded))]),
    body: ListView(padding: const EdgeInsets.all(17), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE9E6FF), Color(0xFFF8E9F2)]), borderRadius: BorderRadius.circular(23)), child: Column(children: [Text(widget.lesson.visual, style: const TextStyle(fontSize: 55)), const SizedBox(height: 9), Text(widget.lesson.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: navy)), const SizedBox(height: 10), Text(widget.lesson.explanation, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.7, color: navy))])),
      const SizedBox(height: 13),
      OutlinedButton.icon(onPressed: () => speech.say(widget.lesson.explanation, lang: widget.lesson.language), icon: const Icon(Icons.headphones_rounded), label: const Text('استمع إلى الشرح')),
      const SizedBox(height: 17),
      const SectionHeading('حان وقت التفكير ✏️', subtitle: 'اكتب إجابتك بنفسك. لن نعرض لك الحل أو خيارات جاهزة.'),
      ...List.generate(widget.lesson.exercises.length, (i) => Container(
        margin: const EdgeInsets.only(bottom: 13), padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: purple.withOpacity(.12))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('السؤال ${i + 1}', style: const TextStyle(color: purple, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(widget.lesson.exercises[i], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: navy, height: 1.5)),
          const SizedBox(height: 9),
          TextField(controller: controllers[i], minLines: 1, maxLines: 4, decoration: InputDecoration(hintText: 'اكتب إجابتك هنا...', filled: true, fillColor: paper, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)), onChanged: (v) => store.storeAnswer('${widget.lessonId}_$i', v)),
        ]),
      )),
      FilledButton.icon(onPressed: () {
        final count = controllers.where((c) => c.text.trim().isNotEmpty).length;
        if (count == 0) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جرّب كتابة إجابتك أولاً 🌱'))); return; }
        store.reward(widget.lessonId);
        setState(() => checked = true);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('أحسنت! حفظنا محاولتك. أجبت عن $count من ${controllers.length} أسئلة. ⭐')));
      }, icon: const Icon(Icons.check_circle_rounded), label: const Text('حفظ محاولتي وإكمال الدرس')),
      if (checked || store.completed.contains(widget.lessonId)) const Padding(padding: EdgeInsets.only(top: 10), child: Text('🌟 عمل رائع! يمكنك العودة لاحقاً لتحسين إجاباتك.', textAlign: TextAlign.center, style: TextStyle(color: turquoise, fontWeight: FontWeight.bold))),
    ]),
  );
}

class LettersPage extends StatefulWidget { const LettersPage({super.key}); @override State<LettersPage> createState() => _LettersPageState(); }
class _LettersPageState extends State<LettersPage> {
  bool english = false;
  int index = 0;
  final arabic = 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي'.split('');
  final latin = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
  @override
  Widget build(BuildContext context) {
    final letters = english ? latin : arabic;
    return Scaffold(appBar: AppBar(title: const Text('عالم الحروف')), body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('العربية'), icon: Text('ع')), ButtonSegment(value: true, label: Text('English'), icon: Text('A'))], selected: {english}, onSelectionChanged: (s) => setState(() { english = s.first; index = 0; })),
      const SizedBox(height: 20),
      Expanded(child: Center(child: Container(width: double.infinity, padding: const EdgeInsets.all(30), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFE8F0), Color(0xFFE9E8FF)]), borderRadius: BorderRadius.circular(28)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(letters[index], style: const TextStyle(fontSize: 110, color: purple, fontWeight: FontWeight.w900)),
        Text(english ? 'Letter ${index + 1} of ${letters.length}' : 'الحرف ${index + 1} من ${letters.length}', style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        FilledButton.icon(onPressed: () => speech.say(letters[index], lang: english ? 'en-US' : 'ar-DZ'), icon: const Icon(Icons.volume_up), label: const Text('استمع إلى الحرف')),
      ])))),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: () => setState(() => index = (index - 1 + letters.length) % letters.length), child: const Text('السابق'))),
        const SizedBox(width: 12),
        Expanded(child: FilledButton(onPressed: () => setState(() { index = (index + 1) % letters.length; if (index == 0) store.reward(english ? 'letters_en' : 'letters_ar'); }), child: const Text('التالي'))),
      ]),
    ])));
  }
}

class NumbersPage extends StatefulWidget { const NumbersPage({super.key}); @override State<NumbersPage> createState() => _NumbersPageState(); }
class _NumbersPageState extends State<NumbersPage> {
  int n = 0; bool english = false;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('عالم الأرقام')), body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
    SwitchListTile(title: const Text('الأرقام بالإنجليزية'), value: english, onChanged: (v) => setState(() => english = v)),
    Expanded(child: Center(child: Container(width: double.infinity, padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: const Color(0xFFE6F6FF), borderRadius: BorderRadius.circular(25)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('$n', style: const TextStyle(fontSize: 100, fontWeight: FontWeight.w900, color: navy)),
      Text(english ? _englishNumber(n) : _arabicNumber(n), style: const TextStyle(fontSize: 23, color: purple, fontWeight: FontWeight.bold)),
      const SizedBox(height: 15),
      FilledButton.icon(onPressed: () => speech.say(english ? _englishNumber(n) : _arabicNumber(n), lang: english ? 'en-US' : 'ar-DZ'), icon: const Icon(Icons.volume_up), label: const Text('استمع')),
    ])))),
    Row(children: [
      Expanded(child: OutlinedButton(onPressed: () => setState(() => n = max(0, n - 1)), child: const Text('− السابق'))),
      const SizedBox(width: 10),
      Expanded(child: FilledButton(onPressed: () => setState(() { n = (n + 1) % 101; if (n == 100) store.reward('numbers_0_100'); }), child: const Text('التالي +'))),
    ]),
  ])));
}

String _englishNumber(int n) {
  const ones = ['zero','one','two','three','four','five','six','seven','eight','nine','ten','eleven','twelve','thirteen','fourteen','fifteen','sixteen','seventeen','eighteen','nineteen'];
  const tens = ['', '', 'twenty','thirty','forty','fifty','sixty','seventy','eighty','ninety'];
  if (n < 20) return ones[n];
  if (n < 100) return '${tens[n ~/ 10]}${n % 10 == 0 ? '' : '-${ones[n % 10]}'}';
  return 'one hundred';
}
String _arabicNumber(int n) {
  const words = ['صفر','واحد','اثنان','ثلاثة','أربعة','خمسة','ستة','سبعة','ثمانية','تسعة','عشرة','أحد عشر','اثنا عشر','ثلاثة عشر','أربعة عشر','خمسة عشر','ستة عشر','سبعة عشر','ثمانية عشر','تسعة عشر'];
  if (n < 20) return words[n];
  if (n == 100) return 'مئة';
  const tens = {20:'عشرون',30:'ثلاثون',40:'أربعون',50:'خمسون',60:'ستون',70:'سبعون',80:'ثمانون',90:'تسعون'};
  if (n % 10 == 0) return tens[n]!;
  return '${words[n % 10]} و${tens[n ~/ 10 * 10]}';
}

class MathPage extends StatefulWidget { const MathPage({super.key}); @override State<MathPage> createState() => _MathPageState(); }
class _MathPageState extends State<MathPage> {
  final random = Random(); final answer = TextEditingController();
  int a = 8, b = 4, result = 12, solved = 0; String op = '+', feedback = 'فكر جيداً ثم اكتب الناتج.';
  @override
  void initState() { super.initState(); _newQuestion(); }
  @override
  void dispose() { answer.dispose(); super.dispose(); }
  void _newQuestion() {
    final operations = ['+', '-', '×', '÷'];
    op = operations[random.nextInt(4)];
    a = random.nextInt(30) + 2; b = random.nextInt(12) + 1;
    if (op == '-') { if (b > a) { final t = a; a = b; b = t; } result = a - b; }
    else if (op == '×') { a = random.nextInt(12) + 2; b = random.nextInt(10) + 2; result = a * b; }
    else if (op == '÷') { a = b * (random.nextInt(10) + 1); result = a ~/ b; }
    else { result = a + b; }
    answer.clear(); feedback = 'حل العملية بنفسك، ثم تحقق من إجابتك.';
  }
  void _check() {
    final v = int.tryParse(answer.text.trim());
    if (v == null) { setState(() => feedback = 'اكتب عدداً صحيحاً أولاً.'); return; }
    if (v == result) {
      solved++; if (solved % 3 == 0) store.reward('math_set_$solved');
      setState(() { feedback = 'إجابة صحيحة! أحسنت يا بطل ⭐'; _newQuestion(); });
      speech.say('أحسنت، إجابة صحيحة', lang: 'ar-DZ');
    } else { setState(() => feedback = 'ليست هذه النتيجة. أعد المحاولة وفكر في العملية.'); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الحساب الذكي')), body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF9B7DEB)]), borderRadius: BorderRadius.circular(24)), child: Column(children: [
      const Text('حل العملية', style: TextStyle(color: Colors.white70, fontSize: 15)),
      const SizedBox(height: 15),
      Text('$a   $op   $b   =   ؟', style: const TextStyle(color: Colors.white, fontSize: 37, fontWeight: FontWeight.w900)),
      const SizedBox(height: 9), Text('التمارين المحلولة: $solved', style: const TextStyle(color: Colors.white)),
    ])),
    const SizedBox(height: 20),
    TextField(controller: answer, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold), decoration: InputDecoration(hintText: 'اكتب الناتج', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none))),
    const SizedBox(height: 12),
    SizedBox(width: double.infinity, child: FilledButton(onPressed: _check, child: const Text('تحقق من إجابتي'))),
    const SizedBox(height: 8), Text(feedback, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
    const Spacer(),
    OutlinedButton.icon(onPressed: () => setState(_newQuestion), icon: const Icon(Icons.refresh), label: const Text('مسألة جديدة')),
  ])));
}

class Animal { final String ar, en, emoji, fact; const Animal(this.ar, this.en, this.emoji, this.fact); }
const animals = [
  Animal('أسد','Lion','🦁','يُسمّى ملك الغابة، ويعيش في مجموعات.'),
  Animal('فيل','Elephant','🐘','يمتلك خرطوماً قوياً وأذنين كبيرتين.'),
  Animal('زرافة','Giraffe','🦒','تملك رقبة طويلة تساعدها على بلوغ أوراق الأشجار.'),
  Animal('دلفين','Dolphin','🐬','حيوان بحري ذكي يتواصل بالأصوات.'),
  Animal('بطريق','Penguin','🐧','طائر لا يطير لكنه سبّاح ماهر.'),
  Animal('سلحفاة','Turtle','🐢','تحمل درعاً يحمي جسمها.'),
  Animal('نحلة','Bee','🐝','تساعد في تلقيح الأزهار وصنع العسل.'),
  Animal('حصان','Horse','🐴','حيوان سريع وقوي.'),
  Animal('قطة','Cat','🐱','تستعمل شواربها لاستشعار محيطها.'),
  Animal('بومة','Owl','🦉','تستطيع الرؤية جيداً في الضوء الخافت.'),
  Animal('جمل','Camel','🐪','يتكيف مع العيش في الصحراء.'),
  Animal('ثعلب','Fox','🦊','حيوان ذكي ذو حواس قوية.'),
  Animal('أرنب','Rabbit','🐰','له أذنان طويلتان ويحب القفز.'),
  Animal('سمكة','Fish','🐠','تتنفس بالخياشيم في الماء.'),
  Animal('فراشة','Butterfly','🦋','تمر بتحول عجيب خلال دورة حياتها.'),
  Animal('دب','Bear','🐻','له جسم قوي ويعيش في بيئات مختلفة.'),
];

class AnimalsPage extends StatelessWidget {
  const AnimalsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مملكة الحيوانات')), body: GridView.builder(
    padding: const EdgeInsets.all(15), itemCount: animals.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11, mainAxisSpacing: 11, childAspectRatio: 1.05),
    itemBuilder: (context, i) { final a = animals[i]; return InkWell(onTap: () => showDialog(context: context, builder: (_) => AlertDialog(title: Text('${a.emoji} ${a.ar}'), content: Text('${a.en}\n\n${a.fact}', textAlign: TextAlign.center), actions: [TextButton(onPressed: () => speech.say('${a.ar}. ${a.fact}'), child: const Text('استمع')), TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))])), child: Container(decoration: BoxDecoration(color: [const Color(0xFFFFF0DF), const Color(0xFFE8F6FF), const Color(0xFFEFF8EA), const Color(0xFFF4EAFE)][i % 4], borderRadius: BorderRadius.circular(19)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(a.emoji, style: const TextStyle(fontSize: 48)), Text(a.ar, style: const TextStyle(fontWeight: FontWeight.w900, color: navy, fontSize: 16)), Text(a.en, style: const TextStyle(color: Colors.black54))]))); },
  ));
}

class ColorsShapesPage extends StatelessWidget {
  const ColorsShapesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final colors = {'أحمر': Colors.red, 'أزرق': Colors.blue, 'أصفر': Colors.amber, 'أخضر': Colors.green, 'بنفسجي': purple, 'برتقالي': orange, 'وردي': pink, 'أسود': Colors.black};
    return Scaffold(appBar: AppBar(title: const Text('الألوان والأشكال')), body: ListView(padding: const EdgeInsets.all(17), children: [
      const SectionHeading('حديقة الألوان'),
      Wrap(spacing: 13, runSpacing: 13, children: colors.entries.map((e) => InkWell(onTap: () => speech.say(e.key), child: Column(children: [Container(width: 65, height: 65, decoration: BoxDecoration(color: e.value, borderRadius: BorderRadius.circular(18))), const SizedBox(height: 5), Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold))]))).toList()),
      const SizedBox(height: 25), const SectionHeading('أشكال هندسية'),
      const Wrap(spacing: 18, runSpacing: 20, children: [
        _ShapeTile('دائرة','🔵'), _ShapeTile('مربع','🟪'), _ShapeTile('مثلث','🔺'), _ShapeTile('مستطيل','▭'), _ShapeTile('نجمة','⭐'), _ShapeTile('قلب','❤️'),
      ]),
    ]));
  }
}
class _ShapeTile extends StatelessWidget { final String name, icon; const _ShapeTile(this.name,this.icon); @override Widget build(BuildContext context) => SizedBox(width: 90, child: Column(children: [Text(icon, style: const TextStyle(fontSize: 42)), Text(name, style: const TextStyle(fontWeight: FontWeight.bold))])); }

class Story { final String title, moral; final List<String> pages, pictures; const Story(this.title,this.pages,this.pictures,this.moral); }
const stories = [
  Story('ليلى والبذرة الصغيرة',['وجدت ليلى بذرة صغيرة قرب الحديقة. قررت أن تمنحها فرصة لتنمو.','وضعت البذرة في التراب، وسقتها قليلاً كل صباح، وتركتها في مكان تصله أشعة الشمس.','بعد أيام ظهرت نبتة خضراء. فرحت ليلى، وتعلمت أن الأشياء الجميلة تحتاج إلى صبر ورعاية.'],['👧🏻🌰','🪴💧☀️','🌱🌼'],'الصبر والعناية يصنعان نتائج جميلة.'),
  Story('الأرنب الذي تعلّم التعاون',['كان أرنب صغير يحاول جمع الجزر وحده، لكنه لم يستطع حمل السلة الكبيرة.','طلب مساعدة أصدقائه، فجاء السنجاب والسلحفاة والعصفور. تعاونوا وتقاسموا العمل.','عاد الجميع سعداء، واكتشف الأرنب أن العمل الجماعي يجعل المهمة أسهل.'],['🐰🥕','🐿️🐢🐦','🐰🧺🌟'],'التعاون قوة، وطلب المساعدة ليس ضعفاً.'),
  Story('رحلة قطرة ماء',['كانت قطرة ماء تعيش في البحر، ثم سخّنتها الشمس فتحولت إلى بخار وصعدت إلى السماء.','برد البخار وتجمع في سحابة، ثم نزل مطراً فوق الجبال والحقول.','جرت القطرة في جدول وعادت إلى البحر، لتبدأ رحلتها من جديد.'],['🌊💧','☀️☁️','🌧️🏞️'],'الماء نعمة، ويجب المحافظة عليه.'),
  Story('سامي والكتاب العجيب',['دخل سامي مكتبة المدرسة واختار كتاباً عن الفضاء. فتح الصفحة الأولى فتخيل نفسه بين النجوم.','قرأ عن الكواكب والقمر، ورسم المجموعة الشمسية في دفتره.','في اليوم التالي شارك ما تعلمه مع زملائه، وشجعهم على القراءة.'],['👦📚','🚀🪐','🧑‍🤝‍🧑🌞'],'القراءة تفتح أبواب المعرفة والخيال.'),
  Story('العصفور والنافذة',['سمع طفل عصفوراً يغرّد قرب نافذته، فاقترب بهدوء حتى لا يخيفه.','وضع قليلاً من الماء في إناء آمن، وراقب العصفور من بعيد.','عاد العصفور كل صباح، وأصبح الطفل أكثر اهتماماً بالطبيعة.'],['🐦🪟','💧🌿','🐦🌞'],'الرفق بالحيوان واحترام الطبيعة.'),
  Story('مدينة بلا نفايات',['لاحظت مريم أن ساحة الحي مليئة بالأوراق والأكياس. اقترحت على أصدقائها حملة تنظيف.','فرز الأطفال النفايات، ووضعوا الورق والبلاستيك في حاويات مناسبة.','أصبحت الساحة نظيفة، وزرعوا شجيرات صغيرة ليحافظوا عليها.'],['🏙️🗑️','🧤♻️','🌳✨'],'المحافظة على البيئة مسؤولية الجميع.'),
  Story('المفتاح المفقود',['وجد أمين مفتاحاً في ساحة المدرسة، ولم يعرف صاحبه.','أخذه إلى المشرف وأخبره بمكان العثور عليه، بدلاً من الاحتفاظ به.','عاد المفتاح إلى صاحبه وشكر أميناً على أمانته.'],['🧒🔑','🏫👨‍🏫','😊🤝'],'الأمانة خلق جميل.'),
  Story('نجمة فوق الصحراء',['في ليلة صافية، جلس طفل مع جده في الصحراء يتأملان السماء.','أشار الجد إلى النجوم وشرح أن العلماء يدرسونها بالتلسكوبات.','قرر الطفل أن يتعلم العلوم ليكتشف أسرار الكون.'],['🏜️🌌','👴🔭','🌟🚀'],'الفضول وحب التعلم بداية الاكتشاف.'),
  Story('مغامرة في الغابة',['انطلق ثلاثة أصدقاء في نزهة مع أسرهم، والتزموا بالبقاء في المسار الآمن.','شاهدوا آثار أقدام وطيوراً وأشجاراً متنوعة، وسجلوا ملاحظاتهم في دفتر.','عادوا دون إيذاء أي كائن، وتعلموا أن الملاحظة تحترم الطبيعة.'],['🌲🥾','🐾🦜','📓🌳'],'اكتشف الطبيعة دون الإضرار بها.'),
  Story('الساعة التي لا تتوقف',['كانت نور تتأخر عن المدرسة لأنها لا تستعد في الوقت المناسب.','صنعت جدولاً بسيطاً: تجهيز الحقيبة مساءً، والنوم مبكراً، والاستيقاظ في موعد ثابت.','أصبحت تصل بهدوء، ووجدت وقتاً للقراءة واللعب أيضاً.'],['⏰👧','🎒📋','🏫😊'],'تنظيم الوقت يساعدنا على النجاح.'),
];

class StoriesPage extends StatelessWidget {
  const StoriesPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مكتبتي المصوّرة')), body: GridView.builder(
    padding: const EdgeInsets.all(15), itemCount: stories.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .88),
    itemBuilder: (context, i) => InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StoryReader(story: stories[i], index: i))), child: Container(decoration: BoxDecoration(color: [const Color(0xFFFFEAF0), const Color(0xFFE8F4FF), const Color(0xFFEAF8EF), const Color(0xFFFFF1DF)][i % 4], borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.all(12), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(stories[i].pictures.first, style: const TextStyle(fontSize: 40)), const SizedBox(height: 9), Text(stories[i].title, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), const SizedBox(height: 5), const Text('افتح الكتاب ←', style: TextStyle(color: purple, fontSize: 11, fontWeight: FontWeight.bold))]))),
  ));
}
class StoryReader extends StatefulWidget { final Story story; final int index; const StoryReader({required this.story, required this.index, super.key}); @override State<StoryReader> createState() => _StoryReaderState(); }
class _StoryReaderState extends State<StoryReader> {
  int page = 0;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('قارئ القصص')), body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
    Expanded(child: Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFF0E4), Color(0xFFF0EAFE)]), borderRadius: BorderRadius.circular(25), border: Border.all(color: orange.withOpacity(.3), width: 2)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(widget.story.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 25), Text(widget.story.pictures[page], style: const TextStyle(fontSize: 68)),
      const SizedBox(height: 25), Text(widget.story.pages[page], textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, height: 1.8, color: navy)),
      const SizedBox(height: 20), Text('الصفحة ${page + 1} / ${widget.story.pages.length}', style: const TextStyle(color: purple, fontWeight: FontWeight.bold)),
    ]))),
    const SizedBox(height: 13),
    Row(children: [
      Expanded(child: OutlinedButton(onPressed: page > 0 ? () => setState(() => page--) : null, child: const Text('السابق'))),
      const SizedBox(width: 9),
      Expanded(child: OutlinedButton.icon(onPressed: () => speech.say(widget.story.pages[page]), icon: const Icon(Icons.volume_up), label: const Text('استمع'))),
      const SizedBox(width: 9),
      Expanded(child: FilledButton(onPressed: () { if (page < widget.story.pages.length - 1) { setState(() => page++); } else { store.reward('story_${widget.index}'); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أكملت القصة! ⭐'))); } }, child: Text(page == widget.story.pages.length - 1 ? 'أنهيت' : 'التالي'))),
    ]),
    if (page == widget.story.pages.length - 1) Padding(padding: const EdgeInsets.only(top: 9), child: Text('العبرة: ${widget.story.moral}', textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.bold))),
  ])));
}



/// تجربة تفاعلية: الطفل يزرع البذرة ويسقيها ويوفر لها الضوء بلمس الشاشة.
class PlantGrowthPage extends StatefulWidget {
  const PlantGrowthPage({super.key});
  @override
  State<PlantGrowthPage> createState() => _PlantGrowthPageState();
}

class _PlantGrowthPageState extends State<PlantGrowthPage> {
  bool planted = false;
  bool sunlight = false;
  int waterDrops = 0;
  bool completed = false;

  int get stage {
    if (!planted) return 0;
    if (waterDrops == 0) return 1;
    if (waterDrops == 1 && !sunlight) return 2;
    if (waterDrops == 1 && sunlight) return 3;
    if (waterDrops == 2 && sunlight) return 4;
    if (waterDrops == 3 && sunlight) return 5;
    return 6;
  }

  String get plantEmoji => const ['🌰', '🌰', '🌱', '🌱', '🌿', '🪴', '🌻'][stage];
  String get instruction {
    if (!planted) return 'المهمة الأولى: اضغط على التربة لزراعة البذرة.';
    if (waterDrops == 0) return 'أحسنت! اسحب قطرة الماء إلى التربة لتسقي البذرة.';
    if (waterDrops == 1 && !sunlight) return 'البذرة شربت الماء. اضغط على الشمس لتوفير الضوء.';
    if (waterDrops == 1 && sunlight) return 'الآن اسقِ البذرة مرة أخرى، واسحب القطرة إلى التربة.';
    if (waterDrops == 2 && sunlight) return 'بدأت النبتة بالنمو! اسقها مرة أخرى لتكبر.';
    if (waterDrops == 3 && sunlight) return 'رائع! نمت النبتة وظهرت أوراقها. اسقها لتزهر.';
    return 'لقد أزهرت نبتتك! أنت عالم صغير بارع.';
  }

  void _plant() {
    if (planted) return;
    setState(() => planted = true);
    speech.say('لقد زرعت البذرة. الآن اعتن بها.');
  }

  void _water() {
    if (!planted || waterDrops >= 4) return;
    setState(() => waterDrops++);
    if (waterDrops >= 4 && sunlight && !completed) {
      completed = true;
      store.reward('science_plant_interactive');
      store.reward('science_3');
      speech.say('أحسنت! نمت نبتتك وأزهرت. لقد تعلمت أن النبات يحتاج إلى الماء والضوء.');
    } else {
      speech.say('وصل الماء إلى البذرة. تابع ملاحظتك.');
    }
  }

  void _sun() {
    if (!planted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ازرع البذرة أولاً.')),
      );
      return;
    }
    if (!sunlight) {
      setState(() => sunlight = true);
      speech.say('وصل ضوء الشمس إلى النبتة.');
    } else {
      setState(() => sunlight = false);
      speech.say('أبعدت ضوء الشمس. لاحظ أهمية الضوء للنبات.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (waterDrops + (sunlight ? 1 : 0) + (planted ? 1 : 0)) / 6;
    return Scaffold(
      appBar: AppBar(title: const Text('مغامرة نمو النبات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFE2F8E9), Color(0xFFE5F3FF)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text('🌱 كن بستانياً صغيراً!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
                const SizedBox(height: 8),
                const Text('نفّذ المهام بيدك وشاهد كيف تنمو النبتة.', textAlign: TextAlign.center, style: TextStyle(color: navy)),
                const SizedBox(height: 18),
                SizedBox(
                  height: 205,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        bottom: 8, left: 8, right: 8,
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF9A633E),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(color: const Color(0xFF75472E), width: 3),
                          ),
                        ),
                      ),
                      if (sunlight)
                        const Positioned(top: 2, right: 24, child: Text('☀️', style: TextStyle(fontSize: 48)))
                      else
                        const Positioned(top: 2, right: 24, child: Text('🌤️', style: TextStyle(fontSize: 43))),
                      if (planted)
                        Positioned(
                          bottom: 46,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 500),
                            transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                            child: Text(plantEmoji, key: ValueKey(stage), style: const TextStyle(fontSize: 92)),
                          ),
                        )
                      else
                        Positioned(
                          bottom: 20,
                          child: InkWell(
                            onTap: _plant,
                            borderRadius: BorderRadius.circular(30),
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Text('🫘', style: TextStyle(fontSize: 48)),
                            ),
                          ),
                        ),
                      if (planted && waterDrops > 0)
                        Positioned(left: 40, bottom: 75, child: Text(List.filled(waterDrops, '💧').join(), style: const TextStyle(fontSize: 17))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(instruction, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, color: navy, height: 1.5)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 10, backgroundColor: Colors.white, color: turquoise),
                ),
                const SizedBox(height: 5),
                Text('تقدم المغامرة: ${(progress.clamp(0.0, 1.0) * 100).round()}%', style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('أدوات البستاني', style: TextStyle(fontSize: 19, color: navy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PlantAction(
                  emoji: '🫘', label: planted ? 'تمت الزراعة' : 'ازرع البذرة',
                  color: const Color(0xFFFFF0D9), enabled: !planted, onTap: _plant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DragTarget<String>(
                  onWillAcceptWithDetails: (details) => details.data == 'water' && planted && waterDrops < 4,
                  onAcceptWithDetails: (_) => _water(),
                  builder: (context, candidates, rejects) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
                    decoration: BoxDecoration(
                      color: candidates.isNotEmpty ? const Color(0xFFBDEFE7) : const Color(0xFFE2F4FF),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: turquoise, width: candidates.isNotEmpty ? 3 : 1),
                    ),
                    child: Column(children: [
                      const Text('🪴', style: TextStyle(fontSize: 34)),
                      const SizedBox(height: 4),
                      const Text('اسقِ النبتة', style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
                      Text('$waterDrops / 4', style: const TextStyle(color: navy)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PlantAction(
                  emoji: sunlight ? '🌞' : '☀️',
                  label: sunlight ? 'أوقف الضوء' : 'وفّر الضوء',
                  color: const Color(0xFFFFF7D9), enabled: planted, onTap: _sun,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: Draggable<String>(
              data: 'water',
              feedback: Material(color: Colors.transparent, child: Text('💧', style: const TextStyle(fontSize: 58))),
              childWhenDragging: Opacity(opacity: .35, child: _waterDropButton()),
              child: _waterDropButton(),
            ),
          ),
          const SizedBox(height: 8),
          const Text('اسحب قطرة الماء وأسقطها فوق بطاقة «اسقِ النبتة».', textAlign: TextAlign.center, style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          _infoBlock('🧠 فكّر مثل العلماء', 'ماذا يحدث إذا لم تحصل النبتة على الماء؟ وماذا لو وضعتها في مكان مظلم؟ جرّب تغيير الضوء ولاحظ الفرق.'),
          _infoBlock('📒 سجل اكتشافك', 'تحتاج النباتات عادةً إلى الماء والضوء والهواء والمواد الموجودة في التربة لتنمو. تختلف حاجات النباتات حسب نوعها وبيئتها.'),
          if (completed)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFE2F8E9), borderRadius: BorderRadius.circular(18)),
              child: const Text('🏆 أحسنت! أكملت رحلة نمو النبات وحصلت على نجومك.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() { planted = false; sunlight = false; waterDrops = 0; completed = false; }),
            icon: const Icon(Icons.refresh), label: const Text('ابدأ التجربة من جديد'),
          ),
        ],
      ),
    );
  }

  Widget _waterDropButton() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    decoration: BoxDecoration(color: const Color(0xFFE4F3FF), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.lightBlue)),
    child: const Row(mainAxisSize: MainAxisSize.min, children: [
      Text('💧', style: TextStyle(fontSize: 32)),
      SizedBox(width: 8),
      Text('قطرة ماء', style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
    ]),
  );
}

class _PlantAction extends StatelessWidget {
  final String emoji, label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;
  const _PlantAction({required this.emoji, required this.label, required this.color, required this.enabled, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: enabled ? onTap : null,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 7),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 34)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, color: navy.withOpacity(enabled ? 1 : .45), fontSize: 12)),
      ]),
    ),
  );
}

class ScienceExperiment { final String title, question, steps, observation, conclusion, emoji; const ScienceExperiment(this.title,this.question,this.steps,this.observation,this.conclusion,this.emoji); }
const experiments = [
  ScienceExperiment('الفلفل والصابون','ماذا يحدث عندما يلامس الصابون ماءً يحتوي على فلفل؟','ضع ماءً في طبق مسطح، وانثر قليلاً من الفلفل على السطح. المس الماء بعود قطني عليه نقطة صابون.', 'يتحرك الفلفل مبتعداً عن موضع الصابون.', 'الصابون يغيّر التوتر السطحي للماء. لا تضع الخليط في العين أو الفم.','🧼'),
  ScienceExperiment('ظل الشمس','هل يتغير طول الظل خلال اليوم؟','ضع جسماً ثابتاً في مكان آمن ومفتوح. لاحظ ظله في أوقات مختلفة دون النظر إلى الشمس.', 'يتغير اتجاه الظل وطوله مع تغير موقع الشمس الظاهري.', 'يتكون الظل عندما يحجب الجسم الضوء.','☀️'),
  ScienceExperiment('ذوبان الثلج','أين يذوب الثلج أسرع؟','ضع مكعبين صغيرين في طبقين، أحدهما في مكان دافئ معتدل والآخر في مكان أبرد بإشراف بالغ.', 'قد يذوب المكعب في المكان الأدفأ أسرع.', 'تؤثر درجة الحرارة في سرعة الذوبان.','🧊'),
  ScienceExperiment('بذرة تنبت','ما الذي تحتاجه البذرة لتبدأ النمو؟','ضع حبوب فاصولياء على قطن رطب داخل وعاء شفاف. حافظ على رطوبة القطن وراقبها أياماً.', 'قد يظهر الجذر أولاً ثم الساق والأوراق.', 'تحتاج البذرة إلى الماء والظروف المناسبة للإنبات.','🌱'),
  ScienceExperiment('المغناطيس','هل تجذب جميع المواد بالمغناطيس؟','قرّب مغناطيساً من أشياء آمنة مختلفة مثل مشبك حديدي وورق وخشب وبلاستيك.', 'تنجذب بعض المواد الحديدية ولا تنجذب مواد أخرى.', 'المغناطيس يجذب مواد محددة مثل الحديد.','🧲'),
  ScienceExperiment('قوس قزح','كيف نرى ألوان الضوء؟','في مكان مناسب، وجّه ضوء الشمس إلى قرص مدمج قديم أو استعمل منشوراً تعليمياً بإشراف بالغ.', 'قد تظهر ألوان متعددة على سطح قريب.', 'يمكن للضوء الأبيض أن يتحلل إلى ألوانه.','🌈'),
  ScienceExperiment('الهواء يشغل حيزاً','هل يوجد هواء داخل كأس يبدو فارغاً؟','اقلب كأساً جافاً وادفعه عمودياً في وعاء ماء دون إمالته، ثم أخرجه.', 'يبقى داخل الكأس جزء جاف لأن الهواء يشغل الحيز.', 'الهواء مادة تشغل حيزاً رغم أننا لا نراه.','💨'),
  ScienceExperiment('طفو وغرق','لماذا تطفو بعض الأجسام وتغرق أخرى؟','ضع أشياء منزلية آمنة مختلفة في حوض ماء، بعد أخذ إذن بالغ، وسجل ما يحدث.', 'تطفو بعض الأشياء وتغرق أخرى بحسب خصائصها.', 'الطفو يرتبط بالكثافة وشكل الجسم وقوة دفع الماء.','🚢'),
  ScienceExperiment('تبخر الماء','هل يختفي الماء من طبق مفتوح؟','ضع كمية قليلة من الماء في طبق آمن، وحدد مستوى الماء بقلم على ورقة بجانبه. راقبه أياماً.', 'قد ينخفض مستوى الماء تدريجياً.', 'يتحول جزء من الماء إلى بخار بفعل التبخر.','💧'),
  ScienceExperiment('صوت الاهتزاز','كيف ينتج الصوت؟','شد رباطاً مطاطياً حول علبة فارغة، ثم انقره برفق ولاحظ اهتزازه.', 'يهتز الرباط ونسمع صوتاً.', 'ينتج الصوت عن اهتزاز الأجسام.','🎵'),
  ScienceExperiment('طبقات السوائل','هل تمتزج كل السوائل بالطريقة نفسها؟','بمساعدة بالغ، ضع ماءً وكمية قليلة من الزيت في كأس شفاف ولا ترجّه.', 'قد تتكون طبقتان منفصلتان.', 'الزيت والماء لا يمتزجان بسهولة ويختلفان في الكثافة.','🫗'),
  ScienceExperiment('الورقة والهواء','هل يبطئ الهواء سقوط الورقة؟','أسقط ورقة مسطحة وورقة أخرى مكورة من ارتفاع صغير وآمن.', 'قد تسقط الورقة المكورة أسرع بسبب اختلاف مقاومة الهواء.', 'شكل الجسم ومساحته يؤثران في مقاومة الهواء.','🍃'),
];

class ScienceLabPage extends StatelessWidget {
  const ScienceLabPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مختبر العلوم الصغير')), body: ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1A9C91), Color(0xFF57C9B2)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('🔬 عالم التجارب', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)), Text('لاحظ، توقّع، جرّب بأمان، ثم سجّل ما اكتشفته.', style: TextStyle(color: Colors.white))])),
    const SizedBox(height: 14),
    const Text('تنبيه: نفّذ التجارب بإشراف شخص بالغ. لا تذق المواد ولا تلمس الكهرباء أو النار.', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    ...List.generate(experiments.length, (i) => _menuCard(context, experiments[i].title, experiments[i].emoji, store.completed.contains('science_$i') ? 'اكتُشفت ⭐' : 'سؤال وتجربة وملاحظة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => i == 3 ? const PlantGrowthPage() : ExperimentPage(experiment: experiments[i], index: i))))),
  ]));
}
class ExperimentPage extends StatefulWidget { final ScienceExperiment experiment; final int index; const ExperimentPage({required this.experiment, required this.index, super.key}); @override State<ExperimentPage> createState() => _ExperimentPageState(); }
class _ExperimentPageState extends State<ExperimentPage> {
  final prediction = TextEditingController(); final observation = TextEditingController();
  @override
  void dispose() { prediction.dispose(); observation.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.experiment.title)), body: ListView(padding: const EdgeInsets.all(17), children: [
    Container(height: 145, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE1F8F3), Color(0xFFE8F0FF)]), borderRadius: BorderRadius.circular(22)), child: Center(child: Text(widget.experiment.emoji, style: const TextStyle(fontSize: 80)))),
    const SizedBox(height: 15),
    _infoBlock('🔎 سؤال الباحث', widget.experiment.question),
    _infoBlock('🧪 خطوات التجربة', widget.experiment.steps),
    const Text('قبل التجربة: ماذا تتوقع أن يحدث؟', style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 7),
    TextField(controller: prediction, maxLines: 3, decoration: _inputDecoration('اكتب توقعك...')),
    const SizedBox(height: 13),
    const Text('بعد التجربة: ماذا لاحظت؟', style: TextStyle(fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 7),
    TextField(controller: observation, maxLines: 3, decoration: _inputDecoration('سجّل ملاحظتك...')),
    const SizedBox(height: 14),
    _infoBlock('💡 ماذا نتعلم؟', widget.experiment.conclusion),
    FilledButton.icon(onPressed: () {
      if (prediction.text.trim().isEmpty || observation.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب توقعك وملاحظتك أولاً.'))); return; }
      store.storeAnswer('science_${widget.index}_prediction', prediction.text);
      store.storeAnswer('science_${widget.index}_observation', observation.text);
      store.reward('science_${widget.index}');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ دفتر ملاحظاتك يا عالم! ⭐')));
    }, icon: const Icon(Icons.science), label: const Text('حفظ ملاحظاتي وإكمال التجربة')),
  ]));
}
Widget _infoBlock(String title, String body) => Container(margin: const EdgeInsets.only(bottom: 13), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: turquoise, fontWeight: FontWeight.w900)), const SizedBox(height: 6), Text(body, style: const TextStyle(color: navy, height: 1.6))]));
InputDecoration _inputDecoration(String hint) => InputDecoration(hintText: hint, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none));

class MemoryPage extends StatefulWidget { const MemoryPage({super.key}); @override State<MemoryPage> createState() => _MemoryPageState(); }
class _MemoryPageState extends State<MemoryPage> {
  final values = ['🐶','🐱','🦁','🐸','🐼','🦊','🐶','🐱','🦁','🐸','🐼','🦊'];
  late List<String> cards; final Set<int> open = {}; final Set<int> matched = {}; int moves = 0; bool busy = false;
  @override
  void initState() { super.initState(); _shuffle(); }
  void _shuffle() { cards = List<String>.from(values)..shuffle(); open.clear(); matched.clear(); moves = 0; }
  Future<void> _tap(int i) async {
    if (busy || matched.contains(i) || open.contains(i) || open.length == 2) return;
    setState(() => open.add(i));
    if (open.length == 2) {
      moves++; busy = true; final pair = open.toList();
      await Future.delayed(const Duration(milliseconds: 650));
      if (cards[pair[0]] == cards[pair[1]]) { matched.addAll(pair); if (matched.length == cards.length) store.reward('memory_complete'); }
      open.clear(); busy = false;
      if (mounted) setState(() {});
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تحدي الذاكرة')), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
    Text('الحركات: $moves   •   الأزواج: ${matched.length ~/ 2} / 6', style: const TextStyle(fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 12),
    Expanded(child: GridView.builder(itemCount: cards.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10), itemBuilder: (context, i) => InkWell(onTap: () => _tap(i), child: AnimatedContainer(duration: const Duration(milliseconds: 180), decoration: BoxDecoration(color: matched.contains(i) ? const Color(0xFFDDF7EC) : open.contains(i) ? const Color(0xFFE9E6FF) : purple, borderRadius: BorderRadius.circular(17)), child: Center(child: Text(open.contains(i) || matched.contains(i) ? cards[i] : '❔', style: const TextStyle(fontSize: 35))))))),
    if (matched.length == cards.length) const Text('رائع! أكملت تحدي الذاكرة 🏆', style: TextStyle(color: turquoise, fontWeight: FontWeight.w900)),
    FilledButton.icon(onPressed: () => setState(_shuffle), icon: const Icon(Icons.refresh), label: const Text('ابدأ تحدياً جديداً')),
  ])));
}

class SkillsValuesPage extends StatelessWidget {
  const SkillsValuesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final items = [
      ['🧼','النظافة الشخصية','أحافظ على نظافة جسمي وملابسي ومكاني.',['اكتب أربع عادات يومية للنظافة.','صمم جدولاً أسبوعياً للعناية بنظافتك.']],
      ['🤝','التعاون','أستمع إلى زملائي وأشاركهم العمل باحترام.',['اذكر موقفاً تعاونت فيه مع الآخرين.','كيف تتصرف إذا اختلفت مع زميلك؟']],
      ['🛡️','السلامة','أنتبه للطريق والأدوات وأطلب مساعدة الكبير عند الخطر.',['اكتب قواعد عبور الطريق بأمان.','ماذا تفعل عند رؤية سلك كهربائي مكشوف؟']],
      ['💚','حماية البيئة','أقلل النفايات وأحافظ على الماء والنباتات.',['اقترح حملة بيئية في مدرستك.','كيف يمكن إعادة استعمال علبة فارغة؟']],
      ['🎯','تنظيم الوقت','أرتب واجباتي ووقت اللعب والراحة.',['ضع برنامجاً ليوم دراسي متوازن.','ما المهمة التي تبدأ بها بعد العودة من المدرسة؟']],
      ['💡','التفكير والإبداع','أطرح الأسئلة وأبحث عن أكثر من طريقة لفهم المشكلة.',['ابتكر استعمالاً جديداً لعلبة كرتون.','اكتب سؤالاً علمياً تريد اكتشاف إجابته.']],
    ];
    return Scaffold(appBar: AppBar(title: const Text('مهاراتي وقيمي')), body: ListView(padding: const EdgeInsets.all(16), children: items.asMap().entries.map((e) => _menuCard(context, e.value[1] as String, e.value[0] as String, e.value[2] as String, () => Navigator.push(context, MaterialPageRoute(builder: (_) => OpenActivityPage(title: e.value[1] as String, intro: e.value[2] as String, questions: e.value[3] as List<String>, id: 'skill_${e.key}'))))).toList()));
  }
}

class PracticeHubPage extends StatelessWidget {
  const PracticeHubPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مركز المراجعة')), body: ListView(padding: const EdgeInsets.all(17), children: [
    _menuCard(context, 'تدريب الحساب', '🧮', 'عمليات متنوعة دون اختيارات', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MathPage()))),
    _menuCard(context, 'تحدي الذاكرة', '🧩', 'اعثر على الأزواج المتشابهة', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemoryPage()))),
    _menuCard(context, 'تدريب التعبير', '✍️', 'اكتب أفكارك بطريقتك', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OpenActivityPage(title: 'تعبير حر', intro: 'اكتب فقرة منظمة عن موضوع تختاره، وراجع علامات الترقيم.', questions: ['اكتب فقرة من خمسة أسطر عن يوم دراسي جميل.','ما الفكرة الأساسية في فقرتك؟'], id: 'free_writing')))),
  ]));
}

class OpenActivityPage extends StatefulWidget {
  final String title, intro, id; final List<String> questions;
  const OpenActivityPage({required this.title, required this.intro, required this.questions, required this.id, super.key});
  @override State<OpenActivityPage> createState() => _OpenActivityPageState();
}
class _OpenActivityPageState extends State<OpenActivityPage> {
  late List<TextEditingController> cs;
  @override
  void initState() { super.initState(); cs = List.generate(widget.questions.length, (i) => TextEditingController(text: store.answers['${widget.id}_$i'] ?? '')); }
  @override
  void dispose() { for (final c in cs) { c.dispose(); } super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.title)), body: ListView(padding: const EdgeInsets.all(17), children: [
    _infoBlock('🌟 مهمتك', widget.intro),
    ...List.generate(widget.questions.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.questions[i], style: const TextStyle(fontWeight: FontWeight.w900, color: navy)), const SizedBox(height: 7), TextField(controller: cs[i], minLines: 2, maxLines: 5, decoration: _inputDecoration('اكتب إجابتك...'), onChanged: (v) => store.storeAnswer('${widget.id}_$i', v))]))),
    FilledButton(onPressed: () { if (cs.every((c) => c.text.trim().isEmpty)) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ابدأ بكتابة أفكارك أولاً.'))); return; } store.reward(widget.id); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ عملك. أحسنت! ⭐'))); }, child: const Text('حفظ عملي')),
  ]));
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) => Scaffold(appBar: AppBar(title: const Text('إنجازاتي وتقدمي')), body: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF9D7BEA)]), borderRadius: BorderRadius.circular(22)), child: Column(children: [const Text('🏆', style: TextStyle(fontSize: 50)), Text('${store.stars} نجمة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 25)), Text('${store.points} نقطة • ${store.completed.length} إنجاز', style: const TextStyle(color: Colors.white))])),
    const SizedBox(height: 17), const SectionHeading('رحلة إنجازاتك'),
    if (store.completed.isEmpty) const Text('لم تبدأ إنجازاتك بعد. اختر درساً أو تجربة لتبدأ رحلتك!'),
    ...store.completed.map((id) => ListTile(leading: const Icon(Icons.verified_rounded, color: turquoise), title: Text(_friendlyId(id)), subtitle: const Text('تم حفظ الإنجاز'), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)), contentPadding: const EdgeInsets.symmetric(horizontal: 12),)),
    const SizedBox(height: 15),
    OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GradePage(grade: 5))), icon: const Icon(Icons.menu_book), label: const Text('استكشف دروس السنة الخامسة')),
  ])));
}
String _friendlyId(String id) {
  if (id.startsWith('science_')) return 'تجربة علمية';
  if (id.startsWith('story_')) return 'قراءة قصة مصوّرة';
  if (id.startsWith('g')) return 'إكمال درس دراسي';
  if (id.startsWith('math')) return 'تحدي الحساب';
  if (id.startsWith('memory')) return 'تحدي الذاكرة';
  return 'نشاط تعليمي';
}

class SettingsPage extends StatefulWidget { const SettingsPage({super.key}); @override State<SettingsPage> createState() => _SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController name;
  @override
  void initState() { super.initState(); name = TextEditingController(text: store.childName); }
  @override
  void dispose() { name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: store, builder: (context, _) => Scaffold(appBar: AppBar(title: const Text('الإعدادات والملف الشخصي')), body: ListView(padding: const EdgeInsets.all(18), children: [
    const Text('بيانات المتعلم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 10),
    TextField(controller: name, decoration: _inputDecoration('اسم الطفل')),
    const SizedBox(height: 12),
    DropdownButtonFormField<int>(value: store.grade, decoration: _inputDecoration('السنة الدراسية'), items: List.generate(5, (i) => DropdownMenuItem(value: i + 1, child: Text('السنة ${i + 1} ابتدائي'))), onChanged: (v) { if (v != null) store.setGrade(v); }),
    const SizedBox(height: 10),
    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تشغيل الصوت'), subtitle: const Text('قراءة الدروس والكلمات'), value: store.sound, onChanged: store.setSound),
    FilledButton(onPressed: () { store.childName = name.text.trim().isEmpty ? 'صديقي' : name.text.trim(); store.save(); store.notifyListeners(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الملف الشخصي.'))); }, child: const Text('حفظ الإعدادات')),
    const SizedBox(height: 20),
    const Text('مدرستي الذكية • إصدار تعليمي', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45)),
  ])));
}
