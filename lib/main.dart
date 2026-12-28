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

  Future<dynamic> getVoices() async => await _tts.getVoices;
  Future<void> setVoice(Map<dynamic, dynamic> voice) async { try { await _tts.setVoice(Map<String, String>.from(voice)); } catch (_) {} }
  Future<void> restoreVoice(String name, String locale) async { if (name.isEmpty || locale.isEmpty) return; try { await _tts.setVoice({'name': name, 'locale': locale}); } catch (_) {} }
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
  String gender = 'غير محدد';
  bool profileReady = false;
  String selectedVoice = '';
  String selectedVoiceLocale = 'ar-DZ';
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
    gender = p.getString('gender') ?? 'غير محدد';
    profileReady = p.getBool('profileReady') ?? false;
    selectedVoice = p.getString('selectedVoice') ?? '';
    selectedVoiceLocale = p.getString('selectedVoiceLocale') ?? 'ar-DZ';
    stars = p.getInt('stars') ?? 0;
    points = p.getInt('points') ?? 0;
    sound = p.getBool('sound') ?? true;
    completed.addAll(p.getStringList('completed') ?? []);
    for (final key in p.getKeys()) {
      if (key.startsWith('answer_')) answers[key.substring(7)] = p.getString(key) ?? '';
    }
    loaded = true;
    speech.enabled = sound;
    await speech.restoreVoice(selectedVoice, selectedVoiceLocale);
    notifyListeners();
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('childName', childName);
    await p.setInt('grade', grade);
    await p.setString('gender', gender);
    await p.setBool('profileReady', profileReady);
    await p.setString('selectedVoice', selectedVoice);
    await p.setString('selectedVoiceLocale', selectedVoiceLocale);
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
  void initState() {
    super.initState();
    store.load().then((_) { if (mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      if (!store.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (!store.profileReady) return const ProfileSetupPage();
      return StageHomePage(key: ValueKey('stage_${store.grade}_${store.childName}'));
    },
  );
}

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});
  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final name = TextEditingController();
  int stage = 1;
  int grade = 1;
  String gender = 'غير محدد';

  @override
  void dispose() { name.dispose(); super.dispose(); }

  List<int> get grades => stage == 1 ? [1, 2] : stage == 2 ? [3, 4] : [5];

  void chooseStage(int value) {
    setState(() { stage = value; grade = grades.first; });
  }

  Future<void> enter() async {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسم الطفل أولاً.')));
      return;
    }
    store.childName = name.text.trim();
    store.grade = grade;
    store.gender = gender;
    store.profileReady = true;
    await store.save();
    store.notifyListeners();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(22), children: [
      const SizedBox(height: 18),
      Container(height: 112, decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFFAA83EC)]), borderRadius: BorderRadius.circular(28)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.school_rounded, color: Colors.white, size: 43), Text('مدرستي الذكية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 25)), Text('لنصنع رحلة تعلم تناسبك', style: TextStyle(color: Colors.white))])),
      const SizedBox(height: 25),
      const Text('أهلاً بك! لنجهز مدرستك الخاصة', style: TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 21)),
      const SizedBox(height: 7),
      const Text('ستظهر لك دروس وقصص وأنشطة طورك وسنتك فقط.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      TextField(controller: name, textInputAction: TextInputAction.next, decoration: _inputDecoration('اسم الطفل')),
      const SizedBox(height: 18),
      const SectionHeading('اختر الطور الدراسي'),
      ...[
        [1, 'الطور الأول', 'السنتان الأولى والثانية', '🌱', const Color(0xFFE7F8F0)],
        [2, 'الطور الثاني', 'السنتان الثالثة والرابعة', '🚀', const Color(0xFFEAF1FF)],
        [3, 'الطور الثالث', 'السنة الخامسة', '🏅', const Color(0xFFFFF1E2)],
      ].map((item) {
        final selected = stage == item[0];
        return Padding(padding: const EdgeInsets.only(bottom: 9), child: InkWell(
          onTap: () => chooseStage(item[0] as int),
          borderRadius: BorderRadius.circular(17),
          child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: item[4] as Color, borderRadius: BorderRadius.circular(17), border: Border.all(color: selected ? purple : Colors.transparent, width: 2)), child: Row(children: [Text(item[3] as String, style: const TextStyle(fontSize: 31)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item[1] as String, style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), Text(item[2] as String, style: const TextStyle(color: Colors.black54, fontSize: 12))])), Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? purple : Colors.black26)])),
        ));
      }),
      const SizedBox(height: 9),
      DropdownButtonFormField<int>(value: grade, decoration: _inputDecoration('السنة الدراسية'), items: grades.map((g) => DropdownMenuItem(value: g, child: Text('السنة $g ابتدائي'))).toList(), onChanged: (v) { if (v != null) setState(() => grade = v); }),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: gender, decoration: _inputDecoration('الشخصية المناسبة'), items: const [DropdownMenuItem(value: 'غير محدد', child: Text('بدون تخصيص')), DropdownMenuItem(value: 'ولد', child: Text('ولد')), DropdownMenuItem(value: 'بنت', child: Text('بنت'))], onChanged: (v) { if (v != null) setState(() => gender = v); }),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: enter, icon: const Icon(Icons.rocket_launch_rounded), label: const Padding(padding: EdgeInsets.symmetric(vertical: 13), child: Text('ابدأ مدرستي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)))),
    ])),
  );
}

class StageHomePage extends StatelessWidget {
  const StageHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final grade = store.grade;
    final stage = grade <= 2 ? 1 : grade <= 4 ? 2 : 3;
    final stageName = stage == 1 ? 'الطور الأول' : stage == 2 ? 'الطور الثاني' : 'الطور الثالث';
    final childAvatar = store.gender == 'ولد' ? '👦' : store.gender == 'بنت' ? '👧' : '👋';
    final currentGradeAchievements = store.completed.where((e) => e.contains('g${grade}_')).length;
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    return Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(17, 12, 17, 28), children: [
      Row(children: [const Icon(Icons.school_rounded, color: purple, size: 36), const SizedBox(width: 9), const Expanded(child: Text('مدرستي الذكية', style: TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w900))), IconButton(onPressed: () => open(const SettingsPage()), icon: const Icon(Icons.settings_rounded, color: navy))]),
      const SizedBox(height: 13),
      Container(padding: const EdgeInsets.all(19), decoration: BoxDecoration(gradient: LinearGradient(colors: stage == 1 ? [const Color(0xFF249B72), const Color(0xFF65C99A)] : stage == 2 ? [const Color(0xFF476FD1), const Color(0xFF8299EA)] : [const Color(0xFFCA8434), const Color(0xFFEAB86D)]), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('مرحباً ${store.childName}! $childAvatar', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)), const SizedBox(height: 5), Text('$stageName • السنة $grade ابتدائي', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Row(children: [_statChip('⭐ ${store.stars}', 'نجمة'), const SizedBox(width: 8), _statChip('🏆 ${store.points}', 'نقطة'), const SizedBox(width: 8), _statChip('📚 $currentGradeAchievements', 'إنجاز')])])),
      const SizedBox(height: 19),
      const SectionHeading('موادي الدراسية', subtitle: 'محتوى مخصص لسنتك فقط'),
      ...subjectsForGrade(grade).map((subject) => _menuCard(context, subject.name, subject.emoji, '${subject.lessons.length} دروس وأنشطة للسنة $grade', () => open(SubjectPage(grade: grade, subject: subject)))),
      const SizedBox(height: 9),
      const SectionHeading('مكتبتي وأنشطتي', subtitle: 'أنشطة مناسبة لمرحلتك الدراسية'),
      if (grade <= 2) ...[
        _menuCard(context, 'مرسم الفنان الصغير', '🎨', 'لوّن الرسومات بلمسة إصبعك', () => open(const ColoringPage())),
        if (grade == 1) _menuCard(context, 'عالم الحروف', '🔤', 'أصوات الحروف ومقاطعها', () => open(const LettersPage())),
        _menuCard(context, 'عالم الأرقام', '🔢', 'تدرّب على أعداد سنتك', () => open(NumbersPage(grade: grade))),
        if (grade == 2) _menuCard(context, 'الألوان والأشكال', '🌈', 'اكتشف خصائص الأشكال والألوان', () => open(const ColorsShapesPage())),
        _menuCard(context, 'عالم الحيوانات', '🐾', 'اكتشف أسماء الحيوانات وصفاتها', () => open(const AnimalsPage())),
      ],
      _menuCard(context, 'قصص ${stageName}', '📚', 'كتب مصورة وعبر مناسبة للسنة $grade', () => open(StoriesPage(grade: grade))),
      _menuCard(context, 'مختبر العلوم', '🔬', 'تجارب تناسب مستوى السنة $grade', () => open(ScienceLabPage(grade: grade))),
      _menuCard(context, 'تحدي الحساب', '🧮', 'مسائل تناسب سنتك الدراسية', () => open(MathPage(grade: grade))),
      _menuCard(context, 'تحدي الذاكرة', '🧩', 'درّب ذاكرتك', () => open(MemoryPage(grade: grade))),
      _menuCard(context, 'مهاراتي وقيمي', '🌟', 'مواقف تناسب عمرك', () => open(SkillsValuesPage(grade: grade))),
      _menuCard(context, 'إنجازاتي', '🏆', 'تابع تقدمك في هذه السنة', () => open(const ProgressPage())),
    ])));
  }
  Widget _statChip(String value, String label) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(12)), child: Column(children: [Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11))])));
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
  SchoolLesson L(String title, String explanation, List<String> tasks, String visual, {String language = 'ar-DZ'}) => SchoolLesson(title, explanation, tasks, visual: visual, language: language);
  SchoolSubject S(String name, String emoji, Color color, List<SchoolLesson> lessons, {String language = 'ar-DZ'}) => SchoolSubject(name, emoji, color, lessons, language: language);
  final arabicColor = const Color(0xFFFFEAF0), mathColor = const Color(0xFFEAF0FF), scienceColor = const Color(0xFFE6F8F1);
  if (g == 1) return [
    S('اللغة العربية','📚',arabicColor,[
      L('أتعرف إلى الحروف','أتعرف شكل الحرف وصوته، وأميّز الحروف في كلمات مألوفة.',['اكتب الحرف الذي تسمعه.','ابحث عن حرف ب في ثلاثة أسماء من محيطك.'],'أ'),
      L('أصوات الحركات','الفتحة والضمة والكسرة أصوات قصيرة تساعدنا على قراءة المقاطع.',['اقرأ: بَ، بِ، بُ.','كوّن مقطعين بحرف تختاره.'],'🗣️'),
      L('أركب مقاطع','أجمع المقاطع لأقرأ كلمة بسيطة، ثم أستعملها في جملة.',['ركّب كلمة من مقطعين.','اكتب كلمة وارسُم شيئاً يدل عليها.'],'🔡'),
      L('أكتب اسمي','أتعلم تتبع الحروف وكتابتها باتجاهها الصحيح.',['اكتب اسمك مرتين.','اكتب أول حرف من اسم شخص تحبه.'],'✍️'),
    ]),
    S('الرياضيات','🧮',mathColor,[
      L('أعد من 0 إلى 10','أستعمل العد واحداً واحداً وأربط العدد بكمية الأشياء.',['عدّ أشياء في غرفتك واكتب عددها.','ما العدد الذي يأتي بعد 6؟'],'🔢'),
      L('أقارن الكميات','أستعمل أكثر وأقل ومتساوٍ لمقارنة مجموعتين.',['ارسم مجموعتين مختلفتين وقارن بينهما.','أوجد شيئاً يساوي عدده عدد أصابع يدك.'],'⚖️'),
      L('أجمع حتى 10','الجمع يضم مجموعتين في كمية واحدة.',['4 + 3 = ؟','اجمع 5 أشياء مع شيئين.'],'➕'),
      L('أتعرف إلى الأشكال','ألاحظ الدائرة والمربع والمثلث والمستطيل حولي.',['ابحث عن شكل دائري في البيت.','ارسم بيتاً باستعمال شكلين هندسيين.'],'🔺'),
    ]),
    S('التربية العلمية','🔬',scienceColor,[
      L('أتعرف إلى جسمي','لكل عضو دور؛ العينان للرؤية والأذنان للسمع واليدان للمس.',['اذكر حاسة تستعملها عند سماع جرس.','كيف أحافظ على نظافة أسناني؟'],'👀'),
      L('النبات حولنا','نلاحظ أجزاء النبات: الجذر والساق والأوراق والزهرة.',['راقب نبتة وحدد أجزاءها.','ماذا تحتاج النبتة في حديقتك؟'],'🌱'),
      L('حيوانات وبيئات','تعيش الحيوانات في بيئات مختلفة وتحتاج إلى الغذاء والماء.',['اذكر حيواناً يعيش في الصحراء.','كيف نعامل الحيوانات برفق؟'],'🐾'),
    ]),
    S('التربية الإسلامية','🌙',const Color(0xFFFFF2DF),[
      L('أبدأ بالسلام','أحيّي الآخرين بكلام طيب وأرد التحية بأدب.',['متى أقول السلام عليكم؟','مثّل تحية لصديقك.'],'🤝'),
      L('أحافظ على النظافة','النظافة سلوك حسن في الجسد والملبس والمكان.',['اذكر وقتين نغسل فيهما أيدينا.','رتب أدوات نظافتك.'],'🧼'),
    ]),
    S('التربية المدنية','🏫',const Color(0xFFF0EAFE),[
      L('أنا في القسم','أحترم دوري وأصغي للمعلمة وأحافظ على أدوات القسم.',['كيف أطلب الكلام بأدب؟','اذكر طريقة للمحافظة على كتابك.'],'🏫'),
      L('أسرتي','تتعاون الأسرة ويعامل أفرادها بعضهم باحترام.',['ما عمل منزلي بسيط تستطيع المساعدة فيه؟','ارسم أفراد أسرتك.'],'🏠'),
    ]),
    S('التربية الفنية','🎨',const Color(0xFFFFEAF4),[
      L('ألواني الأولى','أميز الألوان الأساسية وأستعملها في لوحة بسيطة.',['لوّن رسمة بثلاثة ألوان.','اذكر لون شيء في الطبيعة.'],'🖍️'),
      L('خطوط وأشكال','أرسم خطوطاً مستقيمة ومنحنية وأحوّلها إلى أشكال.',['ارسم شمساً بخطوط قصيرة.','اصنع زخرفة من دوائر.'],'🖌️'),
    ]),
  ];
  if (g == 2) return [
    S('اللغة العربية','📚',arabicColor,[
      L('أقرأ جملاً قصيرة','أقرأ جملة كاملة وأفهم معناها من الكلمات والسياق.',['اكتب جملة عن مدرستك.','استخرج اسماً من جملة تؤلفها.'],'📖'),
      L('المذكر والمؤنث','تتغير بعض الكلمات بحسب المذكر والمؤنث.',['اكتب مؤنث: تلميذ، معلم، صغير.','كوّن جملة فيها كلمة مؤنثة.'],'✍️'),
      L('المفرد والجمع','تدل الكلمة المفردة على واحد، والجمع على أكثر من اثنين.',['اجمع: زهرة، قلم، شجرة.','اكتب ثلاثة أشياء تراها في القسم بصيغة الجمع.'],'📚'),
      L('أصف صورة','أصف ما أراه بجمل مرتبة وأستعمل صفات مناسبة.',['صف حديقة في أربعة أسطر.','اختر عنواناً لوصفك.'],'🖼️'),
    ]),
    S('الرياضيات','🧮',mathColor,[
      L('الأعداد إلى 100','أقرأ الأعداد وأمثلها بالعشرات والآحاد.',['فكك 46 إلى عشرات وآحاد.','اكتب العدد السابق لـ 70.'],'🔢'),
      L('الجمع مع الاحتفاظ','أجمع الآحاد ثم العشرات عندما تتجاوز الآحاد عشرة.',['28 + 17 = ؟','احسب 36 + 25 ذهنياً أو بالرسم.'],'➕'),
      L('الطرح','أجد الفرق بين عددين وأتحقق بالجمع.',['54 - 29 = ؟','كان معك 63 قطعة، أعطيت 18. كم بقي؟'],'➖'),
      L('الضرب كمجموعات','أفهم الضرب بوصفه مجموعات متساوية متكررة.',['ارسم 3 مجموعات في كل منها 4 دوائر.','اكتب جمعاً متكرراً يساوي 15.'],'✖️'),
      L('الزمن والنقود','أقرأ الساعة وأستعمل القطع النقدية في مواقف بسيطة.',['كم دقيقة في نصف ساعة؟','كوّن 50 ديناراً بقطع مختلفة.'],'⏰'),
    ]),
    S('التربية العلمية','🔬',scienceColor,[
      L('دورة حياة النبات','تنمو النبتة من بذرة، ثم تظهر الجذور والساق والأوراق.',['رتب مراحل نمو نبتة من ملاحظتك.','سجل تغير بذرة خلال عدة أيام.'],'🌿'),
      L('الماء واستعمالاته','نستعمل الماء للشرب والتنظيف والزراعة ويجب ترشيده.',['اقترح طريقتين لتوفير الماء.','أين نجد الماء في الطبيعة؟'],'💧'),
      L('الضوء والظل','يتكون الظل عندما يعترض جسم مسار الضوء.',['اصنع ظلاً بيدك ولاحظ شكله.','متى يكون الظل طويلاً؟'],'☀️'),
      L('المواد من حولي','أصنف الأشياء بحسب مادتها وملمسها ومرونتها.',['اذكر شيئاً مصنوعاً من الخشب وآخر من المعدن.','كيف نعيد استعمال علبة؟'],'🧱'),
    ]),
    S('التربية الإسلامية','🌙',const Color(0xFFFFF2DF),[
      L('أقول الصدق','الصدق يجعل الناس يثقون بنا ويقوي الصداقة.',['اكتب موقفاً تقول فيه الحقيقة.','كيف تصلح خطأ ارتكبته؟'],'💚'),
      L('أحترم والديّ','أحسن الحديث وأساعد في الأعمال المناسبة لعمري.',['اذكر عملين تساعد بهما أسرتك.','كيف تشكر من يساعدك؟'],'❤️'),
      L('أحافظ على النعمة','أشكر الله على النعم ولا أسرف في الطعام والماء.',['كيف تتجنب تبذير الطعام؟','اذكر نعمة تحافظ عليها.'],'🌾'),
    ]),
    S('التربية المدنية','🏫',const Color(0xFFF0EAFE),[
      L('حقوق الطفل','للطفل حق في التعلم والرعاية واللعب والحماية.',['اذكر حقاً يساعدك في المدرسة.','كيف تحترم حق زميلك؟'],'⚖️'),
      L('قواعد المرور','أعبر من المكان المخصص وأنتبه للإشارات ومرافقة الكبير.',['ارسم إشارة مرور تعرفها.','ما الذي تفعله قبل عبور الطريق؟'],'🚦'),
    ]),
    S('التربية الفنية','🎨',const Color(0xFFFFEAF4),[
      L('مزج الألوان','ينتج عن مزج بعض الألوان ألوان جديدة.',['جرّب مزج لونين على ورقة.','سجل اللون الذي حصلت عليه.'],'🌈'),
      L('أصنع لوحة طبيعية','أرتب عناصر اللوحة في المقدمة والخلفية.',['ارسم منظراً من منطقتك.','أضف تفاصيل صغيرة للوحة.'],'🖼️'),
    ]),
  ];

  final advanced = <SchoolSubject>[
    S('اللغة العربية','📚',arabicColor,[
      L(g == 3 ? 'أفهم النص وأستخرج أفكاره' : g == 4 ? 'أحلل النص وأناقش معناه' : 'أقارن بين الأفكار والحجج في النص',g == 3 ? 'أحدد الفكرة العامة والشخصيات وتسلسل الأحداث.' : g == 4 ? 'أميز الأفكار الأساسية والثانوية وأستدل من النص.' : 'أقارن بين وجهات النظر وأدعم رأيي بعبارات من النص.',['اكتب ملخصاً بأسلوبك.','استخرج مفردات جديدة واستعملها في جمل.'],'📖'),
      L(g == 3 ? 'الجملة الاسمية والفعلية' : g == 4 ? 'المبتدأ والخبر والفاعل' : 'المفاعيل والروابط النحوية',g == 3 ? 'تبدأ الجملة الاسمية باسم والفعلية بفعل.' : g == 4 ? 'أحدد عناصر الجملة وألاحظ أثرها في المعنى.' : 'أتعرف وظائف الكلمات والروابط وأثرها في بناء المعنى.',['حلل ثلاث جمل من إنشائك.','اكتب مثالين مختلفين.'],'✍️'),
      L(g == 3 ? 'المفرد والمثنى والجمع' : g == 4 ? 'الأفعال وأزمنتها' : 'المشتقات وبناء الكلمات',g == 3 ? 'تتغير صيغة الاسم للدلالة على العدد.' : g == 4 ? 'يدل الفعل الماضي على حدث وقع، والمضارع على حدث يتجدد.' : 'تساعدنا بنية الكلمة ومشتقاتها على فهم المعنى وتوسيع التعبير.' ,['أنشئ جدولاً بأمثلة من عندك.','اكتب فقرة تستعمل فيها القاعدة.'],'📝'),
      L(g == 3 ? 'التعبير عن حدث' : 'كتابة فقرة مترابطة','أرتب الأفكار وأستعمل أدوات الربط وعلامات الترقيم.',['اكتب نصاً من فقرتين حول موضوع تختاره.','راجع تسلسل أفكارك.'],'🖊️'),
    ]),
    S('الرياضيات','🧮',mathColor,[
      L(g == 3 ? 'الضرب والقسمة' : g == 4 ? 'العمليات على الأعداد الطبيعية' : 'حل وضعيات مركبة بالأعداد والكسور','أختار العملية المناسبة وأتحقق من النتيجة بالعملية العكسية.',['حل مسألة من الحياة اليومية تتطلب عمليتين.','اشرح كيف تحققت من الناتج.'],'➗'),
      L(g == 3 ? 'الكسور البسيطة' : g == 4 ? 'مقارنة الكسور والأعداد العشرية' : 'الكسور المتكافئة والعمليات عليها','يمثل الكسر أجزاء متساوية من وحدة، ويمكن مقارنة الكسور بطرق مختلفة.',['مثّل كسراً برسم.','قارن بين كسرين مع تفسيرك.'],'🍕'),
      L(g == 3 ? 'القياس والتحويل' : g == 4 ? 'المساحة والمحيط' : 'المساحة والحجم والتحويلات','أختار الوحدة المناسبة وأحسب المحيط أو المساحة وفق المعطيات.',['حل مسألة قياس من محيطك.','ابتكر شكلاً واحسب محيطه.'],'📏'),
      L(g == 3 ? 'الأشكال والزوايا' : g == 4 ? 'المضلعات والتماثل' : 'المجسمات الهندسية وتمثيلها','أصف الأشكال بخصائص الأضلاع والرؤوس والزوايا ومحاور التماثل.',['ارسم شكلاً وحدد خصائصه.','ابحث عن تماثل في البيئة.'],'📐'),
      L(g == 3 ? 'حل المسائل متعددة الخطوات' : 'تنظيم المعطيات وحل المشكلات','أقرأ المطلوب وأرتب المعطيات وأبرر اختيار العمليات.',['حل وضعية تتطلب ثلاث خطوات.','اكتب طريقة ثانية للتحقق.'],'🧠'),
    ]),
    S('التربية العلمية والتكنولوجية','🔬',scienceColor,[
      L(g == 3 ? 'المادة وتحولاتها' : g == 4 ? 'التحولات الفيزيائية للمادة' : 'المخاليط وطرق الفصل','ألاحظ تغير الحالة عند التسخين أو التبريد وأميز التحول عن تكوّن مادة جديدة.',['صنف أمثلة لتحولات فيزيائية.','فسر ما يحدث للثلج عند تركه في مكان دافئ.'],'🧊'),
      L(g == 3 ? 'الدارة الكهربائية' : g == 4 ? 'تركيب الدارة والتحكم فيها' : 'الطاقة والتحويلات الكهربائية','تتطلب الدارة البسيطة مساراً مغلقاً ومصدر طاقة وعنصراً مستهلكاً.',['ارسم دارة بسيطة آمنة.','ما سبب انقطاع المصباح في دارة مفتوحة؟'],'💡'),
      L(g == 3 ? 'التغذية والهضم' : g == 4 ? 'أجهزة الجسم والتوازن الصحي' : 'التنفس والدوران والصحة','تعمل أعضاء الجسم معاً، ويحتاج الجسم إلى غذاء متنوع ونشاط وراحة.',['صمم وجبة متوازنة.','اشرح مسار الغذاء بصورة مبسطة.'],'🫀'),
      L(g == 3 ? 'البيئة والسلاسل الغذائية' : g == 4 ? 'التوازن البيئي والتكيف' : 'الموارد الطبيعية وحمايتها','ترتبط الكائنات في علاقات غذائية وتتأثر بتغير الوسط.',['أنشئ سلسلة غذائية من بيئتك.','توقع أثر اختفاء أحد عناصرها.'],'🌍'),
      L(g == 3 ? 'الضوء والصوت' : 'انتقال الطاقة والظواهر الطبيعية','ينتقل الضوء والصوت بطرق مختلفة ويمكن دراسة الظواهر بالملاحظة والتجربة.',['صمم تجربة آمنة لدراسة الظل.','سجل ملاحظات عن اهتزاز مصدر صوت.'],'🔊'),
    ]),
    S('التربية الإسلامية','🌙',const Color(0xFFFFF2DF),[
      L(g == 3 ? 'الإخلاص في العمل' : 'المسؤولية والإحسان','أحرص على أداء واجباتي بإتقان وأعامل الآخرين بإحسان.',['حلل موقفاً يحتاج إلى أمانة.','اكتب سلوكاً تطبقه يومياً.'],'🤲'),
      L(g == 3 ? 'آداب الحوار' : 'التسامح واحترام الآخرين','أصغي للرأي الآخر وأناقش بأدب دون سخرية أو إساءة.',['اكتب قواعد حوار ناجح.','كيف تتصرف عند الاختلاف؟'],'🕊️'),
    ]),
    S('التربية المدنية','🏛️',const Color(0xFFF0EAFE),[
      L(g == 3 ? 'المؤسسات والخدمات' : 'المواطنة والمشاركة','تسهم المؤسسات في تنظيم المجتمع وتقديم الخدمات للمواطنين.',['اذكر خدمة تقدمها مؤسسة في محيطك.','اقترح مبادرة مدرسية.'],'🏛️'),
      L(g == 3 ? 'الحقوق والواجبات' : 'القانون وحماية الحقوق','تنظم القواعد الحياة المشتركة وتحمي حقوق الأفراد.',['حلل وضعية فيها حق وواجب.','لماذا نحتاج إلى قواعد مشتركة؟'],'⚖️'),
    ]),
    S('اللغة الفرنسية','🇫🇷',const Color(0xFFEAF1FF),[
      L(g == 3 ? 'Se présenter' : g == 4 ? 'Décrire une personne' : 'Raconter une expérience','Je me présente et je donne des informations simples sur moi.', ['Écris un petit paragraphe pour te présenter.','Décris un camarade avec des phrases simples.'],'👋',language:'fr-FR'),
      L(g == 3 ? 'À l’école' : g == 4 ? 'La vie quotidienne' : 'L’environnement et la nature','J’apprends le vocabulaire de l’école et les verbes utiles.', ['Écris cinq phrases sur ta journée.','Utilise trois verbes dans des phrases.'],'🏫',language:'fr-FR'),
      L(g == 3 ? 'Lire et comprendre' : g == 4 ? 'Comprendre un petit texte' : 'Lire, résumer et exprimer son avis','Je lis un court texte et je repère les informations importantes.', ['Résume le texte avec tes mots.','Trouve le titre qui convient.'],'📘',language:'fr-FR'),
    ],language:'fr-FR'),
    S('اللغة الإنجليزية','🇬🇧',const Color(0xFFE7F8F8),[
      L(g == 3 ? 'My daily routine' : g == 4 ? 'My town and directions' : 'The world around us','Learn useful words and build short connected sentences.', ['Write five sentences about your day.','Describe how to reach a familiar place.'],'🗓️',language:'en-US'),
      L(g == 3 ? 'Food and healthy habits' : g == 4 ? 'Healthy lifestyle' : 'Science and discovery','Talk about food choices, habits and everyday activities.', ['Describe a balanced meal.','Write three healthy habits.'],'🥗',language:'en-US'),
      L(g == 3 ? 'Reading a short text' : g == 4 ? 'Reading for information' : 'Reading and giving an opinion','Read carefully and identify the main idea and supporting details.', ['Write the main idea in your own words.','Find two details that support it.'],'📖',language:'en-US'),
    ],language:'en-US'),
    S('التاريخ والجغرافيا','🗺️',const Color(0xFFFFF0E5),[
      L(g == 3 ? 'الخط الزمني' : g == 4 ? 'مصادر التاريخ والتسلسل الزمني' : 'محطات من تاريخ الجزائر','يساعد ترتيب الأحداث ومقارنة المصادر على فهم الماضي.',['أنشئ خطاً زمنياً لأحداث تاريخية درستها.','لماذا نقارن بين المصادر؟'],'⏳'),
      L(g == 3 ? 'خريطة الجزائر' : g == 4 ? 'التضاريس والمناخ في الجزائر' : 'الأقاليم الطبيعية والموارد','تتنوع مناطق الجزائر طبيعياً ومناخياً من الساحل إلى الصحراء.',['قارن بين منطقتين طبيعيتين.','فسر اختلاف بعض الأنشطة حسب البيئة.'],'🇩🇿'),
      L(g == 3 ? 'الاتجاهات والموقع' : g == 4 ? 'السكان والأنشطة الاقتصادية' : 'التنمية والأنشطة الاقتصادية','تساعد الخرائط والبيانات على فهم توزيع السكان والأنشطة.',['اقرأ خريطة مبسطة وحدد الاتجاهات.','اربط نشاطاً اقتصادياً بوسطه الطبيعي.'],'🧭'),
    ]),
  ];
  return advanced;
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
        Expanded(child: FilledButton(onPressed: () => setState(() { index = (index + 1) % letters.length; if (index == 0) store.reward('letters_g${store.grade}_${english ? 'en' : 'ar'}'); }), child: const Text('التالي'))),
      ]),
    ])));
  }
}

class NumbersPage extends StatefulWidget { final int grade; const NumbersPage({this.grade = 1, super.key}); @override State<NumbersPage> createState() => _NumbersPageState(); }
class _NumbersPageState extends State<NumbersPage> {
  int n = 0; bool english = false;
  int get limit => widget.grade == 1 ? 20 : 100;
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
      Expanded(child: FilledButton(onPressed: () => setState(() { n = (n + 1) % (limit + 1); if (n == limit) store.reward('numbers_g${widget.grade}_0_$limit'); }), child: const Text('التالي +'))),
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

class MathPage extends StatefulWidget { final int grade; const MathPage({this.grade = 3, super.key}); @override State<MathPage> createState() => _MathPageState(); }
class _MathPageState extends State<MathPage> {
  final random = Random(); final answer = TextEditingController();
  int a = 8, b = 4, result = 12, solved = 0; String op = '+', feedback = 'فكر جيداً ثم اكتب الناتج.';
  @override
  void initState() { super.initState(); _newQuestion(); }
  @override
  void dispose() { answer.dispose(); super.dispose(); }
  void _newQuestion() {
    final operations = widget.grade == 1 ? ['+', '-'] : widget.grade == 2 ? ['+', '-', '×'] : ['+', '-', '×', '÷'];
    op = operations[random.nextInt(operations.length)];
    final maxNumber = widget.grade == 1 ? 10 : widget.grade == 2 ? 100 : widget.grade <= 4 ? 300 : 1000;
    a = random.nextInt(maxNumber) + 2; b = random.nextInt(widget.grade == 1 ? 5 : widget.grade == 2 ? 12 : 12) + 1;
    if (op == '-') { if (b > a) { final t = a; a = b; b = t; } result = a - b; }
    else if (op == '×') { a = random.nextInt(widget.grade <= 2 ? 5 : widget.grade <= 4 ? 12 : 25) + 2; b = random.nextInt(widget.grade <= 2 ? 5 : 12) + 2; result = a * b; }
    else if (op == '÷') { a = b * (random.nextInt(10) + 1); result = a ~/ b; }
    else { result = a + b; }
    answer.clear(); feedback = 'حل العملية بنفسك، ثم تحقق من إجابتك.';
  }
  void _check() {
    final v = int.tryParse(answer.text.trim());
    if (v == null) { setState(() => feedback = 'اكتب عدداً صحيحاً أولاً.'); return; }
    if (v == result) {
      solved++; if (solved % 3 == 0) store.reward('math_g${widget.grade}_set_$solved');
      setState(() { feedback = 'إجابة صحيحة! أحسنت يا بطل ⭐'; answer.clear(); });
      speech.say('أحسنت، إجابة صحيحة', lang: 'ar-DZ');
      Future.delayed(const Duration(milliseconds: 900), () { if (mounted) setState(_newQuestion); });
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
  Story('العصفور الذي بنى عشه',['لاحظ طفل عصفوراً يجمع أعواداً صغيرة بين أغصان شجرة.','عاد العصفور مرات كثيرة، وكان يضيف عوداً في كل مرة حتى أصبح العش متماسكاً.','فهم الطفل أن العمل الصغير المتكرر يصنع إنجازاً كبيراً.'],['🐦🌳','🪹🍃','🌳🏡'],'الصبر والمثابرة يساعدان على إتمام العمل.'),
  Story('مفتاح الحديقة',['وجدت طفلة حديقة الحي مغلقة بسبب إهمالها.','جمعت أصدقاءها ونظموا حملة صغيرة لإزالة الأوراق وسقي الأزهار بمساعدة الكبار.','عادت الحديقة مكاناً جميلاً يلعب فيه الجميع ويحافظون عليه.'],['🌿🔒','🧤🧹','🌷🌳'],'المكان العام مسؤولية مشتركة.'),
  Story('المخترع الصغير',['سأل تلميذ نفسه كيف يحمل الماء إلى نبتة بعيدة دون أن يسكبه.','رسم فكرة أنبوب صغير ووعاء مثقوب، ثم ناقشها مع معلمه وجرب نموذجاً آمناً.','لم تكن المحاولة الأولى مثالية، لكنه عدّل فكرته وتعلم من التجربة.'],['💡🧒','📝🧪','🌱💧'],'التجربة والتعديل طريق الابتكار.'),
  Story('رسالة من الواحة',['زار تلاميذ واحة مع معلمهم ولاحظوا كيف تستعمل المياه بحكمة.','سجلوا ملاحظاتهم عن النخيل والتربة وطرق الري، وقارنوا بين الظل والشمس.','عادوا إلى المدرسة واقترحوا حملة لتوفير الماء في ساحة المؤسسة.'],['🏜️🌴','📒💧','🏫🌱'],'الملاحظة تقود إلى حلول نافعة.'),
  Story('مشروع الطاقة النظيفة',['بحث فريق من التلاميذ عن طرق تقليل استهلاك الطاقة في المدرسة.','جمعوا بيانات عن الإضاءة والتهوية، ثم صمموا ملصقات تذكّر بإطفاء المصابيح غير المستعملة.','عرض الفريق نتائجه، وتعلم أن التغيير يبدأ بخطوات مدروسة وتعاون الجميع.'],['🏫🔎','📊💡','🌍☀️'],'المعرفة والعمل الجماعي يساعدان على حماية الموارد.'),
  Story('سر الخريطة القديمة',['عثر فريق المدرسة على خريطة قديمة للمنطقة في مكتبة المؤسسة.','قارن التلاميذ الخريطة بصور حديثة وسألوا عن أسباب تغير بعض الأماكن.','اكتشفوا أن الخرائط مصادر تساعدنا على فهم المكان وتغيره عبر الزمن.'],['🗺️📜','🔎🏘️','📚🧭'],'البحث والمقارنة يساعدان على فهم التاريخ والجغرافيا.'),
  Story('فريق الحلول الذكية',['لاحظ التلاميذ أن بعض مياه الأمطار تضيع في ساحة المدرسة.','رسموا نموذجاً يوضح كيف يمكن جمع مياه المطر في خزان آمن لاستعمالها في سقي النباتات.','عرضوا فكرتهم على المعلم وتعلموا أن الحل الجيد يبدأ بملاحظة مشكلة حقيقية.'],['🌧️🏫','📝💧','🌱🤝'],'حوّل الملاحظة إلى فكرة نافعة.'),
];

class StoriesPage extends StatelessWidget {
  final int grade;
  const StoriesPage({this.grade = 1, super.key});
  @override
  Widget build(BuildContext context) {
    final storyIds = <int, List<int>>{1: [0, 1, 10], 2: [2, 5, 11], 3: [3, 8, 12], 4: [7, 9, 13], 5: [14, 15, 16]};
    final selectedIds = storyIds[grade] ?? [0, 1, 10];
    final visibleStories = selectedIds.map((i) => stories[i]).toList();
    return Scaffold(appBar: AppBar(title: const Text('مكتبتي المصوّرة')), body: GridView.builder(
    padding: const EdgeInsets.all(15), itemCount: visibleStories.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .88),
    itemBuilder: (context, i) => InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StoryReader(story: visibleStories[i], index: selectedIds[i], grade: grade))), child: Container(decoration: BoxDecoration(color: [const Color(0xFFFFEAF0), const Color(0xFFE8F4FF), const Color(0xFFEAF8EF), const Color(0xFFFFF1DF)][i % 4], borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.all(12), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [SizedBox(height: 112, width: double.infinity, child: CustomPaint(painter: StoryArtPainter(scene: selectedIds[i], page: 0))), const SizedBox(height: 9), Text(visibleStories[i].title, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.w900)), const SizedBox(height: 5), const Text('افتح الكتاب ←', style: TextStyle(color: purple, fontSize: 11, fontWeight: FontWeight.bold))]))),
  ));
  }
}
class StoryArtPainter extends CustomPainter {
  final int scene, page;
  StoryArtPainter({required this.scene, required this.page});
  @override void paint(Canvas canvas, Size size) {
    final sx=size.width/320, sy=size.height/190; canvas.save(); canvas.scale(sx,sy);
    final skyColor=[const Color(0xFFDDF3FF),const Color(0xFFFFEBCF),const Color(0xFFE4F6E7),const Color(0xFFE9E2FF)][scene%4];
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3,3,314,184),const Radius.circular(20)),Paint()..color=skyColor);
    canvas.drawCircle(const Offset(270,35),20,Paint()..color=const Color(0xFFFFC94D));
    final ground=Paint()..color=const Color(0xFF82C88D); canvas.drawOval(const Rect.fromLTWH(-15,135,350,80),ground);
    final trunk=Paint()..color=const Color(0xFF9A633E); final leaf=Paint()..color=const Color(0xFF3FA66B);
    if (scene%5==0 || scene%5==1) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(72,83,15,75),const Radius.circular(7)),trunk);
      canvas.drawCircle(const Offset(80,68),38,leaf); canvas.drawCircle(const Offset(53,84),25,Paint()..color=const Color(0xFF65BE79));
      canvas.drawCircle(const Offset(105,85),25,Paint()..color=const Color(0xFF65BE79));
    } else if (scene%5==2) {
      final water=Paint()..color=const Color(0xFF64BDEB); canvas.drawOval(const Rect.fromLTWH(35,125,250,35),water);
      canvas.drawCircle(const Offset(100,108),17,Paint()..color=const Color(0xFF6F8EAD)); canvas.drawCircle(const Offset(145,105),13,Paint()..color=const Color(0xFF6F8EAD));
    } else if (scene%5==3) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(100,76,120,85),const Radius.circular(8)),Paint()..color=const Color(0xFFFFD28A));
      final roof=Path()..moveTo(88,80)..lineTo(160,25)..lineTo(232,80)..close(); canvas.drawPath(roof,Paint()..color=const Color(0xFFD77B68));
      canvas.drawRect(const Rect.fromLTWH(145,112,30,49),Paint()..color=const Color(0xFF8B6049));
    } else {
      canvas.drawCircle(const Offset(155,92),35,Paint()..color=const Color(0xFFFFD1A8));
      canvas.drawCircle(const Offset(144,88),4,Paint()..color=navy); canvas.drawCircle(const Offset(166,88),4,Paint()..color=navy);
      canvas.drawArc(const Rect.fromLTWH(143,91,25,17),0,pi, false, Paint()..color=navy..style=PaintingStyle.stroke..strokeWidth=2);
      final outfit = store.gender == 'بنت' ? const Color(0xFFB07BD8) : store.gender == 'ولد' ? const Color(0xFF4D91C9) : const Color(0xFF7B8CE0);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(119,125,72,48),const Radius.circular(18)),Paint()..color=outfit);
    }
    // Small decorative book-page frame and page marker.
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8,8,304,174),const Radius.circular(17)),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=2);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant StoryArtPainter old) => old.scene!=scene || old.page!=page;
}

class StoryReader extends StatefulWidget { final Story story; final int index; final int grade; const StoryReader({required this.story, required this.index, this.grade = 1, super.key}); @override State<StoryReader> createState() => _StoryReaderState(); }
class _StoryReaderState extends State<StoryReader> {
  int page = 0;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('قارئ القصص')), body: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
    Expanded(child: Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFF0E4), Color(0xFFF0EAFE)]), borderRadius: BorderRadius.circular(25), border: Border.all(color: orange.withOpacity(.3), width: 2)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(widget.story.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 14), SizedBox(height: 190, width: double.infinity, child: CustomPaint(painter: StoryArtPainter(scene: widget.index, page: page))),
      const SizedBox(height: 25), Text(widget.story.pages[page], textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, height: 1.8, color: navy)),
      const SizedBox(height: 20), Text('الصفحة ${page + 1} / ${widget.story.pages.length}', style: const TextStyle(color: purple, fontWeight: FontWeight.bold)),
    ]))),
    const SizedBox(height: 13),
    Row(children: [
      Expanded(child: OutlinedButton(onPressed: page > 0 ? () => setState(() => page--) : null, child: const Text('السابق'))),
      const SizedBox(width: 9),
      Expanded(child: OutlinedButton.icon(onPressed: () => speech.say(widget.story.pages[page]), icon: const Icon(Icons.volume_up), label: const Text('استمع'))),
      const SizedBox(width: 9),
      Expanded(child: FilledButton(onPressed: () { if (page < widget.story.pages.length - 1) { setState(() => page++); } else { store.reward('story_g${widget.grade}_${widget.index}'); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أكملت القصة! ⭐'))); } }, child: Text(page == widget.story.pages.length - 1 ? 'أنهيت' : 'التالي'))),
    ]),
    if (page == widget.story.pages.length - 1) Padding(padding: const EdgeInsets.only(top: 9), child: Text('العبرة: ${widget.story.moral}', textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.bold))),
  ])));
}



/// تجربة تفاعلية: الطفل يزرع البذرة ويسقيها ويوفر لها الضوء بلمس الشاشة.
class PlantGrowthPage extends StatefulWidget {
  final int grade;
  const PlantGrowthPage({this.grade = 1, super.key});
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
      store.reward('science_g${widget.grade}_plant_interactive');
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
                  child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0).toDouble(), minHeight: 10, backgroundColor: Colors.white, color: turquoise),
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

class MagnetPlayPage extends StatefulWidget {
  final int grade;
  const MagnetPlayPage({required this.grade, super.key});
  @override State<MagnetPlayPage> createState() => _MagnetPlayPageState();
}
class _MagnetPlayPageState extends State<MagnetPlayPage> {
  final items = const [
    ['📎','مشبك'], ['🪙','قطعة نقدية'], ['🧻','ورق'], ['🧸','لعبة قماشية'], ['🔩','مسمار'], ['🪵','خشب'],
  ];
  final magnetic = const [true, false, false, false, true, false];
  final checked = <int>{};
  final attracted = <int>{};
  String feedback = 'اسحب كل غرض إلى المغناطيس ولاحظ ما يحدث.';
  void drop(int i) {
    if (checked.contains(i)) return;
    setState(() {
      checked.add(i);
      if (magnetic[i]) { attracted.add(i); feedback = 'اقترب الغرض من المغناطيس! سجّل ملاحظتك.'; }
      else { feedback = 'لم ينجذب هذا الغرض. جرّب غرضاً آخر.'; }
    });
    if (checked.length == items.length) store.reward('science_g${widget.grade}_magnet_interactive');
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مغامرة المغناطيس')), body: ListView(padding: const EdgeInsets.all(16), children: [
    _infoBlock('🧲 مهمة الباحث', 'اسحب الأغراض واحداً تلو الآخر إلى المغناطيس. لا تظهر النتيجة قبل أن تجرب.'),
    DragTarget<int>(onWillAcceptWithDetails: (d) => !checked.contains(d.data), onAcceptWithDetails: (d) => drop(d.data), builder: (context, candidates, rejected) => AnimatedContainer(duration: const Duration(milliseconds: 180), height: 125, decoration: BoxDecoration(color: candidates.isNotEmpty ? const Color(0xFFD7F6E8) : const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(22), border: Border.all(color: purple, width: candidates.isNotEmpty ? 3 : 1)), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('🧲', style: TextStyle(fontSize: 55)), Text('أسقط الغرض هنا', style: TextStyle(color: navy, fontWeight: FontWeight.w900))]))),
    const SizedBox(height: 12),
    Text(feedback, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 9, mainAxisSpacing: 9), itemBuilder: (context, i) => Draggable<int>(data: i, feedback: Material(color: Colors.transparent, child: Text(items[i][0], style: const TextStyle(fontSize: 48))), childWhenDragging: Opacity(opacity: .25, child: _magnetItem(i)), child: _magnetItem(i))),
    Text('تم فحص ${checked.length} من ${items.length} أغراض', textAlign: TextAlign.center, style: const TextStyle(color: purple, fontWeight: FontWeight.bold)),
    if (checked.length == items.length) _infoBlock('🔎 استنتاجك', 'قارن الأغراض التي انجذبت بتلك التي لم تنجذب. المغناطيس يجذب مواد معينة مثل الحديد والصلب، وليس كل المعادن.'),
    OutlinedButton.icon(onPressed: () => setState(() { checked.clear(); attracted.clear(); feedback = 'اسحب كل غرض إلى المغناطيس ولاحظ ما يحدث.'; }), icon: const Icon(Icons.refresh), label: const Text('إعادة التجربة')),
  ]));
  Widget _magnetItem(int i) => Container(decoration: BoxDecoration(color: checked.contains(i) ? const Color(0xFFE6F7EE) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: purple.withOpacity(.15))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(items[i][0], style: const TextStyle(fontSize: 35)), Text(checked.contains(i) ? (attracted.contains(i) ? 'انجذب' : 'لم ينجذب') : items[i][1], style: const TextStyle(fontSize: 11, color: navy, fontWeight: FontWeight.bold))]));
}

class FloatSinkPage extends StatefulWidget {
  final int grade;
  const FloatSinkPage({required this.grade, super.key});
  @override State<FloatSinkPage> createState() => _FloatSinkPageState();
}
class _FloatSinkPageState extends State<FloatSinkPage> {
  final items = const [['🪵','قطعة خشب',true],['🪨','حجر',false],['🍃','ورقة شجر',true],['🔑','مفتاح معدني',false],['🧽','إسفنجة',true],['🪙','قطعة معدنية',false]];
  final checked = <int>{};
  final floating = <int>{};
  final sinking = <int>{};
  void drop(int i) {
    if (checked.contains(i)) return;
    setState(() { checked.add(i); if (items[i][2] == true) { floating.add(i); } else { sinking.add(i); } });
    if (checked.length == items.length) store.reward('science_g${widget.grade}_float_interactive');
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تجربة الطفو والغرق')), body: ListView(padding: const EdgeInsets.all(16), children: [
    _infoBlock('💧 سؤال التجربة', 'توقع ما سيحدث لكل غرض، ثم اسحبه إلى حوض الماء لتختبر توقعك.'),
    DragTarget<int>(onWillAcceptWithDetails: (d) => !checked.contains(d.data), onAcceptWithDetails: (d) => drop(d.data), builder: (context, candidates, rejected) => Container(height: 190, decoration: BoxDecoration(color: const Color(0xFFBDEBFA), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.lightBlue, width: 2)), child: Column(children: [const Padding(padding: EdgeInsets.all(8), child: Text('سطح الماء', style: TextStyle(color: navy, fontWeight: FontWeight.w900))), Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: floating.map((i) => Text(items[i][0] as String, style: const TextStyle(fontSize: 34))).toList())), Container(height: 4, color: Colors.blueAccent), Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: sinking.map((i) => Text(items[i][0] as String, style: const TextStyle(fontSize: 30))).toList()))]))),
    const SizedBox(height: 12),
    const Text('اسحب الأغراض إلى حوض الماء', textAlign: TextAlign.center, style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 9, mainAxisSpacing: 9), itemBuilder: (context, i) => Draggable<int>(data: i, feedback: Material(color: Colors.transparent, child: Text(items[i][0] as String, style: const TextStyle(fontSize: 48))), childWhenDragging: Opacity(opacity: .2, child: _floatItem(i)), child: _floatItem(i))),
    Text('اختبرت ${checked.length} من ${items.length} أغراض', textAlign: TextAlign.center, style: const TextStyle(color: purple, fontWeight: FontWeight.bold)),
    if (checked.length == items.length) _infoBlock('🔬 ماذا لاحظت؟', 'ليست الكتلة وحدها ما يحدد الطفو؛ تؤثر كثافة الجسم وشكله وحجمه مقارنة بالماء. دوّن أي نتيجة فاجأتك.'),
    OutlinedButton.icon(onPressed: () => setState(() { checked.clear(); floating.clear(); sinking.clear(); }), icon: const Icon(Icons.refresh), label: const Text('إعادة التجربة')),
  ]));
  Widget _floatItem(int i) => Container(decoration: BoxDecoration(color: checked.contains(i) ? const Color(0xFFE6F7EE) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: turquoise.withOpacity(.2))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(items[i][0] as String, style: const TextStyle(fontSize: 34)), Text(checked.contains(i) ? 'تم الاختبار' : items[i][1] as String, style: const TextStyle(fontSize: 11, color: navy, fontWeight: FontWeight.bold))]));
}

class WaterCyclePage extends StatefulWidget {
  final int grade;
  const WaterCyclePage({required this.grade, super.key});
  @override State<WaterCyclePage> createState() => _WaterCyclePageState();
}
class _WaterCyclePageState extends State<WaterCyclePage> {
  bool sun = false, vapor = false, cloud = false, rain = false;
  String message = 'ابدأ بتسليط أشعة الشمس على سطح الماء.';
  void step(int n) {
    setState(() {
      if (n == 0) { sun = true; message = 'دفّأت الشمس الماء. المس سطح الماء لتبدأ عملية التبخر.'; }
      if (n == 1 && sun) { vapor = true; message = 'ارتفع بخار الماء إلى أعلى. اضغط على السحب لتجميعه.'; }
      if (n == 2 && vapor) { cloud = true; message = 'تجمّع بخار الماء وتكوّنت السحب. اضغط على السحابة لترى الهطول.'; }
      if (n == 3 && cloud) { rain = true; message = 'عاد الماء إلى الأرض على شكل مطر. اكتملت الدورة!'; }
    });
    if (rain) store.reward('science_g${widget.grade}_water_cycle_interactive');
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('اصنع دورة الماء')), body: ListView(padding: const EdgeInsets.all(16), children: [
    _infoBlock('🌦️ مهمتك', 'نفّذ مراحل دورة الماء بالترتيب. كل لمسة تغيّر المشهد وتكشف مرحلة جديدة.'),
    Container(height: 250, decoration: BoxDecoration(color: const Color(0xFFE4F5FF), borderRadius: BorderRadius.circular(22)), child: Stack(children: [
      Positioned(right: 22, top: 18, child: GestureDetector(onTap: () => step(0), child: Text(sun ? '☀️' : '🌤️', style: const TextStyle(fontSize: 53)))),
      Positioned(left: 22, top: 34, child: GestureDetector(onTap: () => step(2), child: Text(cloud ? '🌧️' : '☁️', style: const TextStyle(fontSize: 58)))),
      if (vapor) const Positioned(left: 125, top: 75, child: Text('〰️ 〰️ 〰️', style: TextStyle(fontSize: 27, color: Colors.blue))),
      Positioned(left: 0, right: 0, bottom: 0, child: GestureDetector(onTap: () => step(1), child: Container(height: 78, decoration: const BoxDecoration(color: Color(0xFF54AEE0), borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))), child: Center(child: Text(rain ? '🌊💧🌱' : '🌊', style: const TextStyle(fontSize: 43)))))),
      if (rain) const Positioned(left: 0, right: 0, bottom: 82, child: Text('💧  💧  💧  💧', textAlign: TextAlign.center, style: TextStyle(fontSize: 26))),
    ])),
    const SizedBox(height: 12),
    Text(message, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontWeight: FontWeight.w900, height: 1.5)),
    const SizedBox(height: 12),
    Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [OutlinedButton(onPressed: () => step(0), child: const Text('الشمس')), OutlinedButton(onPressed: () => step(1), child: const Text('الماء')), OutlinedButton(onPressed: () => step(2), child: const Text('السحب')), FilledButton(onPressed: () => step(3), child: const Text('المطر'))]),
    if (rain) _infoBlock('📘 استنتاج', 'تسخّن الشمس الماء فيتبخر، ثم يبرد البخار ويتكاثف في السحب، وبعدها يهطل الماء ويعود إلى الأرض. هذه دورة الماء في الطبيعة.'),
    OutlinedButton.icon(onPressed: () => setState(() { sun=false; vapor=false; cloud=false; rain=false; message='ابدأ بتسليط أشعة الشمس على سطح الماء.'; }), icon: const Icon(Icons.refresh), label: const Text('أعد دورة الماء')),
  ]));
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
  final int grade;
  const ScienceLabPage({this.grade = 1, super.key});
  @override
  Widget build(BuildContext context) {
    const byGrade = <int, List<int>>{
      1: [3, 2],
      2: [7, 1],
      3: [0, 4, 6],
      4: [5, 9],
      5: [8, 10, 11],
    };
    final ids = byGrade[grade] ?? byGrade[1]!;
    return Scaffold(appBar: AppBar(title: const Text('مختبر العلوم الصغير')), body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1A9C91), Color(0xFF57C9B2)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('🔬 عالم التجارب', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)), Text('لاحظ، توقّع، جرّب بأمان، ثم سجّل ما اكتشفته.', style: TextStyle(color: Colors.white))])),
      const SizedBox(height: 14),
      const Text('تنبيه: نفّذ التجارب بإشراف شخص بالغ. لا تذق المواد ولا تلمس الكهرباء أو النار.', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      ...ids.map((i) {
        final id = i == 3 ? 'science_g${grade}_plant_interactive' : i == 7 ? 'science_g${grade}_float_interactive' : i == 4 ? 'science_g${grade}_magnet_interactive' : i == 8 ? 'science_g${grade}_water_cycle_interactive' : 'science_g${grade}_$i';
        return _menuCard(context, experiments[i].title, experiments[i].emoji, store.completed.contains(id) ? 'اكتُشفت ⭐' : 'سؤال وتجربة وملاحظة', () {
          final Widget page = i == 3 ? PlantGrowthPage(grade: grade)
              : i == 7 ? FloatSinkPage(grade: grade)
              : i == 4 ? MagnetPlayPage(grade: grade)
              : i == 8 ? WaterCyclePage(grade: grade)
              : ExperimentPage(experiment: experiments[i], index: i, grade: grade);
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        });
      }),
    ]));
  }
}

class ExperimentPage extends StatefulWidget { final ScienceExperiment experiment; final int index; final int grade; const ExperimentPage({required this.experiment, required this.index, this.grade = 1, super.key}); @override State<ExperimentPage> createState() => _ExperimentPageState(); }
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
      store.storeAnswer('science_g${widget.grade}_${widget.index}_prediction', prediction.text);
      store.storeAnswer('science_g${widget.grade}_${widget.index}_observation', observation.text);
      store.reward('science_g${widget.grade}_${widget.index}');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ دفتر ملاحظاتك يا عالم! ⭐')));
    }, icon: const Icon(Icons.science), label: const Text('حفظ ملاحظاتي وإكمال التجربة')),
  ]));
}
Widget _infoBlock(String title, String body) => Container(margin: const EdgeInsets.only(bottom: 13), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: turquoise, fontWeight: FontWeight.w900)), const SizedBox(height: 6), Text(body, style: const TextStyle(color: navy, height: 1.6))]));
InputDecoration _inputDecoration(String hint) => InputDecoration(hintText: hint, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none));

class MemoryPage extends StatefulWidget { final int grade; const MemoryPage({this.grade = 1, super.key}); @override State<MemoryPage> createState() => _MemoryPageState(); }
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
      if (cards[pair[0]] == cards[pair[1]]) { matched.addAll(pair); if (matched.length == cards.length) store.reward('memory_g${widget.grade}_complete'); }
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
  final int grade;
  const SkillsValuesPage({this.grade = 1, super.key});
  @override
  Widget build(BuildContext context) {
    final items = grade <= 2 ? [
      ['🧼','نظافتي الجميلة','أغسل يدي وأرتب أدواتي وأحافظ على نظافة مكاني.',['متى أغسل يدي؟','كيف أحافظ على حقيبتي؟']],
      ['🤝','أنا صديق متعاون','أشارك ألعابي وأساعد أصدقائي وأنتظر دوري.',['كيف أساعد صديقي؟','ماذا أفعل عندما أريد لعبة يستعملها غيري؟']],
      ['🌱','أحب الطبيعة','أسقي النباتات ولا أؤذي الحيوانات.',['كيف تعتني بنبتة؟','اذكر سلوكاً يحمي حيواناً.']],
    ] : grade <= 4 ? [
      ['🧼','النظافة الشخصية','أحافظ على نظافة جسمي وملابسي ومكاني.',['اكتب أربع عادات يومية للنظافة.','صمم جدولاً أسبوعياً للعناية بنظافتك.']],
      ['🤝','التعاون','أستمع إلى زملائي وأشاركهم العمل باحترام.',['اذكر موقفاً تعاونت فيه مع الآخرين.','كيف تتصرف إذا اختلفت مع زميلك؟']],
      ['🛡️','السلامة','أنتبه للطريق والأدوات وأطلب مساعدة الكبير عند الخطر.',['اكتب قواعد عبور الطريق بأمان.','ماذا تفعل عند رؤية سلك كهربائي مكشوف؟']],
      ['💚','حماية البيئة','أقلل النفايات وأحافظ على الماء والنباتات.',['اقترح حملة بيئية في مدرستك.','كيف يمكن إعادة استعمال علبة فارغة؟']],
      ['🎯','تنظيم الوقت','أرتب واجباتي ووقت اللعب والراحة.',['ضع برنامجاً ليوم دراسي متوازن.','ما المهمة التي تبدأ بها بعد العودة من المدرسة؟']],
      ['💡','التفكير والإبداع','أطرح الأسئلة وأبحث عن أكثر من طريقة لفهم المشكلة.',['ابتكر استعمالاً جديداً لعلبة كرتون.','اكتب سؤالاً علمياً تريد اكتشاف إجابته.']],
    ] : [
      ['🧭','المسؤولية والمواطنة','أشارك في خدمة محيطي وأحترم القواعد والحقوق.',['اقترح مبادرة لتحسين مدرستك.','كيف نوازن بين الحقوق والواجبات؟']],
      ['🧠','التفكير النقدي','أتحقق من المعلومات وأقارن الأدلة قبل إصدار حكم.',['كيف تتحقق من صحة معلومة؟','اذكر دليلاً يدعم رأيك.']],
      ['🌍','الاستدامة البيئية','أفكر في أثر اختياراتي على الموارد والبيئة.',['ضع خطة لترشيد الماء في المدرسة.','كيف نقلل النفايات؟']],
    ];
    return Scaffold(appBar: AppBar(title: const Text('مهاراتي وقيمي')), body: ListView(padding: const EdgeInsets.all(16), children: items.asMap().entries.map((e) => _menuCard(context, e.value[1] as String, e.value[0] as String, e.value[2] as String, () => Navigator.push(context, MaterialPageRoute(builder: (_) => OpenActivityPage(title: e.value[1] as String, intro: e.value[2] as String, questions: e.value[3] as List<String>, id: 'skill_g${grade}_${e.key}'))))).toList()));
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
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF9D7BEA)]), borderRadius: BorderRadius.circular(22)), child: Column(children: [const Text('🏆', style: TextStyle(fontSize: 50)), Text('${store.stars} نجمة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 25)), Text('${store.points} نقطة • ${store.completed.where((id) => id.contains('g${store.grade}_')).length} إنجاز لهذه السنة', style: const TextStyle(color: Colors.white))])),
    const SizedBox(height: 17), const SectionHeading('رحلة إنجازاتك'),
    if (store.completed.where((id) => id.contains('g${store.grade}_')).isEmpty) const Text('لم تبدأ إنجازاتك في هذه السنة بعد. اختر درساً أو تجربة لتبدأ رحلتك!'),
    ...store.completed.where((id) => id.contains('g${store.grade}_')).map((id) => ListTile(leading: const Icon(Icons.verified_rounded, color: turquoise), title: Text(_friendlyId(id)), subtitle: const Text('تم حفظ الإنجاز'), tileColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)), contentPadding: const EdgeInsets.symmetric(horizontal: 12),)),
    const SizedBox(height: 15),
    const Text('تابع التعلم من واجهتك الدراسية الخاصة.'),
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


class VoiceLibraryPage extends StatefulWidget {
  const VoiceLibraryPage({super.key});
  @override State<VoiceLibraryPage> createState() => _VoiceLibraryPageState();
}
class _VoiceLibraryPageState extends State<VoiceLibraryPage> {
  List<dynamic> voices = [];
  bool loading = true;
  String filter = 'ar';
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try { final result = await speech.getVoices(); if (mounted) setState(() { voices = result is List ? result : []; loading = false; }); }
    catch (_) { if (mounted) setState(() => loading = false); }
  }
  String _name(dynamic v) => v is Map ? (v['name'] ?? v['identifier'] ?? 'صوت').toString() : v.toString();
  String _locale(dynamic v) => v is Map ? (v['locale'] ?? '').toString() : '';
  bool _matches(dynamic v) { final l = _locale(v).toLowerCase(); return filter == 'all' || (filter == 'ar' ? l.startsWith('ar') : filter == 'en' ? l.startsWith('en') : l.startsWith('fr')); }
  Future<void> _choose(dynamic voice) async {
    if (voice is Map) {
      try {
        await speech.stop();
        await speech.setVoice(voice);
        store.selectedVoice = _name(voice);
        store.selectedVoiceLocale = _locale(voice);
        await store.save();
        if (mounted) setState(() {});
        await speech.say('مرحباً! هذا هو الصوت الذي اخترته.', lang: speech.language);
      } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر اختيار هذا الصوت.'))); }
    }
  }
  @override
  Widget build(BuildContext context) {
    final filtered = voices.where(_matches).toList();
    return Scaffold(appBar: AppBar(title: const Text('مكتبة الأصوات')), body: ListView(padding: const EdgeInsets.all(16), children: [
      _infoBlock('🎧 اختر صوت معلمك', 'تعرض هذه المكتبة الأصوات التي يوفرها محرك النطق المثبت في هاتفك. يمكنك تجربة الصوت قبل اعتماده.'),
      SegmentedButton<String>(segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'fr', label: Text('Français')), ButtonSegment(value: 'all', label: Text('الكل'))], selected: {filter}, onSelectionChanged: (v) => setState(() => filter = v.first)),
      const SizedBox(height: 12),
      if (loading) const Center(child: CircularProgressIndicator())
      else if (filtered.isEmpty) _infoBlock('لا توجد أصوات ظاهرة', 'قد لا يكون محرك النطق في الهاتف قد نزّل أصوات هذه اللغة. افتح إعدادات الهاتف ثم إمكانية الوصول أو تحويل النص إلى كلام، واختر محرك النطق ونزّل حزمة اللغة المطلوبة.'),
      ...filtered.map((v) => Card(child: ListTile(leading: const CircleAvatar(child: Icon(Icons.record_voice_over)), title: Text(_name(v)), subtitle: Text(_locale(v)), trailing: IconButton(icon: Icon(store.selectedVoice == _name(v) ? Icons.check_circle : Icons.play_circle_fill, color: purple), onPressed: () => _choose(v)), onTap: () => _choose(v)))),
      const SizedBox(height: 10),
      _infoBlock('⬇️ تنزيل أصوات أخرى', 'تنزيل ملفات صوتية مستقلة يحتاج حزم أصوات مرخّصة ومستضافة على خادم. هذه النسخة تعرض الأصوات المثبتة في الهاتف ولا تدّعي تنزيل ملفات غير موجودة. لتنزيل أصوات إضافية افتح إعدادات تحويل النص إلى كلام في Android ثم ثبّت الأصوات المتاحة.'),
      OutlinedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('تحديث قائمة الأصوات')),
    ]));
  }
}

class ColoringPage extends StatefulWidget {
  const ColoringPage({super.key});
  @override State<ColoringPage> createState() => _ColoringPageState();
}
class _ColoringPageState extends State<ColoringPage> {
  final palette = const [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.pink, Colors.brown, Colors.black, Colors.white];
  final Map<int, Color> fills = {};
  Color selected = Colors.red;
  int drawing = 0;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مرسم الفنان الصغير')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('المس اللون ثم المس جزءاً من الرسمة لتلوينه.', textAlign: TextAlign.center, style: TextStyle(color: navy, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    SegmentedButton<int>(segments: const [ButtonSegment(value: 0, label: Text('زهرة')), ButtonSegment(value: 1, label: Text('بيت')), ButtonSegment(value: 2, label: Text('فراشة'))], selected: {drawing}, onSelectionChanged: (v) => setState(() { drawing = v.first; fills.clear(); })),
    const SizedBox(height: 12),
    Container(height: 340, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: purple.withOpacity(.2))), child: GestureDetector(onTapDown: (d) { final local = d.localPosition; int region; if (drawing == 0) { if (local.dy > 175) { region = local.dx < 155 ? 6 : 7; } else { region = ((local.dx / 320) * 6).floor().clamp(0, 5); } } else if (drawing == 1) { region = local.dy < 125 ? 0 : local.dy > 205 ? 2 : local.dx < 135 ? 3 : local.dx > 185 ? 4 : 1; } else { region = local.dy < 145 ? (local.dx < 160 ? 0 : 1) : (local.dx < 160 ? 2 : 3); } setState(() => fills[region] = selected); }, child: CustomPaint(painter: ColoringPainter(drawing: drawing, fills: fills), child: const SizedBox.expand()))),
    const SizedBox(height: 15),
    const Text('لوحة الألوان', style: TextStyle(color: navy, fontWeight: FontWeight.w900)),
    const SizedBox(height: 8),
    Wrap(spacing: 10, runSpacing: 10, children: palette.map((c) => InkWell(onTap: () => setState(() => selected = c), child: Container(width: 39, height: 39, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: selected == c ? navy : Colors.black26, width: selected == c ? 3 : 1))))).toList()),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () => setState(fills.clear), icon: const Icon(Icons.refresh), label: const Text('امسح الألوان وابدأ من جديد')),
  ]));
}

class ColoringPainter extends CustomPainter {
  final int drawing; final Map<int, Color> fills;
  ColoringPainter({required this.drawing, required this.fills});
  @override void paint(Canvas canvas, Size size) {
    final scale = size.width / 320;
    canvas.save(); canvas.scale(scale, scale);
    final line = Paint()..color = Colors.black87..style = PaintingStyle.stroke..strokeWidth = 3;
    Color c(int i) => fills[i] ?? Colors.white;
    if (drawing == 0) {
      canvas.drawLine(const Offset(160, 170), const Offset(160, 285), Paint()..color = c(6)..strokeWidth = 13..strokeCap = StrokeCap.round);
      canvas.drawOval(const Rect.fromLTWH(112, 255, 96, 35), Paint()..color = c(7));
      for (int i=0;i<6;i++) { final a=i*pi/3; final center=Offset(160+52*cos(a),105+52*sin(a)); canvas.drawCircle(center, 28, Paint()..color=c(i)); canvas.drawCircle(center,28,line); }
      canvas.drawCircle(const Offset(160,105),24,Paint()..color=c(6)); canvas.drawCircle(const Offset(160,105),24,line);
    } else if (drawing == 1) {
      final roof=Path()..moveTo(55,135)..lineTo(160,45)..lineTo(265,135)..close();
      canvas.drawPath(roof, Paint()..color=c(0)); canvas.drawPath(roof,line);
      canvas.drawRect(const Rect.fromLTWH(75,135,170,145),Paint()..color=c(1)); canvas.drawRect(const Rect.fromLTWH(75,135,170,145),line);
      canvas.drawRect(const Rect.fromLTWH(135,205,50,75),Paint()..color=c(2)); canvas.drawRect(const Rect.fromLTWH(135,205,50,75),line);
      canvas.drawRect(const Rect.fromLTWH(90,160,35,35),Paint()..color=c(3)); canvas.drawRect(const Rect.fromLTWH(90,160,35,35),line);
      canvas.drawRect(const Rect.fromLTWH(195,160,35,35),Paint()..color=c(4)); canvas.drawRect(const Rect.fromLTWH(195,160,35,35),line);
    } else {
      canvas.drawOval(const Rect.fromLTWH(139,120,42,90),Paint()..color=c(6)); canvas.drawOval(const Rect.fromLTWH(139,120,42,90),line);
      canvas.drawOval(const Rect.fromLTWH(55,70,100,95),Paint()..color=c(0)); canvas.drawOval(const Rect.fromLTWH(55,70,100,95),line);
      canvas.drawOval(const Rect.fromLTWH(165,70,100,95),Paint()..color=c(1)); canvas.drawOval(const Rect.fromLTWH(165,70,100,95),line);
      canvas.drawOval(const Rect.fromLTWH(65,165,90,75),Paint()..color=c(2)); canvas.drawOval(const Rect.fromLTWH(65,165,90,75),line);
      canvas.drawOval(const Rect.fromLTWH(165,165,90,75),Paint()..color=c(3)); canvas.drawOval(const Rect.fromLTWH(165,165,90,75),line);
      canvas.drawLine(const Offset(150,125),const Offset(120,65),line); canvas.drawLine(const Offset(170,125),const Offset(200,65),line);
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant ColoringPainter old) => true;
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
    DropdownButtonFormField<int>(value: store.grade, decoration: _inputDecoration('السنة الدراسية (وتغيير الطور تلقائياً)'), items: List.generate(5, (i) => DropdownMenuItem(value: i + 1, child: Text('السنة ${i + 1} ابتدائي'))), onChanged: (v) { if (v != null) store.setGrade(v); }),
    const SizedBox(height: 10),
    DropdownButtonFormField<String>(value: store.gender, decoration: _inputDecoration('الشخصية'), items: const [DropdownMenuItem(value: 'غير محدد', child: Text('بدون تخصيص')), DropdownMenuItem(value: 'ولد', child: Text('ولد')), DropdownMenuItem(value: 'بنت', child: Text('بنت'))], onChanged: (v) { if (v != null) { store.gender = v; store.save(); store.notifyListeners(); } }),
    const SizedBox(height: 10),
    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تشغيل الصوت'), subtitle: const Text('قراءة الدروس والكلمات'), value: store.sound, onChanged: store.setSound),
    _menuCard(context, 'مكتبة الأصوات', '🎧', 'معاينة واختيار أصوات التحويل إلى كلام المثبتة على جهازك', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceLibraryPage()))),
    FilledButton(onPressed: () { store.childName = name.text.trim().isEmpty ? 'صديقي' : name.text.trim(); store.profileReady = true; store.save(); store.notifyListeners(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الملف الشخصي.'))); }, child: const Text('حفظ الإعدادات')),
    const SizedBox(height: 20),
    const Text('مدرستي الذكية • إصدار تعليمي', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45)),
  ])));
}
