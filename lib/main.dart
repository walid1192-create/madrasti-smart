import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MadrastiApp());

const Color purple = Color(0xFF7655C7);
const Color navy = Color(0xFF26345A);
const Color pale = Color(0xFFF7F8FE);
const List<String> allGrades = [
  'السنة الأولى ابتدائي',
  'السنة الثانية ابتدائي',
  'السنة الثالثة ابتدائي',
  'السنة الرابعة ابتدائي',
  'السنة الخامسة ابتدائي',
];

String stageFor(String grade) {
  final i = allGrades.indexOf(grade);
  if (i <= 1) return 'الطور الأول';
  if (i <= 3) return 'الطور الثاني';
  return 'الطور الثالث';
}

void pushPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class SpeechTeacher {
  final FlutterTts tts = FlutterTts();
  bool enabled = true;
  String language = 'ar-DZ';
  final Map<String, String?> voiceNames = {'ar': null, 'en': null};
  List<Map<String, dynamic>> voices = [];
  bool arabicAvailable = false;
  bool englishAvailable = false;
  String lastError = '';

  String _key(String lang) => lang.toLowerCase().startsWith('en') ? 'en' : 'ar';
  String localeFor(String lang) => _key(lang) == 'en' ? 'en-US' : 'ar';

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      language = prefs.getString('speech_language') ?? 'ar-DZ';
      voiceNames['ar'] = prefs.getString('speech_voice_ar') ?? prefs.getString('speech_voice');
      voiceNames['en'] = prefs.getString('speech_voice_en');
      enabled = prefs.getBool('speech_enabled') ?? true;
      await tts.setSpeechRate(0.43);
      await tts.setPitch(1.08);
      await tts.setVolume(1.0);
      await refreshVoices();
      await checkLanguages();
    } catch (e) {
      lastError = 'تعذر تهيئة محرك الصوت: $e';
    }
  }

  Future<void> refreshVoices() async {
    try {
      final result = await tts.getVoices;
      if (result is List) {
        voices = result.whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (e) {
      lastError = 'تعذر قراءة الأصوات المثبتة.';
    }
  }

  Future<void> checkLanguages() async {
    try {
      final ar = await tts.isLanguageAvailable('ar');
      final en = await tts.isLanguageAvailable('en-US');
      final locales = voices.map((v) => (v['locale'] ?? '').toString().toLowerCase()).toList();
      arabicAvailable = ar == true || ar.toString().toLowerCase() == 'true' || locales.any((v) => v.startsWith('ar'));
      englishAvailable = en == true || en.toString().toLowerCase() == 'true' || locales.any((v) => v.startsWith('en'));
    } catch (_) {
      final locales = voices.map((v) => (v['locale'] ?? '').toString().toLowerCase()).toList();
      arabicAvailable = locales.any((v) => v.startsWith('ar'));
      englishAvailable = locales.any((v) => v.startsWith('en'));
    }
  }

  List<Map<String, dynamic>> voicesFor(String lang) {
    final prefix = _key(lang);
    return voices.where((v) => (v['locale'] ?? '').toString().toLowerCase().startsWith(prefix)).toList();
  }

  Future<bool> say(String text, {String? lang}) async {
    if (!enabled || text.trim().isEmpty) return false;
    final target = localeFor(lang ?? language);
    final key = _key(target);
    try {
      await tts.stop();
      final available = await tts.isLanguageAvailable(target);
      if (available != true && available.toString().toLowerCase() != 'true') {
        lastError = key == 'en'
            ? 'الصوت الإنجليزي غير مثبت على الهاتف. ثبّت صوتاً إنجليزياً من إعدادات تحويل النص إلى كلام.'
            : 'الصوت العربي غير مثبت على الهاتف. ثبّت صوتاً عربياً من إعدادات تحويل النص إلى كلام.';
        return false;
      }
      await tts.setLanguage(target);
      final selectedName = voiceNames[key];
      final selected = voicesFor(target).where((v) => v['name'] == selectedName).toList();
      if (selected.isNotEmpty) {
        await tts.setVoice({'name': selected.first['name'], 'locale': selected.first['locale']});
      }
      await tts.speak(text.trim());
      lastError = '';
      return true;
    } catch (e) {
      lastError = 'تعذر تشغيل الصوت. تحقق من محرك تحويل النص إلى كلام في إعدادات الهاتف.';
      return false;
    }
  }

  Future<void> selectVoice(String lang, String? name) async {
    final key = _key(lang);
    voiceNames[key] = name;
    await saveSettings();
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('speech_language', language);
    for (final key in ['ar', 'en']) {
      final value = voiceNames[key];
      if (value == null) {
        await prefs.remove('speech_voice_$key');
      } else {
        await prefs.setString('speech_voice_$key', value);
      }
    }
    await prefs.remove('speech_voice');
    await prefs.setBool('speech_enabled', enabled);
  }

  Future<void> stop() async { try { await tts.stop(); } catch (_) {} }
}
final SpeechTeacher speech = SpeechTeacher();
Future<void> speechReady = Future<void>.value();

class AppStore extends ChangeNotifier {
  String childName = '';
  String grade = allGrades.first;
  int stars = 0;
  int points = 0;
  int dailyStreak = 0;
  String lastVisit = '';
  final Set<String> completed = {};
  final Map<String, String> answers = {};
  bool isLoaded = false;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      childName = p.getString('childName') ?? '';
      final savedGrade = p.getString('grade') ?? allGrades.first;
      grade = allGrades.contains(savedGrade) ? savedGrade : allGrades.first;
      stars = p.getInt('stars') ?? 0;
      points = p.getInt('points') ?? 0;
      dailyStreak = p.getInt('streak') ?? 0;
      lastVisit = p.getString('lastVisit') ?? '';
      completed
        ..clear()
        ..addAll(p.getStringList('completed') ?? []);
      answers.clear();
      for (final k in p.getKeys()) {
        if (k.startsWith('answer_')) {
          answers[k.substring(7)] = p.getString(k) ?? '';
        }
      }
      final now = DateTime.now();
      final today = now.toIso8601String().substring(0, 10);
      if (lastVisit != today) {
        final previous = DateTime.tryParse(lastVisit);
        final yesterday = now.subtract(const Duration(days: 1));
        final wasYesterday = previous != null &&
            previous.year == yesterday.year &&
            previous.month == yesterday.month &&
            previous.day == yesterday.day;
        dailyStreak = lastVisit.isEmpty ? 1 : (wasYesterday ? dailyStreak + 1 : 1);
        lastVisit = today;
        await save();
      }
    } catch (_) {
      // Keep the app usable with its default profile if local storage is unavailable.
      childName = '';
      grade = allGrades.first;
    } finally {
      isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('childName', childName);
      await p.setString('grade', grade);
      await p.setInt('stars', stars);
      await p.setInt('points', points);
      await p.setInt('streak', dailyStreak);
      await p.setString('lastVisit', lastVisit);
      await p.setStringList('completed', completed.toList());
      for (final e in answers.entries) {
        await p.setString('answer_${e.key}', e.value);
      }
    } catch (_) {
      // The learning experience remains usable if local storage is temporarily unavailable.
    }
  }

  void reward(String key, {int amount = 1}) {
    if (completed.contains(key)) return;
    completed.add(key);
    stars += amount;
    points += amount * 10;
    save();
    notifyListeners();
  }

  void saveAnswer(String key, String value) {
    answers[key] = value;
    save();
    notifyListeners();
  }

  void updateProfile(String name, String selectedGrade) {
    childName = name.trim();
    grade = selectedGrade;
    save();
    notifyListeners();
  }
}

final AppStore store = AppStore();

class MadrastiApp extends StatefulWidget {
  const MadrastiApp({super.key});
  @override
  State<MadrastiApp> createState() => _MadrastiAppState();
}

class _MadrastiAppState extends State<MadrastiApp> {
  @override
  void initState() {
    super.initState();
    speechReady = speech.init();
    store.load();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مدرستي الذكية',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        scaffoldBackgroundColor: pale,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: !store.isLoaded
          ? const _AppLoadingPage()
          : store.childName.isEmpty ? const WelcomePage() : const HomePage(),
    ),
  );
}

class _AppLoadingPage extends StatelessWidget {
  const _AppLoadingPage();
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('🚀', style: TextStyle(fontSize: 58)),
      SizedBox(height: 12),
      Text('مدرستي الذكية', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: purple)),
      SizedBox(height: 18),
      CircularProgressIndicator(),
      SizedBox(height: 12),
      Text('نجهّز رحلتك التعليمية...')
    ]))
  );
}

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final name = TextEditingController();
  String grade = allGrades.first;
  @override
  void dispose() { name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
        colors: [Color(0xFFE9E3FF), Color(0xFFE1F5FF), Color(0xFFFFEFD9)],
        begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          child: Padding(padding: const EdgeInsets.all(24), child: Column(
            mainAxisSize: MainAxisSize.min, children: [
              const Text('🚀', style: TextStyle(fontSize: 68)),
              const Text('مدرستي الذكية', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: purple)),
              const SizedBox(height: 6),
              const Text('كل يوم مغامرة جديدة مع المعرفة', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              TextField(controller: name, textAlign: TextAlign.center,
                decoration: const InputDecoration(labelText: 'ما اسم البطل أو البطلة؟', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: grade, decoration: const InputDecoration(labelText: 'السنة الدراسية', border: OutlineInputBorder()),
                items: allGrades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => grade = v ?? allGrades.first)),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () {
                  if (name.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسمك لنبدأ المغامرة')));
                    return;
                  }
                  store.updateProfile(name.text, grade);
                },
                icon: const Icon(Icons.auto_awesome), label: const Text('ابدأ رحلتي')),
              const SizedBox(height: 10),
              const Text('محتوى كل سنة مستقل ومناسب لطورها الدراسي.', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54)),
            ]))),
      ))),
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  bool _welcomePlayed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 650));
      await speechReady;
      if (!mounted || _welcomePlayed) return;
      _welcomePlayed = true;
      await speech.say('مرحباً يا ${store.childName}! أهلاً بك في مدرستي الذكية. هيا نكتشف مدينة المعرفة ونبدأ مغامرتنا!');
    });
  }

  @override
  void dispose() { _float.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final destinations = <_CityDestination>[
      _CityDestination('دروسي وموادي', '📚', const Color(0xFF8064E8), 'أكاديمية المعرفة', () => pushPage(context, const SubjectsPage())),
      _CityDestination('مدينة المعرفة', '🏰', const Color(0xFFFFA94D), 'قصر الاكتشاف', () => pushPage(context, const KnowledgeCityPage())),
      _CityDestination('مختبر العلوم', '🧪', const Color(0xFF36B98B), 'مختبر المستقبل', () => pushPage(context, const ScienceLabPage())),
      _CityDestination('مكتبة الحكايات', '📖', const Color(0xFFE66C9B), 'مكتبة الأحلام', () => pushPage(context, const StoriesPage())),
      _CityDestination('تحدي الذاكرة', '🧠', const Color(0xFF4A9FE8), 'برج الألغاز', () => pushPage(context, const MemoryPage())),
      _CityDestination('مركز المراجعة', '🎯', const Color(0xFFE6B83F), 'ميدان الأبطال', () => pushPage(context, const ReviewCenterPage())),
      _CityDestination('مهاراتي وقيمي', '🌟', const Color(0xFF28AEB0), 'حديقة القيم', () => pushPage(context, const SkillsPage())),
      _CityDestination('إنجازاتي', '🏆', const Color(0xFF9A6BE0), 'متحف الإنجاز', () => pushPage(context, const ProgressPage())),
      _CityDestination('متابعة وليّ الأمر', '👨‍👩‍👧', const Color(0xFF5689C9), 'مرصد العائلة', () => pushPage(context, const ParentProgressPage())),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF101B3B),
      body: Stack(children: [
        const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF172A59), Color(0xFF111A36), Color(0xFF080F24)])))),
        SafeArea(child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('عالمك ينتظرك يا بطل! ✨', style: TextStyle(color: Color(0xFFB8C9F5), fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('أهلاً ${store.childName}', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
                Text('${store.grade}  •  ${stageFor(store.grade)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ])),
              _TopRoundButton(icon: Icons.settings_rounded, onTap: () => pushPage(context, const SettingsPage())),
            ]))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(height: 100, padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF7559D9), Color(0xFF347FC0)]),
                boxShadow: [BoxShadow(color: const Color(0xFF4C65D9).withOpacity(.35), blurRadius: 24, offset: const Offset(0, 10))]),
              child: Row(children: [
                AnimatedBuilder(animation: _float, builder: (_, child) => Transform.translate(
                  offset: Offset(0, -5 * _float.value), child: child),
                  child: const Text('🧑‍🚀', style: TextStyle(fontSize: 54))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('رحلتك التعليمية', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 3),
                  Text('${store.stars} نجمة  •  ${store.points} نقطة', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  Text('🔥 ${store.dailyStreak} يوم متواصل', style: const TextStyle(color: Color(0xFFFFE6A5), fontSize: 12, fontWeight: FontWeight.bold)),
                ])),
                const Icon(Icons.auto_awesome, color: Color(0xFFFFE6A5), size: 27),
              ]))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 9),
            child: Row(children: [
              const Expanded(child: Text('أين تريد الذهاب؟', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(30)),
                child: const Text('اضغط للدخول', style: TextStyle(color: Color(0xFFB9C9F2), fontSize: 11))),
            ]))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(height: 178, clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color(0xFF284C83), Color(0xFF1B315D)]),
                border: Border.all(color: Colors.white.withOpacity(.13))),
              child: Stack(children: [
                Positioned.fill(child: CustomPaint(painter: _CitySkyPainter())),
                Positioned(left: 18, top: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(.18), borderRadius: BorderRadius.circular(20)),
                  child: const Text('🏙️  مدينة مدرستي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
                Positioned(bottom: -20, left: -20, right: -20, child: Container(height: 82,
                  decoration: BoxDecoration(color: const Color(0xFF344C68), borderRadius: BorderRadius.circular(80)),
                  child: CustomPaint(painter: _RoadPainter()))),
                Positioned(right: 24, bottom: 18, child: const Text('🚀', style: TextStyle(fontSize: 39))),
                Positioned(left: 25, bottom: 19, child: const Text('🌳   🌲   🌳', style: TextStyle(fontSize: 22))),
                Positioned(right: 78, top: 54, child: const Text('☁️', style: TextStyle(fontSize: 26))),
                Positioned(left: 95, top: 55, child: const Text('✨', style: TextStyle(fontSize: 19))),
                Positioned(left: 0, right: 0, bottom: 8, child: const Text('اضغط على أحد العوالم لبدء المغامرة', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600))),
              ]))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(14, 17, 14, 8), sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate((context, i) => _CityBuilding(data: destinations[i], index: i), childCount: destinations.length),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,
              crossAxisSpacing: 12, mainAxisSpacing: 13, childAspectRatio: 1.22))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 26),
            child: _MissionPortal(onTap: () => pushPage(context, const DailyMissionPage())))),
        ])),
      ]),
    );
  }
}

class _CityDestination {
  final String title, emoji, building;
  final Color color;
  final VoidCallback action;
  const _CityDestination(this.title, this.emoji, this.color, this.building, this.action);
}

class _TopRoundButton extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _TopRoundButton({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(color: Colors.white.withOpacity(.12), shape: const CircleBorder(),
    child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: Padding(padding: const EdgeInsets.all(12), child: Icon(icon, color: Colors.white))));
}

class _CityBuilding extends StatelessWidget {
  final _CityDestination data; final int index;
  const _CityBuilding({required this.data, required this.index});
  @override
  Widget build(BuildContext context) => Material(color: Colors.transparent, child: InkWell(
    borderRadius: BorderRadius.circular(23), onTap: data.action,
    child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(23),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [data.color.withOpacity(.30), const Color(0xFF1D2A4C)]),
      border: Border.all(color: data.color.withOpacity(.65), width: 1.2),
      boxShadow: [
        BoxShadow(color: data.color.withOpacity(.18), blurRadius: 17, offset: const Offset(0, 9)),
        const BoxShadow(color: Color(0x55000000), blurRadius: 5, offset: Offset(0, 3)),
      ]),
      child: Stack(children: [
        Positioned(right: -12, top: -15, child: Container(width: 75, height: 75,
          decoration: BoxDecoration(shape: BoxShape.circle, color: data.color.withOpacity(.10)))),
        Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('0${index + 1}', style: TextStyle(color: data.color.withOpacity(.9), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
            Icon(Icons.open_in_new_rounded, size: 14, color: Colors.white.withOpacity(.48)),
          ]),
          Expanded(child: Center(child: Stack(alignment: Alignment.center, children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0015)
                ..rotateX(-.12)
                ..rotateZ(-.10),
              child: Container(width: 82, height: 57,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [data.color.withOpacity(.34), data.color.withOpacity(.10)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: data.color.withOpacity(.65)),
                  boxShadow: [BoxShadow(color: data.color.withOpacity(.25), blurRadius: 15, offset: const Offset(0, 6))],
                ),
              ),
            ),
            Text(data.emoji, style: const TextStyle(fontSize: 39)),
          ]))),
          Text(data.building, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 2),
          Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ])),
      ])),
  ));
}

class _CitySkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()..shader = RadialGradient(colors: [const Color(0xFF6BCBFF).withOpacity(.25), Colors.transparent]).createShader(Rect.fromCircle(center: Offset(size.width*.52, size.height*.58), radius: size.width*.55));
    canvas.drawRect(Offset.zero & size, glow);
    final hill = Paint()..color = const Color(0xFF376C78).withOpacity(.55);
    canvas.drawOval(Rect.fromLTWH(-35, size.height*.52, size.width*.62, size.height*.60), hill);
    canvas.drawOval(Rect.fromLTWH(size.width*.48, size.height*.57, size.width*.68, size.height*.50), hill..color = const Color(0xFF28566A).withOpacity(.7));

    // A layered isometric plaza gives the miniature city a clearer 3D feel.
    final plaza = Path()
      ..moveTo(size.width*.08, size.height*.82)
      ..lineTo(size.width*.48, size.height*.61)
      ..lineTo(size.width*.94, size.height*.80)
      ..lineTo(size.width*.52, size.height*1.02)
      ..close();
    canvas.drawPath(plaza, Paint()..color = const Color(0xFF8AB6B0).withOpacity(.16));
    final plazaEdge = Paint()
      ..color = const Color(0xFFB8E4D9).withOpacity(.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(plaza, plazaEdge);
    for (int i = 0; i < 4; i++) {
      final y = size.height*(.72 + i*.055);
      canvas.drawLine(Offset(size.width*.18, y), Offset(size.width*.82, y),
        Paint()..color = Colors.white.withOpacity(.045)..strokeWidth = 1);
    }

    // Miniature skyline: castle, academy and science tower.
    void building(double x, double y, double w, double h, Color color, {bool tower = false}) {
      final body = Paint()..color = color;
      final edge = Paint()..color = Colors.white.withOpacity(.20)..style = PaintingStyle.stroke..strokeWidth = 1;
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(5));
      canvas.drawRRect(rect, body);
      canvas.drawRRect(rect, edge);
      final roof = Path()..moveTo(x-4, y+2)..lineTo(x+w/2, y-(tower ? 17 : 11))..lineTo(x+w+4, y+2)..close();
      canvas.drawPath(roof, Paint()..color = color.withOpacity(.95));
      final windows = Paint()..color = const Color(0xFFFFE7A3).withOpacity(.9);
      for (int row=0; row<2; row++) {
        for (int col=0; col< (w>40 ? 3 : 2); col++) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x+7+col*12, y+10+row*16, 6, 8), const Radius.circular(2)), windows);
        }
      }
      if (tower) canvas.drawRect(Rect.fromLTWH(x+w*.42, y-23, w*.16, 13), Paint()..color=color);
    }
    building(size.width*.12, size.height*.47, 42, 57, const Color(0xFFB66B9D));
    building(size.width*.36, size.height*.38, 55, 70, const Color(0xFF6D83D6), tower: true);
    building(size.width*.68, size.height*.48, 43, 55, const Color(0xFF54A995));
    final castle = Paint()..color = const Color(0xFFE6A64D);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width*.48, size.height*.43, 30, 45), const Radius.circular(4)), castle);
    canvas.drawRect(Rect.fromLTWH(size.width*.45, size.height*.37, 8, 20), castle);
    canvas.drawRect(Rect.fromLTWH(size.width*.58, size.height*.37, 8, 20), castle);
    final stars = Paint()..color = const Color(0xFFFFE6A3).withOpacity(.8);
    for (final p in [Offset(size.width*.18,size.height*.28),Offset(size.width*.31,size.height*.16),Offset(size.width*.73,size.height*.24),Offset(size.width*.87,size.height*.42)]) canvas.drawCircle(p, 2, stars);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFFB9C7C8).withOpacity(.25)..strokeWidth = 3..style = PaintingStyle.stroke;
    final path = Path()..moveTo(0, size.height*.48)..cubicTo(size.width*.25, -10, size.width*.65, size.height*1.2, size.width, size.height*.38);
    canvas.drawPath(path, p);
    final dash = Paint()..color = const Color(0xFFFFE5A0).withOpacity(.55)..strokeWidth = 2..style = PaintingStyle.stroke;
    final line = Path()..moveTo(0, size.height*.48)..cubicTo(size.width*.25, -10, size.width*.65, size.height*1.2, size.width, size.height*.38);
    for (double t=.08;t<.95;t+=.16) { final m=line.computeMetrics().first; final tangent=m.getTangentForOffset(m.length*t); if(tangent!=null) canvas.drawLine(tangent.position, tangent.position+tangent.vector*9, dash); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MissionPortal extends StatelessWidget {
  final VoidCallback onTap;
  const _MissionPortal({required this.onTap});
  @override
  Widget build(BuildContext context) => Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(22),
    child: Ink(decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(colors: [Color(0xFFEF9D45), Color(0xFFDB5F76)]),
      boxShadow: [BoxShadow(color: const Color(0xFFE77B58).withOpacity(.22), blurRadius: 18, offset: const Offset(0, 7))]),
      child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        const Text('🧭', style: TextStyle(fontSize: 35)), const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('مهمة اليوم السرية', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          Text('أنجز تحدياً وافتح مكافأة جديدة', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ])), const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 17),
      ])))));
  }
}

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final subjects = Curriculum.forGrade(store.grade);
    return Scaffold(appBar: AppBar(title: const Text('دروسي وموادي')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Card(color: const Color(0xFFEAE4FF), child: ListTile(
          leading: const Icon(Icons.school, color: purple),
          title: Text(store.grade, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('محتوى ${stageFor(store.grade)} دون خلط مع السنوات الأخرى'))),
        ...subjects.map((s) => Card(child: ListTile(
          leading: Text(s.emoji, style: const TextStyle(fontSize: 30)),
          title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${s.units.length} وحدات تعليمية'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => pushPage(context, SubjectPage(subject: s))))),
      ]));
  }
}

class SubjectData {
  final String name, emoji, language;
  final List<UnitData> units;
  const SubjectData(this.name, this.emoji, this.language, this.units);
}
class UnitData {
  final String title, explanation, question, hint;
  const UnitData(this.title, this.explanation, this.question, this.hint);
}

class Curriculum {
  static List<SubjectData> forGrade(String grade) {
    final i = allGrades.indexOf(grade);
    final early = i <= 1;
    final middle = i == 2 || i == 3;
    final arabic = early
      ? const [
          UnitData('الحروف والأصوات', 'نتعرف الحروف العربية ونميز أصواتها في أول الكلمة ووسطها وآخرها.', 'اذكر ثلاث كلمات تبدأ بحرف تختاره.', 'فكر في أسماء وأشياء حولك.'),
          UnitData('المقاطع والكلمات', 'نجمع الأصوات والمقاطع لنقرأ كلمات بسيطة ثم جملاً قصيرة.', 'كوّن جملة مفيدة من ثلاث كلمات.', 'ابدأ باسم ثم فعل أو وصف.'),
          UnitData('الفهم القرائي', 'نقرأ نصاً قصيراً ونبحث عن الشخصيات والمكان والفكرة.', 'من الشخصية التي أعجبتك في قصة قرأتها؟ ولماذا؟', 'استند إلى أحداث القصة.'),
          UnitData('الخط والإملاء', 'نتدرب على كتابة الحروف والكلمات بوضوح واحترام المسافات.', 'اكتب خمس كلمات تحبها بخط واضح.', 'انتبه لاتجاه الكتابة.'),
        ]
      : middle
      ? const [
          UnitData('أنواع الكلمة', 'الكلمة اسم أو فعل أو حرف، ولكل نوع وظيفة في الجملة.', 'اكتب مثالين للاسم والفعل والحرف.', 'لاحظ وظيفة كل كلمة.'),
          UnitData('الجملة الاسمية والفعلية', 'تبدأ الجملة الاسمية باسم، وتبدأ الجملة الفعلية بفعل.', 'اكتب جملة اسمية وأخرى فعلية.', 'اختر موضوعاً من حياتك.'),
          UnitData('المفرد والمثنى والجمع', 'تتغير صيغة الاسم بحسب العدد.', 'حوّل كلمة كتاب إلى مثنى وجمع.', 'تذكر علامات التثنية والجمع.'),
          UnitData('قراءة نص وفهمه', 'نحدد الفكرة العامة والأفكار الأساسية ونستنتج المعاني.', 'لخص نصاً قرأته في ثلاثة أسطر.', 'اكتب الفكرة ثم أهم التفاصيل.'),
          UnitData('التعبير الكتابي', 'نرتب الأفكار في مقدمة وعرض وخاتمة.', 'اكتب فقرة عن المحافظة على المدرسة.', 'رتب أفكارك قبل الكتابة.'),
        ]
      : const [
          UnitData('التراكيب النحوية', 'نراجع أنواع الجمل والعلاقات بين الكلمات ومواقعها.', 'اكتب جملة وحدد وظيفة ثلاث كلمات فيها.', 'ابحث عن الفعل والفاعل والمفعول.'),
          UnitData('الصرف والتحويل', 'نلاحظ تغير بنية الكلمات مع الزمن والعدد والضمائر.', 'صرّف فعلاً تختاره مع ضمائر مختلفة.', 'ابدأ بالماضي ثم المضارع.'),
          UnitData('الإملاء وعلامات الترقيم', 'نستخدم الهمزة والتاء والألف اللينة وعلامات الوقف.', 'اكتب فقرة قصيرة مستخدماً ثلاث علامات ترقيم.', 'راجع كتابتك بعد الانتهاء.'),
          UnitData('تحليل النصوص', 'نستخرج الفكرة العامة والقيم والحجج والمعاني الضمنية.', 'ما القيمة التي يدعو إليها نص قرأته؟', 'استشهد بفكرة من النص.'),
          UnitData('إنتاج نص متكامل', 'نكتب نصاً مترابطاً ونراجع وضوحه وسلامة لغته.', 'اكتب نصاً من فقرتين عن حلمك للمستقبل.', 'استعمل روابط بين الجمل.'),
        ];
    final math = early
      ? const [
          UnitData('الأعداد والعد', 'نعد الأشياء ونقرأ الأعداد ونكتبها ونقارن بينها.', 'اكتب الأعداد من 1 إلى 20 ثم اختر أكبر عدد.', 'استعمل خط الأعداد.'),
          UnitData('الجمع', 'الجمع هو ضم مجموعتين لمعرفة العدد الكلي.', 'لديك 7 أقلام وأعطاك صديقك 5، كم أصبح لديك؟', 'ارسم الأقلام أو استعمل أصابعك.'),
          UnitData('الطرح', 'الطرح يعني إزالة جزء من مجموعة أو إيجاد الفرق.', 'كان معك 12 قطعة وأعطيت 4، كم بقي؟', 'ابدأ من 12 وارجع أربع خطوات.'),
          UnitData('الأشكال والقياس', 'نتعرف الأشكال الأساسية ونقارن الأطوال والأوزان.', 'اذكر شيئاً دائرياً وآخر مستطيلاً في البيت.', 'انظر إلى الأشياء من حولك.'),
        ]
      : middle
      ? const [
          UnitData('الأعداد حتى الآلاف', 'نقرأ الأعداد ونفككها إلى وحدات وعشرات ومئات وآلاف.', 'فكك العدد 3 482 إلى مراتبه.', 'اكتب قيمة كل رقم.'),
          UnitData('الجمع والطرح العمودي', 'نرتب الأرقام حسب مراتبها وننتبه إلى الاحتفاظ والاستلاف.', 'احسب 2 458 + 1 376 واشرح خطواتك.', 'ابدأ من الآحاد.'),
          UnitData('الضرب', 'الضرب جمع متكرر، ونستعمل الجداول لتسهيل الحساب.', 'احسب 24 × 6 بطريقتين.', 'جزّئ 24 إلى 20 و4.'),
          UnitData('القسمة', 'نوزع كمية بالتساوي ونحدد الحاصل والباقي.', 'وزع 47 حبة على 5 أطفال بالتساوي.', 'ما أكبر عدد يحصل عليه كل طفل؟'),
          UnitData('الكسور والقياس', 'الكسر جزء من كل، ونستعمل وحدات القياس المناسبة.', 'ارسم شكلاً يمثل ثلاثة أرباعه.', 'قسم الشكل إلى أجزاء متساوية.'),
          UnitData('الهندسة', 'نميز الزوايا والمضلعات ونتعرف المحيط.', 'كيف تحسب محيط مستطيل طوله 8 سم وعرضه 3 سم؟', 'اجمع أطوال الأضلاع.'),
        ]
      : const [
          UnitData('الأعداد الكبيرة والعشرية', 'نقرأ الأعداد الكبيرة والأعداد العشرية ونقارن بينها.', 'رتب 4.05 و4.5 و3.99 تصاعدياً.', 'قارن الجزء الصحيح أولاً.'),
          UnitData('العمليات الأربع', 'نختار العملية المناسبة ونرتب خطوات الحساب.', 'اشترت مدرسة 18 علبة في كل علبة 24 قلماً. كم قلماً؟', 'استعمل الضرب.'),
          UnitData('الكسور والأعداد العشرية', 'نقارن الكسور ونحول بعض الكسور إلى أعداد عشرية.', 'اكتب 1/2 و1/4 على شكل أعداد عشرية.', 'فكر في أجزاء الوحدة.'),
          UnitData('التناسب والمسائل', 'نستعمل جداول التناسب لحل مسائل الحياة اليومية.', 'إذا كان ثمن 3 دفاتر 150 دج، فما ثمن 7 دفاتر؟', 'احسب ثمن الدفتر الواحد.'),
          UnitData('المساحة والمحيط', 'نحسب محيط ومساحة المربع والمستطيل.', 'احسب مساحة مستطيل 12 سم × 5 سم.', 'المساحة طول في عرض.'),
          UnitData('تنظيم البيانات', 'نقرأ الجداول والمخططات ونستخلص النتائج.', 'أنشئ جدولاً يبين فاكهتك المفضلة لدى خمسة أصدقاء.', 'اجمع البيانات أولاً.'),
        ];
    final science = early
      ? const ['حواسي الخمس', 'النبات ينمو', 'الحيوانات وبيئاتها', 'الماء والهواء', 'الغذاء والنظافة']
      : middle
      ? const ['أعضاء الجسم ووظائفها', 'التغذية والتنفس', 'دورة حياة النبات', 'حالات المادة', 'الضوء والظل', 'المحيط وحمايته']
      : const ['الجهاز الهضمي والتنفسي', 'التوازن الغذائي والصحة', 'التكاثر عند النباتات', 'الماء في الطبيعة', 'الكهرباء والمغناطيس', 'الطاقة والبيئة'];
    final unitsFor = (List<String> names, String subject) => names.map((n) => UnitData(
      n, 'اكتشف مفهوم $n من خلال الملاحظة والأمثلة والأنشطة المرتبطة بحياتك اليومية.',
      'اكتب ما تعرفه عن $n، ثم اذكر مثالاً من محيطك.', 'لاحظ، قارن، ثم استنتج بنفسك.')).toList();
    final list = <SubjectData>[
      SubjectData('اللغة العربية', '📝', 'ar', arabic),
      SubjectData('الرياضيات', '➗', 'ar', math),
      SubjectData('التربية العلمية', '🌱', 'ar', unitsFor(science, 'العلوم')),
      SubjectData('التربية الإسلامية', '🌙', 'ar', unitsFor(early
        ? ['الصدق والأمانة', 'النظافة والطهارة', 'بر الوالدين', 'آداب التعامل']
        : middle ? ['الإيمان والقيم', 'السيرة النبوية', 'العبادات', 'التكافل والرحمة', 'حسن الخلق']
        : ['القيم الإسلامية في الحياة', 'السيرة والاقتداء', 'العبادات وأثرها', 'المسؤولية والإحسان'], 'الإسلامية')),
      SubjectData('التربية المدنية', '🤝', 'ar', unitsFor(early
        ? ['أنا وأسرتي', 'مدرستي وحقوقي', 'قواعد السلامة']
        : middle ? ['الحقوق والواجبات', 'التعاون والمواطنة', 'المؤسسات والخدمات', 'السلامة والبيئة']
        : ['المواطنة والمسؤولية', 'الدستور والمؤسسات', 'التضامن والعمل الجماعي', 'حماية الممتلكات العامة'], 'المدنية')),
      SubjectData('التربية الفنية', '🎨', 'ar', unitsFor(early
        ? ['الألوان الأساسية', 'الخطوط والأشكال', 'الرسم والتلوين']
        : middle ? ['مزج الألوان', 'التكوين الفني', 'الأشغال اليدوية', 'الإيقاع والتعبير']
        : ['المنظور والتكوين', 'التعبير الفني', 'الفنون والتراث', 'مشروع فني متكامل'], 'الفنية')),
    ];
    list.add(SubjectData('اللغة الإنجليزية', '🇬🇧', 'en', (early
      ? ['The alphabet', 'Greetings', 'Numbers 1–10', 'Colours', 'My family']
      : middle
        ? ['The alphabet', 'Greetings and introductions', 'Numbers and colours', 'My family and school', 'Simple sentences']
        : ['Reading comprehension', 'Grammar and vocabulary', 'Daily routines', 'Writing a paragraph', 'Communication'])
      .map((n) => UnitData(n, 'Learn the topic through examples and simple activities.', 'Write a few sentences about this topic.', 'Read carefully and use words you already know.')).toList()));
    if (!early) {
      list.add(SubjectData('التاريخ والجغرافيا', '🌍', 'ar', unitsFor(middle
        ? ['الزمن والتاريخ', 'مصادر التاريخ', 'الخريطة والاتجاهات', 'الجزائر ومظاهر سطحها']
        : ['محطات من تاريخ الجزائر', 'الشخصيات والأحداث التاريخية', 'الموقع الجغرافي للجزائر', 'التضاريس والمناخ والسكان'], 'الاجتماعيات')));
    }
    return list;
  }
}

class SubjectPage extends StatelessWidget {
  final SubjectData subject;
  const SubjectPage({super.key, required this.subject});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(subject.name)),
    body: ListView(padding: const EdgeInsets.all(14), children: [
      Text('${subject.emoji} ${subject.name}', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('وحدات مخصصة لـ ${store.grade}', style: const TextStyle(color: Colors.black54)),
      ...subject.units.asMap().entries.map((entry) => Card(child: ListTile(
        leading: CircleAvatar(child: Text('${entry.key + 1}')),
        title: Text(entry.value.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(entry.value.explanation, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => pushPage(context, LessonPage(subject: subject, unit: entry.value, index: entry.key))))),
    ]));
}

class LessonPage extends StatefulWidget {
  final SubjectData subject; final UnitData unit; final int index;
  const LessonPage({super.key, required this.subject, required this.unit, required this.index});
  @override
  State<LessonPage> createState() => _LessonPageState();
}
class _LessonPageState extends State<LessonPage> {
  final answer = TextEditingController();
  String message = '';
  String? answerKey;
  @override
  void initState() {
    super.initState();
    answerKey = '${store.grade}_${widget.subject.name}_${widget.unit.title}';
    answer.text = store.answers[answerKey] ?? '';
  }
  @override
  void dispose() { answer.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final lang = widget.subject.language == 'en' ? 'en-US' : 'ar-DZ';
    final key = answerKey!;
    return Scaffold(appBar: AppBar(title: Text(widget.unit.title)), body: ListView(padding: const EdgeInsets.all(17), children: [
      Text(widget.subject.emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 55)),
      Text(widget.unit.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      _InfoPanel(title: 'أتعلم', text: widget.unit.explanation, color: const Color(0xFFECE7FF)),
      const SizedBox(height: 10),
      _InfoPanel(title: 'أتحدى نفسي', text: widget.unit.question, color: const Color(0xFFE3F4FF)),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: () => speech.say('${widget.unit.title}. ${widget.unit.explanation}. ${widget.unit.question}', lang: lang),
        icon: const Icon(Icons.volume_up), label: const Text('استمع إلى الدرس')),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: () => pushPage(context, PracticePage(subject: widget.subject, unit: widget.unit)),
        icon: const Icon(Icons.quiz), label: const Text('ابدأ التمارين التفاعلية')),
      const SizedBox(height: 10),
      TextField(controller: answer, minLines: 4, maxLines: 8,
        decoration: const InputDecoration(labelText: 'مساحة تفكيري وإجابتي', alignLabelWithHint: true, border: OutlineInputBorder())),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () {
        if (answer.text.trim().isEmpty) {
          setState(() => message = 'خذ وقتك وفكر، ثم اكتب ما توصلت إليه.');
          return;
        }
        store.saveAnswer(key, answer.text.trim());
        setState(() => message = 'تم حفظ إجابتك. أحسنت على المحاولة! ⭐ أكمل التمرين التفاعلي للحصول على النجوم بعد تصحيح الإجابات.');
      }, icon: const Icon(Icons.task_alt), label: const Text('حفظ عملي')),
      if (message.isNotEmpty) Padding(padding: const EdgeInsets.all(12), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
    ]));
  }
}

class PracticeQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  const PracticeQuestion(this.prompt, this.options, this.correctIndex, this.explanation);
}

class PracticePage extends StatefulWidget {
  final SubjectData subject;
  final UnitData unit;
  const PracticePage({super.key, required this.subject, required this.unit});
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late final List<PracticeQuestion> questions;
  int current = 0;
  int score = 0;
  int? selected;
  bool checked = false;
  bool finished = false;
  String get practiceKey => 'practice_${store.grade}_${widget.subject.name}_${widget.unit.title}';

  @override
  void initState() {
    super.initState();
    questions = _makeQuestions(widget.subject, widget.unit, store.grade);
  }

  List<PracticeQuestion> _makeQuestions(SubjectData subject, UnitData unit, String grade) {
    final title = unit.title.toLowerCase();
    if (subject.name == 'الرياضيات') {
      final level = allGrades.indexOf(grade);
      final base = level <= 1 ? 20 : level <= 3 ? 100 : 500;
      final a = max(4, base ~/ 4), b = max(2, base ~/ 8);
      return [
        PracticeQuestion('احسب: $a + $b = ؟', ['$a', '${a+b}', '${a+b+2}', '${a-b}'], 1, 'الجمع يعني ضم العددين معاً.'),
        PracticeQuestion('احسب: ${a+b} - $b = ؟', ['$a', '$b', '${a+b}', '${a+1}'], 0, 'نطرح العدد الثاني من العدد الأول.'),
        PracticeQuestion('أي الأعداد أكبر؟', ['$a', '$b', '${a+b}', '${max(1,b-1)}'], 2, 'قارن قيمة الأعداد.'),
        PracticeQuestion('إذا قسمنا ${b*2} إلى مجموعتين متساويتين، كم في كل مجموعة؟', ['$b', '${b*2}', '${b+1}', '1'], 0, 'التقسيم المتساوي يعطي العدد نفسه في كل مجموعة.'),
        PracticeQuestion('ما ناتج $b × 2 ؟', ['$b', '${b+1}', '${b*2}', '${b*3}'], 2, 'الضرب جمع متكرر.'),
      ];
    }
    if (subject.language == 'en') {
      return const [
        PracticeQuestion('Choose the correct greeting:', ['Good morning', 'Good night', 'Goodbye', 'Thank you'], 0, '“Good morning” is used in the morning.'),
        PracticeQuestion('What is the plural of “book”?', ['bookes', 'books', 'book', 'booking'], 1, 'Add s to many English nouns to make the plural.'),
        PracticeQuestion('Choose the correct meaning of “apple”:', ['تفاحة', 'مدرسة', 'قلم', 'باب'], 0, 'Apple means تفاحة.'),
        PracticeQuestion('Complete: I ___ a pupil.', ['am', 'are', 'is', 'be'], 0, 'With I, use am.'),
        PracticeQuestion('Which word is a colour?', ['Seven', 'Blue', 'Family', 'School'], 1, 'Blue is a colour.'),
      ];
    }
    if (subject.name == 'اللغة العربية') {
      if (title.contains('حروف')) return const [
        PracticeQuestion('أي كلمة تبدأ بحرف ب؟', ['باب', 'قلم', 'شمس', 'نهر'], 0, 'لاحظ الحرف الأول من الكلمة.'),
        PracticeQuestion('ما الحرف الأخير في كلمة كتاب؟', ['ك', 'ت', 'ا', 'ب'], 3, 'اقرأ الكلمة من اليمين إلى اليسار.'),
        PracticeQuestion('أي كلمة تحتوي على حرف م؟', ['ورد', 'قمر', 'بيت', 'نار'], 1, 'ابحث عن حرف م داخل الكلمة.'),
        PracticeQuestion('كم حرفاً في كلمة أسد؟', ['2', '3', '4', '5'], 1, 'أ، س، د.'),
        PracticeQuestion('اختر كلمة تبدأ بحرف س:', ['سمكة', 'تفاح', 'باب', 'قمر'], 0, 'سمكة تبدأ بحرف السين.'),
      ];
      return const [
        PracticeQuestion('أي الكلمات اسم؟', ['يلعب', 'مدرسة', 'اكتب', 'يقرأ'], 1, 'الاسم يدل على إنسان أو مكان أو شيء.'),
        PracticeQuestion('أي جملة تبدأ بفعل؟', ['الجو جميل', 'الولد نشيط', 'قرأ التلميذ', 'الحديقة واسعة'], 2, 'الجملة الفعلية تبدأ بفعل.'),
        PracticeQuestion('ما مثنى كلمة كتاب؟', ['كتب', 'كتابان', 'كاتب', 'مكتبة'], 1, 'المثنى يدل على اثنين.'),
        PracticeQuestion('ما جمع كلمة تلميذ؟', ['تلميذان', 'تلاميذ', 'تلميذة', 'تعليم'], 1, 'تلاميذ جمع تلميذ.'),
        PracticeQuestion('اختر علامة الاستفهام:', ['.', '،', '؟', '!'], 2, 'نضع علامة الاستفهام في نهاية السؤال.'),
      ];
    }
    if (subject.name == 'التربية العلمية') return const [
      PracticeQuestion('أي جزء من النبات يمتص الماء من التربة؟', ['الزهرة', 'الجذر', 'الثمرة', 'الورقة'], 1, 'الجذور تمتص الماء والأملاح.'),
      PracticeQuestion('ما الذي تحتاجه النبتة لتنمو؟', ['الماء والضوء', 'الحجارة فقط', 'الظلام دائماً', 'الرمل الجاف فقط'], 0, 'تحتاج النباتات إلى الماء والضوء والهواء.'),
      PracticeQuestion('أي حاسة نستخدمها لسماع الأصوات؟', ['البصر', 'الشم', 'السمع', 'الذوق'], 2, 'الأذن عضو السمع.'),
      PracticeQuestion('في أي حالة يكون الثلج؟', ['سائلة', 'صلبة', 'غازية', 'بلا شكل'], 1, 'الثلج ماء في الحالة الصلبة.'),
      PracticeQuestion('أي سلوك يحافظ على البيئة؟', ['رمي النفايات', 'تلويث الماء', 'غرس الأشجار', 'كسر الأغصان'], 2, 'غرس الأشجار يساعد البيئة.'),
    ];
    if (subject.name == 'التربية المدنية') return const [
      PracticeQuestion('ماذا نفعل للمحافظة على المدرسة؟', ['نكتب على الجدران', 'نحافظ على النظافة', 'نكسر الطاولات', 'نرمي الأوراق'], 1, 'المدرسة ملك للجميع.'),
      PracticeQuestion('أي مما يلي حق للطفل؟', ['التعلم', 'إيذاء الآخرين', 'إتلاف الممتلكات', 'التغيب الدائم'], 0, 'التعليم من حقوق الطفل.'),
      PracticeQuestion('كيف نعمل في فريق؟', ['نتشاجر', 'نتعاون', 'نرفض المشاركة', 'نسخر من الآخرين'], 1, 'التعاون يساعد على النجاح.'),
      PracticeQuestion('ماذا تعني إشارة المرور الحمراء؟', ['انطلق', 'توقف', 'أسرع', 'العب'], 1, 'الأحمر يعني التوقف.'),
      PracticeQuestion('من الممتلكات العامة:', ['حديقة الحي', 'حقيبتي', 'قلمي', 'كتابي الشخصي'], 0, 'الممتلكات العامة يستفيد منها الجميع.'),
    ];
    if (subject.name == 'التربية الإسلامية') return const [
      PracticeQuestion('ما السلوك الذي يدل على الصدق؟', ['قول الحقيقة', 'الكذب', 'الغش', 'إخفاء الأمانة'], 0, 'الصدق قول الحقيقة.'),
      PracticeQuestion('كيف نعامل الوالدين؟', ['بالإحسان', 'بالإهمال', 'بالصراخ', 'بعدم الاحترام'], 0, 'الإحسان إلى الوالدين خلق كريم.'),
      PracticeQuestion('ماذا نفعل قبل الصلاة؟', ['نتوضأ', 'نلعب', 'ننام', 'نأكل'], 0, 'الوضوء من شروط الصلاة.'),
      PracticeQuestion('أي صفة يحبها الناس؟', ['الأمانة', 'الخيانة', 'السخرية', 'الظلم'], 0, 'الأمانة خلق حسن.'),
      PracticeQuestion('ماذا نقول عند مساعدة الآخرين؟', ['كلمة طيبة', 'كلاماً جارحاً', 'لا شيء دائماً', 'سخرية'], 0, 'الكلمة الطيبة من حسن الخلق.'),
    ];
    return const [
      PracticeQuestion('ما أفضل خطوة قبل تنفيذ أي عمل؟', ['التخطيط', 'التسرع', 'إهمال الأدوات', 'عدم التفكير'], 0, 'التخطيط يساعد على تنظيم العمل.'),
      PracticeQuestion('أي اختيار يدل على الملاحظة الجيدة؟', ['تسجيل ما نراه', 'التخمين فقط', 'تجاهل التفاصيل', 'نسخ الإجابة'], 0, 'الملاحظة الدقيقة أساس التعلم.'),
      PracticeQuestion('إذا أخطأت في إجابة، ماذا تفعل؟', ['أحاول وأتعلم', 'أتوقف نهائياً', 'أحذف كل شيء', 'أرفض التصحيح'], 0, 'الخطأ فرصة للتعلم.'),
      PracticeQuestion('ما الذي يجعل العمل منظماً؟', ['ترتيب الخطوات', 'الفوضى', 'الاستعجال', 'إهمال الوقت'], 0, 'ترتيب الخطوات يجعل العمل أوضح.'),
      PracticeQuestion('لماذا نراجع العمل بعد إنجازه؟', ['لاكتشاف الأخطاء', 'لإضاعة الوقت', 'لإخفاء النتيجة', 'لإيقاف التعلم'], 0, 'المراجعة تحسن جودة العمل.'),
    ];
  }

  void choose(int index) {
    if (checked || finished) return;
    setState(() => selected = index);
  }

  void checkAnswer() {
    if (selected == null) return;
    final correct = selected == questions[current].correctIndex;
    setState(() {
      checked = true;
      if (correct) score++;
    });
  }

  void next() {
    if (current < questions.length - 1) {
      setState(() { current++; selected = null; checked = false; });
    } else {
      setState(() => finished = true);
      if (score >= 3) store.reward(practiceKey, amount: score >= 5 ? 3 : 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('نتيجة التمارين')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 76)),
                Text(
                  '$score / ${questions.length}',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: purple,
                  ),
                ),
                Text(
                  score == 5
                      ? 'ممتاز! إجابات رائعة.'
                      : score >= 3
                          ? 'أحسنت! واصل التدريب.'
                          : 'بداية جيدة، أعد المحاولة لتتحسن.',
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.check),
                  label: const Text('العودة إلى الدرس'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = questions[current];
    return Scaffold(
      appBar: AppBar(title: const Text('تمارين تفاعلية')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.subject.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('السؤال ${current + 1} من ${questions.length}'),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (current + (checked ? 1 : 0)) / questions.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 22),
          _InfoPanel(
            title: widget.unit.title,
            text: q.prompt,
            color: const Color(0xFFECE7FF),
          ),
          const SizedBox(height: 14),
          ...q.options.asMap().entries.map((entry) {
            final isCorrect = entry.key == q.correctIndex;
            final isSelected = selected == entry.key;
            Color? color;
            if (checked && isCorrect) {
              color = Colors.green.shade100;
            } else if (checked && isSelected && !isCorrect) {
              color = Colors.red.shade100;
            }
            return Card(
              color: color,
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(String.fromCharCode(65 + entry.key)),
                ),
                title: Text(
                  entry.value,
                  textDirection: widget.subject.language == 'en'
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                ),
                trailing: checked && isCorrect
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: checked ? null : () => choose(entry.key),
                selected: isSelected,
              ),
            );
          }),
          if (checked)
            _InfoPanel(
              title: selected == q.correctIndex
                  ? 'إجابة صحيحة ⭐'
                  : 'حاول مرة أخرى',
              text: q.explanation,
              color: selected == q.correctIndex
                  ? const Color(0xFFE2F5E8)
                  : const Color(0xFFFFE9E7),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: checked
                ? next
                : selected == null
                    ? null
                    : checkAnswer,
            child: Text(
              checked
                  ? (current == questions.length - 1
                      ? 'عرض النتيجة'
                      : 'السؤال التالي')
                  : 'تحقق من الإجابة',
            ),
          ),
          Text(
            'النقاط: $score',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

}

class _InfoPanel extends StatelessWidget {
  final String title, text; final Color color;
  const _InfoPanel({required this.title, required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5), Text(text, style: const TextStyle(fontSize: 16, height: 1.5)),
    ]));
}

class KnowledgeCityPage extends StatelessWidget {
  const KnowledgeCityPage({super.key});
  @override
  Widget build(BuildContext context) {
    final worlds = [
      ('🔤', 'عالم الحروف', 'حروف وأصوات وكلمات', const LettersWorldPage()),
      ('🔢', 'مملكة الأعداد', 'عدّ وحساب وتحديات', const NumbersWorldPage()),
      ('🐾', 'محمية الحيوانات', 'حيوانات وبيئاتها', const AnimalsWorldPage()),
      ('🌈', 'بيت الألوان والأشكال', 'ألوان وأشكال وملاحظة', const ColorsWorldPage()),
      ('🧭', 'مستكشف الطبيعة', 'البيئة والطقس والنبات', const NatureWorldPage()),
      ('💡', 'ركن الاختراعات', 'أفكار ومخترعون وتجريب', const InventorsPage()),
    ];
    return Scaffold(appBar: AppBar(title: const Text('مدينة المعرفة')),
      body: ListView(padding: const EdgeInsets.all(15), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF7252BD), Color(0xFF3E9DBA)]),
          borderRadius: BorderRadius.circular(22)),
          child: const Column(children: [
            Text('🏰', style: TextStyle(fontSize: 54)),
            Text('مرحباً في مدينتك!', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
            Text('كل باب يخفي اكتشافاً جديداً', style: TextStyle(color: Colors.white)),
          ])),
        const SizedBox(height: 12),
        ...worlds.map((w) => Card(child: ListTile(
          leading: Text(w.$1, style: const TextStyle(fontSize: 32)),
          title: Text(w.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(w.$3), trailing: const Icon(Icons.chevron_left),
          onTap: () => pushPage(context, w.$4)))),
      ]));
  }
}

class LearningCard {
  final String emoji, title, detail;
  const LearningCard(this.emoji, this.title, this.detail);
}

class FlashWorldPage extends StatelessWidget {
  final String title; final List<LearningCard> cards;
  const FlashWorldPage({super.key, required this.title, required this.cards});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)),
    body: ListView(padding: const EdgeInsets.all(15), children: [
      ...cards.map((c) => Card(child: ListTile(
        leading: Text(c.emoji, style: const TextStyle(fontSize: 32)),
        title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(c.detail),
        trailing: IconButton(icon: const Icon(Icons.volume_up), onPressed: () => speech.say('${c.title}. ${c.detail}')),
      ))),
    ]));
}

class LettersWorldPage extends StatelessWidget {
  const LettersWorldPage({super.key});
  @override
  Widget build(BuildContext context) => FlashWorldPage(title: 'عالم الحروف', cards: const [
    LearningCard('أ', 'ألف', 'أسد، أرنب، أم'),
    LearningCard('ب', 'باء', 'باب، بطة، بحر'),
    LearningCard('ت', 'تاء', 'تفاح، تاج، تمر'),
    LearningCard('ث', 'ثاء', 'ثعلب، ثوب'),
    LearningCard('ج', 'جيم', 'جمل، جبل، جرس'),
    LearningCard('ح', 'حاء', 'حصان، حليب، حديقة'),
    LearningCard('خ', 'خاء', 'خبز، خروف، خوخ'),
    LearningCard('د', 'دال', 'دب، دفتر، دجاجة'),
    LearningCard('ر', 'راء', 'رمان، ريشة، رجل'),
    LearningCard('س', 'سين', 'سمكة، سيارة، سماء'),
    LearningCard('ش', 'شين', 'شمس، شجرة، شمعة'),
    LearningCard('ص', 'صاد', 'صقر، صندوق، صابون'),
    LearningCard('ع', 'عين', 'عين، عصفور، عنب'),
    LearningCard('ف', 'فاء', 'فراشة، فم، فيل'),
    LearningCard('ق', 'قاف', 'قمر، قلم، قطة'),
    LearningCard('ك', 'كاف', 'كتاب، كرة، كلب'),
    LearningCard('ل', 'لام', 'ليمون، لعبة، لسان'),
    LearningCard('م', 'ميم', 'موز، مدرسة، مفتاح'),
    LearningCard('ن', 'نون', 'نحلة، نجم، نافذة'),
    LearningCard('هـ', 'هاء', 'هلال، هدية، هاتف'),
    LearningCard('و', 'واو', 'وردة، وجه، وطن'),
    LearningCard('ي', 'ياء', 'يد، يمامة، ياسمين'),
  ]);
}

class NumbersWorldPage extends StatelessWidget {
  const NumbersWorldPage({super.key});
  @override
  Widget build(BuildContext context) => FlashWorldPage(title: 'مملكة الأعداد', cards: const [
    LearningCard('0', 'صفر', 'لا شيء في المجموعة'),
    LearningCard('1', 'واحد', 'عنصر واحد'),
    LearningCard('2', 'اثنان', 'زوج من الأشياء'),
    LearningCard('3', 'ثلاثة', 'ثلاثة عناصر'),
    LearningCard('4', 'أربعة', 'أربعة عناصر'),
    LearningCard('5', 'خمسة', 'أصابع اليد الواحدة'),
    LearningCard('6', 'ستة', 'ثلاثة أزواج'),
    LearningCard('7', 'سبعة', 'سبعة أيام في الأسبوع'),
    LearningCard('8', 'ثمانية', 'ثمانية أضلاع في شكل مثمن'),
    LearningCard('9', 'تسعة', 'ثلاث مجموعات من ثلاثة'),
    LearningCard('10', 'عشرة', 'عشرة آحاد تساوي عشرة'),
    LearningCard('20', 'عشرون', 'عشرتان'),
    LearningCard('50', 'خمسون', 'خمس عشرات'),
    LearningCard('100', 'مئة', 'عشر عشرات'),
    LearningCard('1000', 'ألف', 'عشرة مئات'),
  ]);
}

class AnimalsWorldPage extends StatelessWidget {
  const AnimalsWorldPage({super.key});
  @override
  Widget build(BuildContext context) => FlashWorldPage(title: 'محمية الحيوانات', cards: const [
    LearningCard('🦁', 'الأسد', 'حيوان ثديي يعيش في البرية ويُعرف بقوته.'),
    LearningCard('🐘', 'الفيل', 'حيوان كبير له خرطوم طويل وأذنان واسعتان.'),
    LearningCard('🦒', 'الزرافة', 'تتميز برقبتها الطويلة وتعيش في إفريقيا.'),
    LearningCard('🐪', 'الجمل', 'يتكيف مع العيش في المناطق الصحراوية.'),
    LearningCard('🐬', 'الدلفين', 'ثديي يعيش في الماء ويتنفس الهواء.'),
    LearningCard('🐢', 'السلحفاة', 'لها درع يحمي جسمها.'),
    LearningCard('🦉', 'البومة', 'طائر يستطيع الرؤية جيداً في الضوء الخافت.'),
    LearningCard('🐝', 'النحلة', 'تساهم في تلقيح الأزهار وصنع العسل.'),
    LearningCard('🐧', 'البطريق', 'طائر لا يطير ويجيد السباحة.'),
    LearningCard('🦋', 'الفراشة', 'تمر بمراحل تحول خلال حياتها.'),
    LearningCard('🐈', 'القط', 'حيوان أليف يحب اللعب والنظافة.'),
    LearningCard('🐄', 'البقرة', 'حيوان عاشب يربى في المزارع.'),
    LearningCard('🐟', 'السمكة', 'تعيش في الماء وتتنفس بالخياشيم.'),
    LearningCard('🐸', 'الضفدع', 'يعيش جزءاً من حياته في الماء وجزءاً على اليابسة.'),
    LearningCard('🦊', 'الثعلب', 'حيوان بري سريع الحركة.'),
    LearningCard('🐜', 'النملة', 'حشرة اجتماعية تعمل ضمن جماعات.'),
  ]);
}

class ColorsWorldPage extends StatelessWidget {
  const ColorsWorldPage({super.key});
  @override
  Widget build(BuildContext context) => FlashWorldPage(title: 'بيت الألوان والأشكال', cards: const [
    LearningCard('🔴', 'الأحمر', 'لون نراه في التفاح والطماطم.'),
    LearningCard('🔵', 'الأزرق', 'لون السماء الصافية والبحر.'),
    LearningCard('🟡', 'الأصفر', 'لون الشمس والليمون.'),
    LearningCard('🟢', 'الأخضر', 'لون أوراق كثير من النباتات.'),
    LearningCard('🟣', 'البنفسجي', 'لون بعض الأزهار.'),
    LearningCard('🟠', 'البرتقالي', 'لون البرتقال والجزر.'),
    LearningCard('⚫', 'الأسود', 'لون داكن.'),
    LearningCard('⚪', 'الأبيض', 'لون الثلج النقي.'),
    LearningCard('🔺', 'المثلث', 'شكل له ثلاثة أضلاع وثلاث زوايا.'),
    LearningCard('🟦', 'المربع', 'شكل له أربعة أضلاع متساوية.'),
    LearningCard('⚪', 'الدائرة', 'شكل مستدير ليس له أضلاع مستقيمة.'),
    LearningCard('▭', 'المستطيل', 'شكل له أربعة أضلاع وزواياه قائمة.'),
  ]);
}

class NatureWorldPage extends StatelessWidget {
  const NatureWorldPage({super.key});
  @override
  Widget build(BuildContext context) => FlashWorldPage(title: 'مستكشف الطبيعة', cards: const [
    LearningCard('☀️', 'الشمس', 'تمد الأرض بالضوء والحرارة.'),
    LearningCard('🌧️', 'المطر', 'يساعد على سقي النباتات وملء الأنهار.'),
    LearningCard('🌬️', 'الهواء', 'نحتاجه للتنفس ولا نراه عادة.'),
    LearningCard('🌳', 'الشجرة', 'توفر الظل وتساعد في تنقية الهواء.'),
    LearningCard('🌊', 'الماء', 'ضروري لحياة الإنسان والحيوان والنبات.'),
    LearningCard('♻️', 'إعادة التدوير', 'نستفيد من بعض المواد بدلاً من رميها.'),
    LearningCard('🌍', 'الأرض', 'كوكبنا الذي نعيش عليه.'),
    LearningCard('🌙', 'القمر', 'نراه مضيئاً لأنه يعكس ضوء الشمس.'),
  ]);
}

class InventorsPage extends StatelessWidget {
  const InventorsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('ركن الاختراعات')),
    body: ListView(padding: const EdgeInsets.all(16), children: const [
      _InfoPanel(title: '💡 فكرة اليوم', text: 'الاختراع يبدأ بسؤال: كيف نجعل شيئاً ما أفضل أو أسهل؟', color: Color(0xFFFFF0C9)),
      SizedBox(height: 10),
      _InfoPanel(title: '📐 تحدي البناء', text: 'صمم على الورق جسراً يصل بين ضفتين. ما المواد التي ستختارها؟ وكيف تجعله ثابتاً؟', color: Color(0xFFE8E3FF)),
      SizedBox(height: 10),
      _InfoPanel(title: '🌱 ابتكار صديق للبيئة', text: 'ابتكر فكرة لإعادة استعمال علبة فارغة بطريقة مفيدة وآمنة.', color: Color(0xFFDDF5E8)),
      SizedBox(height: 10),
      _InfoPanel(title: '🧠 سؤال المخترع', text: 'ما المشكلة الصغيرة في مدرستك التي تستطيع ابتكار حل لها؟ اكتب فكرتك وارسمها.', color: Color(0xFFDFF0FF)),
    ]));
}

class ScienceLabPage extends StatelessWidget {
  const ScienceLabPage({super.key});
  static const experiments = [
    ('🌱', 'إنبات بذرة', 'ضع حبة فاصولياء فوق قطن رطب داخل كأس شفاف. راقبها عدة أيام.', 'ما التغيرات التي لاحظتها؟'),
    ('🧲', 'قوة المغناطيس', 'قرّب مغناطيساً من مشابك ورق وأشياء آمنة مختلفة.', 'أي المواد انجذبت؟ وما القاسم المشترك بينها؟'),
    ('🧊', 'ذوبان الجليد', 'ضع مكعب جليد في طبق واتركه في درجة حرارة الغرفة.', 'كيف تغيرت حالته؟'),
    ('🧂', 'الملح والماء', 'أضف قليلاً من الملح إلى كأس ماء وحرّك بملعقة.', 'ماذا حدث لحبيبات الملح؟'),
    ('🪵', 'يطفو أم يغوص؟', 'ضع قطعة خشب وغطاء بلاستيكي وحصاة في وعاء ماء.', 'توقع أيها يطفو ثم سجل ما رأيت.'),
    ('🌞', 'رحلة الظل', 'راقب ظل جسم ثابت في الصباح ثم بعد مدة من مكان آمن.', 'كيف تغير اتجاه الظل وطوله؟'),
    ('💧', 'التبخر', 'ضع كمية قليلة من الماء في صحن واتركه أياماً في مكان آمن.', 'ماذا حدث لكمية الماء؟'),
    ('🍃', 'الهواء يحرك', 'علق شريطاً ورقياً خفيفاً قرب نافذة مفتوحة.', 'ما الدليل على حركة الهواء؟'),
    ('🔊', 'اهتزاز وصوت', 'ثبت مسطرة على حافة طاولة واضغط طرفها برفق ثم اتركه.', 'ماذا تلاحظ عند سماع الصوت؟'),
    ('🌿', 'أجزاء النبات', 'افحص نبتة صغيرة أو صورة واضحة لها ولاحظ الجذر والساق والأوراق.', 'ما وظيفة كل جزء تتوقعها؟'),
    ('🧪', 'ألوان الماء', 'ضع قطرة ملون غذائي في كأس ماء وراقب انتشار اللون.', 'كيف انتشر اللون في الماء؟'),
    ('☁️', 'مراقبة الطقس', 'سجل حالة السماء والحرارة والرياح لثلاثة أيام.', 'ما أوجه الاختلاف بين الأيام؟'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مختبر العلوم')),
    body: ListView(padding: const EdgeInsets.all(14), children: [
      const Card(color: Color(0xFFDDF5E8), child: Padding(padding: EdgeInsets.all(15),
        child: Text('🧑‍🔬 مختبر الملاحظ الصغير\nنفّذ الأنشطة بمرافقة شخص بالغ. لا تتذوق المواد، ولا تستخدم النار أو الكهرباء أو مواد التنظيف.', style: TextStyle(fontSize: 16, height: 1.5)))),
      ...experiments.map((e) => Card(child: ListTile(
        leading: Text(e.$1, style: const TextStyle(fontSize: 30)),
        title: Text(e.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(e.$3, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => pushPage(context, ExperimentPage(experiment: e))))),
    ]));
}

class ExperimentPage extends StatefulWidget {
  final (String, String, String, String) experiment;
  const ExperimentPage({super.key, required this.experiment});
  @override
  State<ExperimentPage> createState() => _ExperimentPageState();
}
class _ExperimentPageState extends State<ExperimentPage> {
  final prediction = TextEditingController(), observation = TextEditingController(), conclusion = TextEditingController();
  String? journalKey;
  @override
  void initState() {
    super.initState();
    journalKey = 'lab_${store.grade}_${widget.experiment.$2}';
    final saved = store.answers[journalKey!] ?? '';
    final parts = saved.split('\n');
    if (parts.isNotEmpty) prediction.text = parts[0];
    if (parts.length > 1) observation.text = parts[1];
    if (parts.length > 2) conclusion.text = parts.sublist(2).join('\n');
  }
  @override
  void dispose() { prediction.dispose(); observation.dispose(); conclusion.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final e = widget.experiment;
    return Scaffold(appBar: AppBar(title: Text(e.$2)), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(e.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 60)),
      Text(e.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 15),
      _InfoPanel(title: 'خطوات النشاط', text: e.$3, color: const Color(0xFFE3F4FF)),
      const SizedBox(height: 12),
      _JournalInput(label: 'أتوقع أن...', controller: prediction),
      _JournalInput(label: 'ماذا لاحظت؟', controller: observation),
      _JournalInput(label: e.$4, controller: conclusion),
      FilledButton(onPressed: () {
        final key = journalKey!;
        store.saveAnswer(key, '${prediction.text}\n${observation.text}\n${conclusion.text}');
        store.reward(key);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حُفظت صفحة دفتر المختبر ⭐')));
      }, child: const Text('حفظ ملاحظات التجربة')),
    ]));
  }
}
class _JournalInput extends StatelessWidget {
  final String label; final TextEditingController controller;
  const _JournalInput({required this.label, required this.controller});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12),
    child: TextField(controller: controller, minLines: 2, maxLines: 4,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), alignLabelWithHint: true)));
}

class StoriesPage extends StatelessWidget {
  const StoriesPage({super.key});
  static const stories = [
    ('🌳', 'الشجرة التي أحبت الماء', ['في قرية هادئة، نمت شجرة صغيرة قرب مدرسة جميلة. كانت أوراقها عطشى في أيام الصيف.', 'اتفق الأطفال على سقيها كل صباح، ووضعوا حولها سياجاً صغيراً يحميها.', 'كبرت الشجرة وصار ظلها مكاناً للقراءة والراحة. فهم الأطفال أن حماية الطبيعة مسؤولية الجميع.']),
    ('🐢', 'السلحفاة المثابرة', ['قررت سلحفاة صغيرة أن تصل إلى التل لترى الوادي من الأعلى.', 'كان الطريق طويلاً، فتوقفت عندما تعبت، ثم تابعت بخطوات هادئة وثابتة.', 'وصلت إلى القمة عند الغروب. تعلمت أن المثابرة والتخطيط يساعداننا على بلوغ أهدافنا.']),
    ('⭐', 'نجمة التعاون', ['أراد تلاميذ القسم إنشاء حديقة صغيرة في ساحة المدرسة.', 'قسموا العمل: مجموعة تجهز التربة، وأخرى تزرع، وثالثة تسقي النباتات.', 'أصبحت الحديقة جميلة لأن كل واحد قدم جهداً صغيراً. التعاون يجعل العمل أسهل وأجمل.']),
    ('🐝', 'النحلة النشيطة', ['خرجت نحلة من خليتها تبحث عن رحيق الأزهار في الحقل.', 'تنقلت بين الأزهار، وكانت تحمل حبوب اللقاح من زهرة إلى أخرى.', 'عادت إلى خليتها وهي تعرف أن عملها يفيد النباتات أيضاً. لكل مخلوق دور في الطبيعة.']),
    ('📚', 'الكتاب السحري', ['دخلت ليلى مكتبة المدرسة فوجدت كتاباً قديماً ذا غلاف أزرق.', 'كلما قرأت صفحة اكتشفت مكاناً جديداً وشخصية تتعلم منها شيئاً مفيداً.', 'أغلقت الكتاب ووعدت نفسها أن تقرأ كل يوم. فالقراءة نافذة واسعة على العالم.']),
    ('💧', 'رحلة قطرة ماء', ['كانت قطرة ماء صغيرة داخل سحابة بيضاء تسافر فوق الجبال.', 'سقطت مع المطر على الأرض، فارتوت بها نبتة وشرب منها عصفور.', 'سخنت الشمس الماء فتبخر وصعد إلى السماء من جديد. هكذا تستمر دورة الماء.']),
    ('🐦', 'العصفور الصغير', ['وجدت سلمى عصفوراً صغيراً قرب شجرة في حديقة البيت.', 'لم تحمله بيدها، بل نادت جدها ليساعدها على التأكد من سلامته وإعادته إلى مكان آمن.', 'عاد العصفور إلى عشه. تعلمت سلمى أن الرفق بالحيوان يكون بحمايته دون إيذائه.']),
    ('🧹', 'مدرستي نظيفة', ['لاحظ أمين أوراقاً متناثرة في ساحة المدرسة بعد الاستراحة.', 'اقترح على زملائه جمعها ووضعها في سلة المهملات وفرز ما يمكن تدويره.', 'صارت الساحة أنظف، واتفق التلاميذ على المحافظة عليها كل يوم.']),
    ('🌞', 'صباح منظم', ['استيقظت مريم باكراً ورتبت فراشها وجهزت حقيبتها.', 'تناولت فطورها وراجعت جدولها قبل الذهاب إلى المدرسة.', 'وصلت مرتاحة ومستعدة للتعلم. عرفت أن تنظيم الوقت يمنحها بداية طيبة.']),
    ('🤝', 'الصديق الوفي', ['نسي ياسين قلمه في المنزل يوم النشاط الكتابي.', 'لاحظ صديقه الموقف فأعاره قلماً، ثم عملا معاً على ترتيب الأدوات بعد النشاط.', 'شكره ياسين ووعده أن يساعده عندما يحتاج. الصداقة عطاء واحترام متبادل.']),
    ('🚲', 'الطريق الآمن', ['كان رامي يحب ركوب دراجته في الحي.', 'تعلم أن يختار مكاناً آمناً، ويرتدي خوذته، ويحترم إشارات المرور.', 'صار يستمتع بدراجته مع الانتباه للطريق. الشجاعة الحقيقية أن نحمي أنفسنا والآخرين.']),
    ('🌱', 'بذرة الأمل', ['زرعت نور بذرة في علبة صغيرة ووضعتها قرب النافذة.', 'كانت تراقبها كل يوم وتسقيها بكمية مناسبة، لكنها لم تر شيئاً في الأيام الأولى.', 'بعد مدة ظهرت ورقة خضراء. فهمت نور أن الأشياء الجميلة تحتاج وقتاً وصبراً.']),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مكتبة الحكايات')),
    body: ListView(padding: const EdgeInsets.all(14), children: stories.map((s) => Card(child: ListTile(
      leading: Text(s.$1, style: const TextStyle(fontSize: 32)),
      title: Text(s.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('كتاب قصير • ثلاث صفحات'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => pushPage(context, StoryBook(story: s))))).toList()));
}

class StoryBook extends StatefulWidget {
  final (String, String, List<String>) story;
  const StoryBook({super.key, required this.story});
  @override
  State<StoryBook> createState() => _StoryBookState();
}
class _StoryBookState extends State<StoryBook> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    return Scaffold(appBar: AppBar(title: Text(s.$2)), body: Padding(padding: const EdgeInsets.all(17), child: Column(children: [
      Expanded(child: Container(width: double.infinity, padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: const Color(0xFFFFF0D6), borderRadius: BorderRadius.circular(25)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(s.$1, style: const TextStyle(fontSize: 70)),
          Text(s.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          Text(s.$3[page], textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, height: 1.7)),
          const SizedBox(height: 20),
          Text('صفحة ${page + 1} / ${s.$3.length}', style: const TextStyle(color: Colors.black54)),
        ]))),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: page == 0 ? null : () => setState(() => page--), child: const Text('السابق'))),
        const SizedBox(width: 10),
        Expanded(child: FilledButton(onPressed: () {
          if (page < s.$3.length - 1) setState(() => page++);
          else {
            store.reward('story_${store.grade}_${s.$2}');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أكملت قراءة القصة! ⭐')));
          }
        }, child: Text(page == s.$3.length - 1 ? 'إتمام القصة' : 'الصفحة التالية'))),
      ]),
      TextButton.icon(onPressed: () => speech.say(s.$3[page]), icon: const Icon(Icons.volume_up), label: const Text('استمع إلى الصفحة')),
    ])));
  }
}

class MathChallengePage extends StatefulWidget {
  const MathChallengePage({super.key});
  @override
  State<MathChallengePage> createState() => _MathChallengePageState();
}
class _MathChallengePageState extends State<MathChallengePage> {
  final input = TextEditingController();
  final random = Random();
  late int a, b, answer;
  late String op;
  int level = 1, solved = 0;
  bool answered = false;
  String feedback = '';
  @override
  void initState() { super.initState(); newQuestion(); }
  @override
  void dispose() { input.dispose(); super.dispose(); }
  void newQuestion() {
    final max = level == 1 ? 10 : level == 2 ? 50 : 200;
    a = random.nextInt(max) + 1;
    b = random.nextInt(max) + 1;
    final ops = level == 1 ? ['+', '-'] : ['+', '-', '×'];
    op = ops[random.nextInt(ops.length)];
    if (op == '-' && b > a) { final t = a; a = b; b = t; }
    if (op == '×') { a = random.nextInt(level == 2 ? 8 : 12) + 2; b = random.nextInt(level == 2 ? 8 : 12) + 2; }
    answer = op == '+' ? a + b : op == '-' ? a - b : a * b;
    input.clear();
    feedback = '';
    answered = false;
  }
  void check() {
    if (answered) return;
    final v = int.tryParse(input.text.trim());
    if (v == null) { setState(() => feedback = 'اكتب عدداً صحيحاً أولاً.'); return; }
    if (v == answer) {
      answered = true;
      solved++;
      final day = DateTime.now().toIso8601String().substring(0, 10);
      store.reward('math_challenge_${store.grade}_${day}_${level}_${a}_${op}_$b');
      setState(() => feedback = 'إجابة صحيحة! أحسنت يا بطل ⭐');
    } else {
      setState(() => feedback = 'حاول مرة أخرى. راجع العملية خطوة خطوة، فأنت قادر!');
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تحدي الرياضيات')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('اختر مستوى التحدي', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      SegmentedButton<int>(segments: const [
        ButtonSegment(value: 1, label: Text('سهل')),
        ButtonSegment(value: 2, label: Text('متوسط')),
        ButtonSegment(value: 3, label: Text('متقدم')),
      ], selected: {level}, onSelectionChanged: (v) => setState(() { level = v.first; newQuestion(); })),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(
        color: const Color(0xFFEAE4FF), borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          const Text('حل المسألة بنفسك', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Text('$a  $op  $b  =  ؟', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: navy)),
        ])),
      const SizedBox(height: 15),
      TextField(controller: input, keyboardType: TextInputType.number, textAlign: TextAlign.center,
        decoration: const InputDecoration(labelText: 'إجابتك', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      FilledButton(onPressed: answered ? null : check, child: const Text('تحقق من إجابتي')),
      if (feedback.isNotEmpty) Padding(padding: const EdgeInsets.all(12), child: Text(feedback, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))),
      OutlinedButton.icon(onPressed: () => setState(newQuestion), icon: const Icon(Icons.refresh), label: const Text('مسألة جديدة')),
      Text('المسائل الصحيحة: $solved', textAlign: TextAlign.center),
    ]));
}

class ReviewCenterPage extends StatelessWidget {
  const ReviewCenterPage({super.key});
  @override
  Widget build(BuildContext context) {
    final subjects = Curriculum.forGrade(store.grade);
    return Scaffold(appBar: AppBar(title: const Text('مركز المراجعة')),
      body: ListView(padding: const EdgeInsets.all(15), children: [
        const _InfoPanel(title: '🎯 كيف تراجع بذكاء؟', text: 'اختر مادة، اقرأ الفكرة، حاول الإجابة دون استعجال، ثم اكتب ما تحتاج إلى مراجعته مرة أخرى.', color: Color(0xFFFFF0C9)),
        const SizedBox(height: 12),
        Card(child: ListTile(leading: const Text('➗', style: TextStyle(fontSize: 28)),
          title: const Text('تحدي العمليات الحسابية', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('ثلاثة مستويات وأسئلة تتغير في كل مرة'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => pushPage(context, const MathChallengePage()))),
        ...subjects.map((s) => Card(child: ListTile(
          leading: Text(s.emoji, style: const TextStyle(fontSize: 27)),
          title: Text('مراجعة ${s.name}'),
          subtitle: Text('${s.units.length} محاور'),
          onTap: () => pushPage(context, SubjectPage(subject: s))))),
      ]));
  }
}

class DailyMissionPage extends StatefulWidget {
  const DailyMissionPage({super.key});
  @override
  State<DailyMissionPage> createState() => _DailyMissionPageState();
}
class _DailyMissionPageState extends State<DailyMissionPage> {
  final controller = TextEditingController();
  bool done = false;
  final missions = const [
    'اكتب ثلاثة أشياء ممتن لوجودها في حياتك.',
    'لاحظ نباتاً حولك وارسمه أو صفه في جملتين.',
    'حل مسألة جمع من تأليفك واشرح خطوات الحل.',
    'اقرأ فقرة قصيرة واستخرج منها كلمة جديدة.',
    'ساعد شخصاً في عمل مفيد ثم صف شعورك.',
    'اذكر طريقة واحدة لتوفير الماء في المنزل.',
    'اكتب سؤالاً علمياً تتمنى معرفة إجابته.',
  ];
  String get mission => missions[DateTime.now().day % missions.length];
  @override
  void initState() {
    super.initState();
    final key = 'daily_${DateTime.now().toIso8601String().substring(0, 10)}';
    controller.text = store.answers[key] ?? '';
    done = store.completed.contains(key);
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مهمة اليوم السرية')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('🧭', textAlign: TextAlign.center, style: TextStyle(fontSize: 65)),
      const Text('مهمة اليوم', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      _InfoPanel(title: 'مهمتك', text: mission, color: const Color(0xFFEAE4FF)),
      const SizedBox(height: 15),
      TextField(controller: controller, minLines: 4, maxLines: 7,
        decoration: const InputDecoration(labelText: 'سجّل إنجازك أو فكرتك', border: OutlineInputBorder(), alignLabelWithHint: true)),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: done ? null : () {
        if (controller.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب إنجازك أولاً')));
          return;
        }
        store.saveAnswer('daily_${DateTime.now().toIso8601String().substring(0, 10)}', controller.text.trim());
        store.reward('daily_${DateTime.now().toIso8601String().substring(0, 10)}', amount: 2);
        setState(() => done = true);
      }, icon: const Icon(Icons.stars), label: const Text('أنهيت المهمة')),
      if (done) const Text('رائع! فتحت مكافأة المهمة السرية 🎉', textAlign: TextAlign.center, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
    ]));
}

class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مهاراتي وقيمي')),
    body: ListView(padding: const EdgeInsets.all(15), children: const [
      _InfoPanel(title: '💛 الصدق', text: 'أقول الحقيقة وأتحمل مسؤولية أفعالي، حتى عندما يكون الاعتراف صعباً.', color: Color(0xFFFFE7E7)),
      SizedBox(height: 10),
      _InfoPanel(title: '🤝 التعاون', text: 'أشارك الآخرين وأستمع إلى أفكارهم وأحترم اختلافهم.', color: Color(0xFFE6F4FF)),
      SizedBox(height: 10),
      _InfoPanel(title: '🧠 التفكير الناقد', text: 'أسأل: ما الدليل؟ هل توجد طريقة أخرى؟ وأقارن قبل أن أقرر.', color: Color(0xFFECE7FF)),
      SizedBox(height: 10),
      _InfoPanel(title: '⏰ تنظيم الوقت', text: 'أقسم العمل إلى خطوات وأبدأ بالأهم وأترك وقتاً للراحة.', color: Color(0xFFFFF1D9)),
      SizedBox(height: 10),
      _InfoPanel(title: '🌍 المواطنة البيئية', text: 'أحافظ على الماء والطاقة والنباتات وأضع النفايات في مكانها.', color: Color(0xFFDDF5E8)),
      SizedBox(height: 10),
      _InfoPanel(title: '💪 الثقة والمثابرة', text: 'الخطأ فرصة للتعلم. أحاول من جديد وأطلب المساعدة عندما أحتاج.', color: Color(0xFFE5E9FF)),
    ]));
}

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}
class _MemoryPageState extends State<MemoryPage> {
  final icons = ['🍎', '🐱', '⭐', '🚗', '🌈', '⚽'];
  late List<String> cards;
  final Set<int> shown = {};
  final Set<int> matched = {};
  bool waiting = false;
  int moves = 0;
  int _roundToken = 0;
  @override
  void initState() { super.initState(); reset(); }
  void reset() {
    _roundToken++;
    cards = [...icons, ...icons]..shuffle(Random());
    shown.clear(); matched.clear(); waiting = false; moves = 0;
  }
  Future<void> reveal(int i) async {
    if (waiting || shown.contains(i) || matched.contains(i)) return;
    setState(() => shown.add(i));
    if (shown.length == 2) {
      moves++;
      final pair = shown.toList();
      if (cards[pair[0]] == cards[pair[1]]) {
        setState(() { matched.addAll(pair); shown.clear(); });
        if (matched.length == cards.length) {
          store.reward('memory_${store.grade}_${DateTime.now().toIso8601String().substring(0, 10)}');
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('وجدت كل الأزواج! ذاكرة رائعة ⭐')));
        }
      } else {
        waiting = true;
        final token = _roundToken;
        await Future.delayed(const Duration(milliseconds: 850));
        if (mounted && token == _roundToken) {
          setState(() { shown.clear(); waiting = false; });
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تحدي الذاكرة')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(14), child: Text('حاول إيجاد الصور المتشابهة. المحاولات: $moves', style: const TextStyle(fontSize: 17))),
      Expanded(child: GridView.builder(padding: const EdgeInsets.all(14), itemCount: cards.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemBuilder: (context, i) {
          final visible = shown.contains(i) || matched.contains(i);
          return InkWell(onTap: () => reveal(i), borderRadius: BorderRadius.circular(16),
            child: Container(decoration: BoxDecoration(
              color: matched.contains(i) ? const Color(0xFFDDF5E8) : visible ? Colors.white : purple,
              borderRadius: BorderRadius.circular(16), border: Border.all(color: purple, width: 1.2)),
              child: Center(child: Text(visible ? cards[i] : '؟', style: TextStyle(fontSize: visible ? 37 : 43, color: visible ? navy : Colors.white, fontWeight: FontWeight.bold)))));
        })),
      Padding(padding: const EdgeInsets.all(14), child: FilledButton.icon(onPressed: () => setState(reset),
        icon: const Icon(Icons.refresh), label: const Text('ابدأ من جديد'))),
    ]));
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});
  @override
  Widget build(BuildContext context) {
    final count = store.completed.length;
    return Scaffold(appBar: AppBar(title: const Text('إنجازاتي')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFE9B5), Color(0xFFFFF6DA)]),
          borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            const Text('🏆', style: TextStyle(fontSize: 62)),
            Text('${store.stars}', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900)),
            const Text('نجمة جمعتها'),
            Text('${store.points} نقطة • 🔥 ${store.dailyStreak} يوم متتالٍ'),
          ])),
        const SizedBox(height: 15),
        const Text('أوسمة رحلتك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        _BadgeRow(emoji: '🌱', title: 'بداية الرحلة', unlocked: count >= 1, detail: 'أكمل نشاطاً واحداً'),
        _BadgeRow(emoji: '📚', title: 'محب المعرفة', unlocked: count >= 5, detail: 'أكمل خمسة أنشطة'),
        _BadgeRow(emoji: '🚀', title: 'مستكشف نشيط', unlocked: count >= 10, detail: 'أكمل عشرة أنشطة'),
        _BadgeRow(emoji: '🌟', title: 'نجم متألق', unlocked: count >= 20, detail: 'أكمل عشرين نشاطاً'),
        const SizedBox(height: 12),
        Text('الأنشطة المحفوظة ($count)', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        if (store.completed.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('ستظهر إنجازاتك هنا. ابدأ أول نشاط!')),
        ...store.completed.map((e) => Card(child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: Text(e)))),
      ]));
  }
}
class _BadgeRow extends StatelessWidget {
  final String emoji, title, detail; final bool unlocked;
  const _BadgeRow({required this.emoji, required this.title, required this.detail, required this.unlocked});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: Text(unlocked ? emoji : '🔒', style: const TextStyle(fontSize: 28)),
    title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: unlocked ? navy : Colors.grey)),
    subtitle: Text(detail),
    trailing: Icon(unlocked ? Icons.verified : Icons.lock_outline, color: unlocked ? Colors.green : Colors.grey)));
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController name;
  late String grade;
  @override
  void initState() { super.initState(); name = TextEditingController(text: store.childName); grade = store.grade; }
  @override
  void dispose() { name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الإعدادات')),
    body: ListView(padding: const EdgeInsets.all(17), children: [
      const Text('ملف التلميذ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم التلميذ', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: grade, decoration: const InputDecoration(labelText: 'السنة الدراسية', border: OutlineInputBorder()),
        items: allGrades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() => grade = v ?? grade)),
      const SizedBox(height: 10),
      FilledButton(onPressed: () {
        store.updateProfile(name.text, grade);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الملف')));
      }, child: const Text('حفظ الملف')),
      const Divider(height: 30),
      SwitchListTile(title: const Text('القراءة الصوتية'), subtitle: const Text('تشغيل أو إيقاف المعلم الصوتي'),
        value: speech.enabled, onChanged: (v) async { setState(() => speech.enabled = v); await speech.saveSettings(); }),
      const Text('اختيار لغة النطق', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        ChoiceChip(label: Text('العربية ${speech.arabicAvailable ? '✓' : '!' }'), selected: speech.language == 'ar-DZ', onSelected: (_) async { setState(() => speech.language = 'ar-DZ'); await speech.saveSettings(); }),
        ChoiceChip(label: Text('English ${speech.englishAvailable ? '✓' : '!' }'), selected: speech.language == 'en-US', onSelected: (_) async { setState(() => speech.language = 'en-US'); await speech.saveSettings(); }),
      ]),
      const SizedBox(height: 8),
      Text('العربية: ${speech.arabicAvailable ? 'متاحة' : 'غير مثبتة'}  |  English: ${speech.englishAvailable ? 'Available' : 'Not installed'}', style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () async {
        await speech.refreshVoices();
        await speech.checkLanguages();
        if (!context.mounted) return;
        showModalBottomSheet(context: context, isScrollControlled: true, builder: (ctx) => SafeArea(
          child: SizedBox(height: 420, child: Column(children: [
            const Padding(padding: EdgeInsets.all(15), child: Text('الأصوات المتاحة على جهازك', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text('تظهر هنا الأصوات التي يوفرها محرك النطق المثبت. تنزيل أصوات جديدة يتم من إعدادات تحويل النص إلى كلام في الجهاز.')),
            Expanded(child: speech.voicesFor(speech.language).isEmpty
              ? const Center(child: Text('لا يوجد صوت لهذه اللغة على الهاتف. افتح إعدادات تحويل النص إلى كلام وثبّت صوتاً مناسباً.'))
              : ListView(children: speech.voicesFor(speech.language).map((v) => ListTile(
                  title: Text('${v['name'] ?? 'صوت'}'),
                  subtitle: Text('${v['locale'] ?? ''}'),
                  trailing: speech.voiceNames[speech.language.startsWith('en') ? 'en' : 'ar'] == v['name'] ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () async { await speech.selectVoice(speech.language, v['name']?.toString()); if (ctx.mounted) Navigator.pop(ctx); setState(() {}); },
                )).toList())),
            TextButton(onPressed: () async { await speech.selectVoice(speech.language, null); if (ctx.mounted) Navigator.pop(ctx); setState(() {}); }, child: const Text('الصوت الافتراضي')), 
          ]))));
      }, icon: const Icon(Icons.record_voice_over), label: const Text('عرض الأصوات المثبتة')),
      OutlinedButton.icon(onPressed: () async {
        final ok = await speech.say(speech.language == 'en-US' ? 'Hello! Welcome to My Smart School.' : 'مرحباً! أهلاً بك في مدرستي الذكية.', lang: speech.language);
        if (mounted && !ok) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(speech.lastError)));
      }, icon: const Icon(Icons.play_arrow), label: const Text('تجربة الصوت المختار')),
      const SizedBox(height: 16),
      const _InfoPanel(title: 'معلومة عن الأصوات', text: 'لا يستطيع التطبيق تنزيل ملفات أصوات من تلقاء نفسه. يمكنك إضافة أصوات من إعدادات محرك تحويل النص إلى كلام في جهازك، ثم ستظهر الأصوات المتاحة هنا.', color: Color(0xFFE3F4FF)),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: () async {
        await speech.stop();
        if (!context.mounted) return;
        showDialog(context: context, builder: (dialogContext) => AlertDialog(
          title: const Text('تغيير ملف التلميذ'),
          content: const Text('ستعود إلى شاشة اختيار الاسم والسنة. هل تريد المتابعة؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(onPressed: () {
              store.childName = '';
              store.save();
              store.notifyListeners();
              Navigator.pop(dialogContext);
              Navigator.of(context).popUntil((r) => r.isFirst);
            }, child: const Text('متابعة')),
          ]));
      }, icon: const Icon(Icons.switch_account), label: const Text('تغيير التلميذ')),
    ]));
}


class ParentProgressPage extends StatelessWidget {
  const ParentProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final completed = store.completed.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('متابعة وليّ الأمر')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF26345A), Color(0xFF547DB8)],
              ),
            ),
            child: Column(
              children: [
                const Text('📘', style: TextStyle(fontSize: 48)),
                Text(
                  'تقرير ${store.childName}',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${store.grade} • ${stageFor(store.grade)}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _ParentStat(icon: '⭐', value: '${store.stars}', label: 'النجوم')),
            const SizedBox(width: 8),
            Expanded(child: _ParentStat(icon: '💎', value: '${store.points}', label: 'النقاط')),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _ParentStat(icon: '✅', value: '${completed.length}', label: 'أنشطة مكتملة')),
            const SizedBox(width: 8),
            Expanded(child: _ParentStat(icon: '🔥', value: '${store.dailyStreak}', label: 'أيام متتالية')),
          ]),
          const SizedBox(height: 18),
          const Text('الأنشطة التي أُنجزت', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (completed.isEmpty)
            const Card(child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('لا توجد أنشطة مكتملة بعد. ستظهر هنا الأنشطة التي ينهيها الطفل.'),
            ))
          else
            ...completed.map((item) => Card(
              child: ListTile(
                leading: const Icon(Icons.task_alt, color: Colors.green),
                title: Text(item),
              ),
            )),
          const SizedBox(height: 10),
          const _InfoPanel(
            title: 'ملاحظة',
            text: 'هذا التقرير يعرض بيانات التقدم المحفوظة على هذا الجهاز، ولا يرسلها إلى أي جهة خارجية.',
            color: Color(0xFFE3F4FF),
          ),
        ],
      ),
    );
  }
}

class _ParentStat extends StatelessWidget {
  final String icon, value, label;
  const _ParentStat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(children: [
        Text(icon, style: const TextStyle(fontSize: 25)),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, textAlign: TextAlign.center),
      ]),
    ),
  );
}
