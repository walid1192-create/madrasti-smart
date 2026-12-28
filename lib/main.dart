import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

final SpeechTeacher speech = SpeechTeacher();

class SpeechTeacher {
  final FlutterTts tts = FlutterTts();
  bool enabled = true;
  final Random random = Random();
  final List<String> praise = const [
    'واااو! أحسنت يا بطل!', 'رائع! أنت ذكي ومجتهد!',
    'ممتاز! واصل التقدم!', 'أحسنت! أنا فخور بك!', 'عمل رائع!'
  ];
  final List<String> tryAgain = const [
    'حاول مرة أخرى، أنت تستطيع!', 'لا بأس، لنحاول من جديد!',
    'اقتربت! ركز قليلاً.'
  ];

  Future<void> say(String value, {String language = 'ar-DZ'}) async {
    if (!enabled || value.trim().isEmpty) return;
    try {
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.42);
      await tts.setPitch(1.08);
      await tts.speak(value);
    } catch (_) {}
  }

  Future<void> sayArabic(String value) => say(value, language: 'ar-DZ');
  Future<void> sayEnglish(String value) => say(value, language: 'en-US');
  Future<void> sayFrench(String value) => say(value, language: 'fr-FR');
  Future<void> praiseChild() => sayArabic(praise[random.nextInt(praise.length)]);
  Future<void> encourage() => sayArabic(tryAgain[random.nextInt(tryAgain.length)]);
  Future<void> stop() async { try { await tts.stop(); } catch (_) {} }
}

const List<Map<String, String>> arabicLetters = [
 {'letter':'أ','word':'أسد','emoji':'🦁'}, {'letter':'ب','word':'بطة','emoji':'🦆'},
 {'letter':'ت','word':'تفاحة','emoji':'🍎'}, {'letter':'ث','word':'ثعلب','emoji':'🦊'},
 {'letter':'ج','word':'جمل','emoji':'🐪'}, {'letter':'ح','word':'حصان','emoji':'🐴'},
 {'letter':'خ','word':'خروف','emoji':'🐑'}, {'letter':'د','word':'دب','emoji':'🐻'},
 {'letter':'ذ','word':'ذهب','emoji':'✨'}, {'letter':'ر','word':'رمان','emoji':'🍎'},
 {'letter':'ز','word':'زهرة','emoji':'🌸'}, {'letter':'س','word':'سمكة','emoji':'🐟'},
 {'letter':'ش','word':'شمس','emoji':'☀️'}, {'letter':'ص','word':'صقر','emoji':'🦅'},
 {'letter':'ض','word':'ضفدع','emoji':'🐸'}, {'letter':'ط','word':'طائرة','emoji':'✈️'},
 {'letter':'ظ','word':'ظرف','emoji':'✉️'}, {'letter':'ع','word':'عنب','emoji':'🍇'},
 {'letter':'غ','word':'غزال','emoji':'🦌'}, {'letter':'ف','word':'فراشة','emoji':'🦋'},
 {'letter':'ق','word':'قمر','emoji':'🌙'}, {'letter':'ك','word':'كتاب','emoji':'📘'},
 {'letter':'ل','word':'ليمون','emoji':'🍋'}, {'letter':'م','word':'موز','emoji':'🍌'},
 {'letter':'ن','word':'نحلة','emoji':'🐝'}, {'letter':'ه','word':'هلال','emoji':'🌙'},
 {'letter':'و','word':'وردة','emoji':'🌹'}, {'letter':'ي','word':'يد','emoji':'✋'},
];

const List<Map<String, String>> englishLetters = [
 {'letter':'A','word':'Apple','emoji':'🍎'}, {'letter':'B','word':'Ball','emoji':'⚽'},
 {'letter':'C','word':'Cat','emoji':'🐱'}, {'letter':'D','word':'Dog','emoji':'🐶'},
 {'letter':'E','word':'Elephant','emoji':'🐘'}, {'letter':'F','word':'Fish','emoji':'🐟'},
 {'letter':'G','word':'Giraffe','emoji':'🦒'}, {'letter':'H','word':'House','emoji':'🏠'},
 {'letter':'I','word':'Ice cream','emoji':'🍦'}, {'letter':'J','word':'Juice','emoji':'🧃'},
 {'letter':'K','word':'Kite','emoji':'🪁'}, {'letter':'L','word':'Lion','emoji':'🦁'},
 {'letter':'M','word':'Moon','emoji':'🌙'}, {'letter':'N','word':'Nest','emoji':'🪺'},
 {'letter':'O','word':'Orange','emoji':'🍊'}, {'letter':'P','word':'Pencil','emoji':'✏️'},
 {'letter':'Q','word':'Queen','emoji':'👑'}, {'letter':'R','word':'Rabbit','emoji':'🐰'},
 {'letter':'S','word':'Sun','emoji':'☀️'}, {'letter':'T','word':'Tree','emoji':'🌳'},
 {'letter':'U','word':'Umbrella','emoji':'☂️'}, {'letter':'V','word':'Van','emoji':'🚐'},
 {'letter':'W','word':'Whale','emoji':'🐳'}, {'letter':'X','word':'Xylophone','emoji':'🎵'},
 {'letter':'Y','word':'Yoyo','emoji':'🪀'}, {'letter':'Z','word':'Zebra','emoji':'🦓'},
];

const List<Map<String, String>> animals = [
 {'ar':'أسد','en':'Lion','emoji':'🦁','sound':'زئير الأسد','descEn':'The lion roars.'},
 {'ar':'فيل','en':'Elephant','emoji':'🐘','sound':'صوت الفيل','descEn':'The elephant is a large animal.'},
 {'ar':'قطة','en':'Cat','emoji':'🐱','sound':'مواء القطة','descEn':'The cat says meow.'},
 {'ar':'كلب','en':'Dog','emoji':'🐶','sound':'نباح الكلب','descEn':'The dog barks.'},
 {'ar':'حصان','en':'Horse','emoji':'🐴','sound':'صهيل الحصان','descEn':'The horse can run fast.'},
 {'ar':'بقرة','en':'Cow','emoji':'🐮','sound':'خوار البقرة','descEn':'The cow gives us milk.'},
 {'ar':'خروف','en':'Sheep','emoji':'🐑','sound':'ثغاء الخروف','descEn':'The sheep has wool.'},
 {'ar':'دجاجة','en':'Chicken','emoji':'🐔','sound':'صياح الدجاجة','descEn':'The chicken lays eggs.'},
 {'ar':'بطة','en':'Duck','emoji':'🦆','sound':'صوت البطة','descEn':'The duck can swim.'},
 {'ar':'قرد','en':'Monkey','emoji':'🐵','sound':'صوت القرد','descEn':'The monkey likes to climb.'},
 {'ar':'زرافة','en':'Giraffe','emoji':'🦒','sound':'الزرافة حيوان طويل الرقبة','descEn':'The giraffe has a long neck.'},
 {'ar':'أرنب','en':'Rabbit','emoji':'🐰','sound':'الأرنب يقفز','descEn':'The rabbit can hop.'},
 {'ar':'سمكة','en':'Fish','emoji':'🐟','sound':'السمكة تعيش في الماء','descEn':'The fish lives in water.'},
 {'ar':'سلحفاة','en':'Turtle','emoji':'🐢','sound':'السلحفاة بطيئة','descEn':'The turtle moves slowly.'},
 {'ar':'دب','en':'Bear','emoji':'🐻','sound':'الدب يحب العسل','descEn':'The bear likes honey.'},
 {'ar':'فراشة','en':'Butterfly','emoji':'🦋','sound':'الفراشة تطير','descEn':'The butterfly can fly.'},
];

String englishNumber(int n) {
  const ones = ['zero','one','two','three','four','five','six','seven','eight','nine'];
  const teens = ['ten','eleven','twelve','thirteen','fourteen','fifteen','sixteen','seventeen','eighteen','nineteen'];
  const tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
  if (n < 10) return ones[n];
  if (n < 20) return teens[n - 10];
  if (n < 100) {
    final remainder = n % 10;
    if (remainder == 0) return tens[n ~/ 10];
    return '${tens[n ~/ 10]}-${ones[remainder]}';
  }
  return 'one hundred';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MadrastiApp());
}

class MadrastiApp extends StatelessWidget {
  const MadrastiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'مدرستي الذكية',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff4776d0)), fontFamily: 'Roboto'),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String childName = 'صديقي'; int age = 6; int stars = 0; bool sound = true;
  final Set<String> completed = {}; late final AnimationController bookController;
  @override void initState(){ super.initState(); bookController=AnimationController(vsync:this,duration:const Duration(milliseconds:700)); _load(); }
  @override void dispose(){bookController.dispose(); speech.stop(); super.dispose();}
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); if(!mounted)return; setState((){childName=p.getString('childName')??'صديقي'; age=p.getInt('age')??6; stars=p.getInt('stars')??0; sound=p.getBool('sound')??true; completed.addAll(p.getStringList('completed')??[]); speech.enabled=sound;}); }
  Future<void> _save() async {final p=await SharedPreferences.getInstance(); await p.setString('childName',childName); await p.setInt('age',age); await p.setInt('stars',stars); await p.setBool('sound',sound); await p.setStringList('completed',completed.toList());}
  // تمنح نجمة واحدة فقط عند أول إكمال/زيارة للقسم، ولا تتكرر مع كل ضغطة.
  void reward(String key){
    if (completed.contains(key)) return;
    setState((){stars++;completed.add(key);});
    _save();
  }
  void open(Widget page){Navigator.push(context,MaterialPageRoute(builder:(_)=>page));}
  void profile(){final n=TextEditingController(text:childName);final a=TextEditingController(text:'$age');showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('بطاقتي الشخصية'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'اسمي')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'عمري'))]),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('إلغاء')),FilledButton(onPressed:(){setState((){childName=n.text.trim().isEmpty?'صديقي':n.text.trim();age=int.tryParse(a.text)??6;});_save();Navigator.pop(context);},child:const Text('حفظ'))]));}
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xfffff8e8),body:SafeArea(child:Column(children:[Padding(padding:const EdgeInsets.all(14),child:Row(children:[IconButton(onPressed:profile,icon:const Icon(Icons.account_circle,size:32)),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('مرحباً $childName 👋',style:const TextStyle(fontSize:21,fontWeight:FontWeight.bold)),const Text('هيا نتعلم ونلعب معاً!') ])),IconButton(onPressed:(){setState((){sound=!sound;speech.enabled=sound;});_save();if(!sound)speech.stop();},icon:Icon(sound?Icons.volume_up:Icons.volume_off)),Chip(avatar:const Text('⭐'),label:Text('$stars'))])),Expanded(child:SingleChildScrollView(padding:const EdgeInsets.all(14),child:Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff73c8f2),Color(0xffa7e5c2)]),borderRadius:BorderRadius.circular(24)),child:const Column(children:[Text('📚',style:TextStyle(fontSize:48)),Text('مدرستي الذكية',style:TextStyle(fontSize:27,fontWeight:FontWeight.bold,color:Colors.white)),Text('نتعلم • نكتشف • نمرح',style:TextStyle(color:Colors.white,fontSize:16))])),const SizedBox(height:18),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.22,crossAxisSpacing:12,mainAxisSpacing:12,children:[
    // الأقسام التعليمية الأساسية موجودة داخل مدينة المعرفة لتجنب تكرار المداخل.
    _homeTile('الرياضيات','➕',Colors.green,()=>open(MathPage(onCorrect:()=>reward('math')))),
    _homeTile('القيم والسلوك','💚',Colors.teal,()=>open(ValuesPage(onCorrect:()=>reward('values')))),
    _homeTile('لعبة الذاكرة','🧠',Colors.indigo,()=>open(MemoryPage(onCorrect:()=>reward('memory')))),
    _homeTile('مدينة المعرفة','🏙️',Colors.deepPurple,()=>open(KnowledgeCityPage(onComplete:reward))),
    _homeTile('الأطوار والمستويات','🎓',Colors.blueGrey,()=>open(SchoolStagesPage(onComplete:reward))),
    _homeTile('إنجازاتي','🏆',Colors.amber,()=>open(ProgressPage(stars:stars,completed:completed.toList(),name:childName))),
  ]),const SizedBox(height:12),Text('أنت تستطيع تحقيق أحلامك ⭐',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:Colors.orange.shade800))])))])));
  Widget _homeTile(String title,String emoji,Color color,VoidCallback tap)=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(22),child:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[color.withOpacity(.22),Colors.white]),borderRadius:BorderRadius.circular(22),border:Border.all(color:color.withOpacity(.48),width:2),boxShadow:[BoxShadow(color:color.withOpacity(.12),blurRadius:10,offset:const Offset(0,4))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:42)),const SizedBox(height:8),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16))])));
}

class LessonShell extends StatelessWidget {final String title;final Widget child;const LessonShell({super.key,required this.title,required this.child});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xfffffbf1),appBar:AppBar(title:Text(title),backgroundColor:const Color(0xffffe0a3)),body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xfffffbf1),Color(0xfff0f7ff)])),child:SafeArea(child:child)));}

class LettersPage extends StatefulWidget {
  final VoidCallback onCorrect;
  const LettersPage({super.key, required this.onCorrect});
  @override State<LettersPage> createState() => _LettersPageState();
}
class _LettersPageState extends State<LettersPage> {
  bool english = false, quiz = false;
  int question = 0, score = 0;
  late Map<String, String> target;
  final TextEditingController response = TextEditingController();
  List<Map<String, String>> get data => english ? englishLetters : arabicLetters;
  @override void initState() { super.initState(); _newQuestion(); }
  void _newQuestion() { target = data[Random().nextInt(data.length)]; response.clear(); }
  void _answer() {
    final value = response.text.trim().toLowerCase();
    final expected = target['letter']!.toLowerCase();
    if (value == expected) { score++; widget.onCorrect(); speech.praiseChild(); }
    else { speech.encourage(); }
    setState(() { question++; _newQuestion(); });
  }
  @override void dispose() { response.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => LessonShell(title: 'مدرسة الحروف', child: Column(children: [
    Padding(padding: const EdgeInsets.all(10), child: Column(children: [
      SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('العربية')), ButtonSegment(value: true, label: Text('English'))], selected: {english}, onSelectionChanged: (s) => setState(() { english = s.first; _newQuestion(); })),
      const SizedBox(height: 8),
      SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('تعلم الحروف')), ButtonSegment(value: true, label: Text('اختبر نفسك'))], selected: {quiz}, onSelectionChanged: (s) => setState(() { quiz = s.first; _newQuestion(); })),
    ])),
    if (!quiz) Expanded(child: GridView.builder(padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: .9, crossAxisSpacing: 10, mainAxisSpacing: 10), itemCount: data.length, itemBuilder: (c, i) { final x = data[i]; return _LearnCard(emoji: x['emoji']!, title: x['letter']!, subtitle: x['word']!, onTap: () { if (english) { speech.sayEnglish('${x['letter']}. ${x['word']}'); } else { speech.sayArabic('${x['letter']}، ${x['word']}'); } }); }))
    else Expanded(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('السؤال ${question + 1}  •  نتيجتك $score ⭐', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18), Text(english ? 'اكتب الحرف الأول من الكلمة:' : 'اكتب الحرف الذي تبدأ به الكلمة:', style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 12), Text(target['word']!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
      Text(target['emoji']!, style: const TextStyle(fontSize: 55)), const SizedBox(height: 18),
      TextField(controller: response, textAlign: TextAlign.center, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: 'اكتب الحرف هنا', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
      const SizedBox(height: 14), FilledButton.icon(onPressed: _answer, icon: const Icon(Icons.check), label: const Text('تحقّق من إجابتي')),
    ])))),
  ]));
}

class NumbersPage extends StatefulWidget {final VoidCallback onCorrect;const NumbersPage({super.key,required this.onCorrect});@override State<NumbersPage> createState()=>_NumbersPageState();}
class _NumbersPageState extends State<NumbersPage>{bool english=false;@override Widget build(BuildContext context)=>LessonShell(title:'حديقة الأرقام',child:Column(children:[SwitchListTile(title:const Text('التعلم باللغة الإنجليزية'),value:english,onChanged:(v)=>setState(()=>english=v)),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:5,childAspectRatio:1,crossAxisSpacing:7,mainAxisSpacing:7),itemCount:101,itemBuilder:(c,i)=>InkWell(onTap:(){if(english){speech.sayEnglish(englishNumber(i));}else{speech.sayArabic('$i');}widget.onCorrect();},child:Container(decoration:BoxDecoration(color:Colors.primaries[i%Colors.primaries.length].shade100,borderRadius:BorderRadius.circular(12)),child:Center(child:Text('$i',style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold)))))))]));}

class MathPage extends StatefulWidget {
  final VoidCallback onCorrect;
  const MathPage({super.key, required this.onCorrect});
  @override State<MathPage> createState() => _MathPageState();
}

class _MathPageState extends State<MathPage> {
  final TextEditingController answerController = TextEditingController();
  final Random random = Random();
  int a = 7, b = 5, answer = 12, score = 0, question = 1;
  String op = '+';
  String message = 'فكّر جيداً واكتب الناتج بنفسك.';
  void next() {
    a = random.nextInt(40) + 1;
    b = random.nextInt(30) + 1;
    op = ['+', '−', '×', '÷'][random.nextInt(4)];
    if (op == '−' && a < b) { final t = a; a = b; b = t; }
    if (op == '÷') { b = random.nextInt(9) + 2; answer = random.nextInt(10) + 1; a = b * answer; }
    else { answer = op == '+' ? a + b : op == '−' ? a - b : a * b; }
    answerController.clear();
    question++;
  }
  void check() {
    final value = int.tryParse(answerController.text.trim());
    if (value == null) { setState(() => message = 'اكتب إجابتك أولاً.'); return; }
    if (value == answer) {
      score++;
      widget.onCorrect();
      speech.praiseChild();
      setState(() { message = 'إجابة صحيحة! أحسنت.'; next(); });
    } else {
      setState(() => message = 'ليست هذه النتيجة. أعد التفكير وحاول مرة أخرى.');
      speech.encourage();
    }
  }
  @override void dispose() { answerController.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => LessonShell(title: 'مملكة الرياضيات', child: ListView(
    padding: const EdgeInsets.all(20), children: [
      _ColorBanner(emoji: '🧮', title: 'تحدّي العمليات', subtitle: 'احسب وحدك، ثم اكتب الناتج دون اختيارات جاهزة.'),
      const SizedBox(height: 18),
      Text('السؤال $question     •     نقاطك: $score ⭐', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.symmetric(vertical: 30), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xffffe5a5), Color(0xffffc7a8)]), borderRadius: BorderRadius.circular(24)), child: Text('$a  $op  $b  =  ؟', textAlign: TextAlign.center, style: const TextStyle(fontSize: 43, fontWeight: FontWeight.w900))),
      const SizedBox(height: 20),
      TextField(controller: answerController, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold), decoration: InputDecoration(labelText: 'اكتب الناتج هنا', hintText: 'إجابتك', border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: check, icon: const Icon(Icons.check_circle), label: const Text('تحقّق من إجابتي')),
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: () => setState(() { next(); message = 'سؤال جديد. خذ وقتك في التفكير.'; }), icon: const Icon(Icons.skip_next), label: const Text('سؤال آخر')),
    ],
  ));
}

class AnimalsPage extends StatefulWidget{final VoidCallback onCorrect;const AnimalsPage({super.key,required this.onCorrect});@override State<AnimalsPage> createState()=>_AnimalsPageState();}
class _AnimalsPageState extends State<AnimalsPage>{bool english=false;@override Widget build(BuildContext context)=>LessonShell(title:'مزرعة الحيوانات',child:Column(children:[Padding(padding:const EdgeInsets.all(10),child:SegmentedButton<bool>(segments:const[ButtonSegment(value:false,label:Text('العربية')),ButtonSegment(value:true,label:Text('English'))],selected:{english},onSelectionChanged:(s)=>setState(()=>english=s.first))),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:animals.length,itemBuilder:(c,i){final a=animals[i];return _LearnCard(emoji:a['emoji']!,title:english?a['en']!:a['ar']!,subtitle:english?a['descEn']!:a['sound']!,onTap:(){if(english){speech.sayEnglish('${a['en']}. ${a['descEn']}');}else{speech.sayArabic('${a['ar']}، ${a['sound']}');}widget.onCorrect();});}))]));}

class SkillsPage extends StatefulWidget{final VoidCallback onCorrect;const SkillsPage({super.key,required this.onCorrect});@override State<SkillsPage> createState()=>_SkillsPageState();}
class _SkillsPageState extends State<SkillsPage>{final List<Map<String,String>> items=[{'e':'🔴','a':'أحمر','b':'Red'},{'e':'🔵','a':'أزرق','b':'Blue'},{'e':'🟡','a':'أصفر','b':'Yellow'},{'e':'🟩','a':'أخضر','b':'Green'},{'e':'🔺','a':'مثلث','b':'Triangle'},{'e':'🟦','a':'مربع','b':'Square'},{'e':'⚪','a':'دائرة','b':'Circle'},{'e':'🍓','a':'فراولة','b':'Strawberry'},{'e':'🥕','a':'جزر','b':'Carrot'},{'e':'🍌','a':'موز','b':'Banana'}];@override Widget build(BuildContext context)=>LessonShell(title:'حديقة المهارات',child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:10,mainAxisSpacing:10),itemCount:items.length,itemBuilder:(c,i)=>_LearnCard(emoji:items[i]['e']!,title:items[i]['a']!,subtitle:items[i]['b']!,onTap:(){speech.sayArabic(items[i]['a']!);widget.onCorrect();})));}

class ValuesPage extends StatelessWidget{final VoidCallback onCorrect;const ValuesPage({super.key,required this.onCorrect});static const values=[['🧼','غسل اليدين','نغسل أيدينا بالماء والصابون قبل الطعام وبعده.'],['🪥','تنظيف الأسنان','ننظف أسناننا صباحاً ومساءً.'],['🚦','السلامة المرورية','نعبر الطريق من ممر المشاة بعد النظر يميناً ويساراً.'],['🤝','احترام الآخرين','نتحدث بلطف ونساعد أصدقاءنا.'],['🍎','غذاء صحي','نأكل الفواكه والخضر ونشرب الماء.'],['🧸','ترتيب الألعاب','نعيد ألعابنا إلى مكانها بعد اللعب.']];@override Widget build(BuildContext context)=>LessonShell(title:'القيم والسلوك',child:ListView(padding:const EdgeInsets.all(12),children:values.map((v)=>Card(child:ListTile(leading:Text(v[0],style:const TextStyle(fontSize:32)),title:Text(v[1],style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(v[2]),onTap:(){speech.sayArabic('${v[1]}. ${v[2]}');onCorrect();}))).toList()));}

class StoryBook {
  final String title, cover, colorName;
  final List<StoryPageData> pages;
  const StoryBook(this.title, this.cover, this.colorName, this.pages);
}
class StoryPageData { final String picture, text, caption; const StoryPageData(this.picture, this.text, this.caption); }

const List<StoryBook> storyBooks = [
  StoryBook('رحلة قطرة الماء', '💧', 'blue', [
    StoryPageData('☁️🌧️', 'كانت قطرة صغيرة تعيش في سحابة بيضاء عالية. هبّت الرياح وحملت السحابة فوق الجبال.', 'فوق الغيوم'),
    StoryPageData('🏔️💦', 'سقطت القطرة مطراً على قمة جبل، ثم جرت مع قطرات أخرى في جدول صافٍ.', 'رحلة بين الصخور'),
    StoryPageData('🌊🐟', 'وصلت إلى النهر، ثم إلى البحر. سخّنتها الشمس فصعدت بخاراً لتعود إلى السحابة.', 'دورة لا تنتهي'),
  ]),
  StoryBook('العصفور الذي تعلّم الصبر', '🐦', 'orange', [
    StoryPageData('🐣🪺', 'خرج عصفور صغير من عشه، وكان يحلم بالطيران مثل أمه.', 'حلم صغير'),
    StoryPageData('🌳🐤', 'حاول رفرفة جناحيه فسقط على غصن قريب. لم ييأس، بل استراح وراقب حركة أمه.', 'محاولة جديدة'),
    StoryPageData('🕊️🌤️', 'كرر المحاولة كل يوم، حتى حلق من غصن إلى غصن وعاد إلى عشه سعيداً.', 'بالصبر نتقدم'),
  ]),
  StoryBook('سر الحديقة الخضراء', '🌻', 'green', [
    StoryPageData('👧🌱', 'زرعت سلمى بذوراً صغيرة في التراب، ووضعت قربها بطاقة تحمل اسمها.', 'بداية الحكاية'),
    StoryPageData('💧☀️', 'كانت تسقيها باعتدال وتتركها في مكان تصله أشعة الشمس.', 'عناية كل يوم'),
    StoryPageData('🌼🦋', 'ظهرت أوراق خضراء ثم أزهار جميلة، فزارتها الفراشات والنحل.', 'حديقة نابضة'),
  ]),
  StoryBook('مغامرة في المكتبة', '📚', 'purple', [
    StoryPageData('👦📖', 'دخل أمين المكتبة بهدوء واختار كتاباً عن الحيوانات.', 'اختيار كتاب'),
    StoryPageData('🦒🐘', 'قرأ عن الزرافة والفيل، وسجل في دفتره معلومتين جديدتين.', 'اكتشافات'),
    StoryPageData('👨‍👩‍👧📚', 'حكى لأسرته ما تعلمه، ثم أعاد الكتاب إلى مكانه بعناية.', 'المعرفة تكبر بالمشاركة'),
  ]),
  StoryBook('فريق الحي الجميل', '⚽', 'teal', [
    StoryPageData('🧒👧🏀', 'اجتمع أطفال الحي للعب، لكنهم اختلفوا حول اختيار اللعبة.', 'فكرة الفريق'),
    StoryPageData('🤝💡', 'اقترحت مريم أن يستمع كل واحد إلى الآخر، ثم يتناوبوا على الألعاب.', 'نتعاون'),
    StoryPageData('😊🎉', 'لعب الجميع بسعادة، واتفقوا على تنظيف الساحة بعد انتهاء اللعب.', 'الاحترام يصنع الفرح'),
  ]),
  StoryBook('النحلة والأزهار', '🐝', 'amber', [
    StoryPageData('🐝🌸', 'خرجت نحلة نشيطة تبحث عن رحيق الأزهار في صباح ربيعي.', 'صباح مشرق'),
    StoryPageData('🌼🍯', 'انتقلت بين الأزهار، وحملت معها حبوب اللقاح دون أن تشعر.', 'عمل مهم'),
    StoryPageData('🌻🌱', 'ساعدت في تكاثر النباتات، وعادت إلى خليتها لتشارك العسل مع النحل.', 'لكل مخلوق دور'),
  ]),
  StoryBook('النجمة الصغيرة', '⭐', 'indigo', [
    StoryPageData('🌌⭐', 'كانت نجمة صغيرة تظن أن ضوءها ضعيف بين النجوم الكبيرة.', 'ضوء مختلف'),
    StoryPageData('🌙✨', 'قال لها القمر: لكل ضوء مكانه، والسماء تحتاج إلى جميع نجومها.', 'كلمة مشجعة'),
    StoryPageData('🌠💫', 'أشرقت النجمة بثقة، فصار ضوؤها جزءاً من لوحة السماء الجميلة.', 'ثق بقدراتك'),
  ]),
  StoryBook('السلحفاة تنظّم وقتها', '🐢', 'brown', [
    StoryPageData('⏰🐢', 'كانت سلحفاة صغيرة تؤجل واجباتها حتى يقترب وقت النوم.', 'مشكلة صغيرة'),
    StoryPageData('📝📚', 'صنعت جدولاً: وقت للدراسة، ووقت للعب، ووقت للراحة.', 'خطة واضحة'),
    StoryPageData('🌙😴', 'أنجزت أعمالها دون استعجال، ونامت مرتاحة ومستعدة ليوم جديد.', 'التنظيم يساعدنا'),
  ]),
];

class StoriesPage extends StatelessWidget {
  final VoidCallback onCorrect;
  const StoriesPage({super.key, required this.onCorrect});
  @override Widget build(BuildContext context) => LessonShell(title: 'مكتبة القصص المصوّرة', child: GridView.builder(
    padding: const EdgeInsets.all(14), itemCount: storyBooks.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .78, crossAxisSpacing: 12, mainAxisSpacing: 12),
    itemBuilder: (context, i) { final book = storyBooks[i]; return InkWell(
      borderRadius: BorderRadius.circular(22), onTap: () { onCorrect(); Navigator.push(context, MaterialPageRoute(builder: (_) => StoryBookReader(book: book))); },
      child: Container(decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xffffe6a8), Color(0xffffc7d7)]), borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.08), blurRadius: 8, offset: const Offset(0, 4))]), padding: const EdgeInsets.all(12), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(height: 112, width: double.infinity, decoration: BoxDecoration(color: Colors.white.withOpacity(.7), borderRadius: BorderRadius.circular(16)), child: Center(child: Text(book.cover, style: const TextStyle(fontSize: 66)))),
        const SizedBox(height: 12), Text(book.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        const SizedBox(height: 6), const Text('افتح الكتاب واقرأ', style: TextStyle(fontSize: 13)), const Icon(Icons.auto_stories, color: Colors.deepPurple),
      ])),
    ); },
  ));
}

class StoryBookReader extends StatefulWidget {
  final StoryBook book;
  const StoryBookReader({super.key, required this.book});
  @override State<StoryBookReader> createState() => _StoryBookReaderState();
}
class _StoryBookReaderState extends State<StoryBookReader> {
  int page = 0;
  @override Widget build(BuildContext context) { final item = widget.book.pages[page]; return LessonShell(title: widget.book.title, child: Padding(
    padding: const EdgeInsets.all(16), child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(widget.book.pages.length, (i) => Container(margin: const EdgeInsets.all(4), width: i == page ? 24 : 9, height: 9, decoration: BoxDecoration(color: i == page ? Colors.deepPurple : Colors.deepPurple.shade100, borderRadius: BorderRadius.circular(8))))),
      Expanded(child: Container(width: double.infinity, margin: const EdgeInsets.symmetric(vertical: 12), padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xfffff1c9), Color(0xffffdce8)]), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.orange.shade200, width: 2)), child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Text('📖  ${widget.book.title}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 28), decoration: BoxDecoration(color: Colors.white.withOpacity(.75), borderRadius: BorderRadius.circular(20)), child: Text(item.picture, textAlign: TextAlign.center, style: const TextStyle(fontSize: 76))),
        Text(item.caption, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
        Text(item.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, height: 1.8)),
      ]))),
      Row(children: [Expanded(child: OutlinedButton.icon(onPressed: page == 0 ? null : () => setState(() => page--), icon: const Icon(Icons.arrow_back), label: const Text('السابق'))), const SizedBox(width: 12), Expanded(child: FilledButton.icon(onPressed: () { if (page < widget.book.pages.length - 1) { setState(() => page++); } else { Navigator.pop(context); } }, icon: const Icon(Icons.arrow_forward), label: Text(page == widget.book.pages.length - 1 ? 'إنهاء القراءة' : 'الصفحة التالية')))]),
      TextButton.icon(onPressed: () => speech.sayArabic('${item.caption}. ${item.text}'), icon: const Icon(Icons.volume_up), label: const Text('استمع إلى الصفحة')),
    ]),
  )); }
}

class MemoryPage extends StatefulWidget{final VoidCallback onCorrect;const MemoryPage({super.key,required this.onCorrect});@override State<MemoryPage> createState()=>_MemoryPageState();}
class _MemoryPageState extends State<MemoryPage>{final List<String> base=['🐱','🐶','🦁','🐸','🐼','🐰'];late List<String> cards;final Set<int> opened={};final Set<int> matched={};int? first;bool busy=false;@override void initState(){super.initState();cards=[...base,...base]..shuffle();}void tap(int i)async{if(busy||matched.contains(i)||opened.contains(i))return;setState(()=>opened.add(i));if(first==null){first=i;return;}busy=true;final f=first!;if(cards[f]==cards[i]){matched.addAll([f,i]);widget.onCorrect();speech.praiseChild();}await Future.delayed(const Duration(milliseconds:650));if(!mounted)return;setState((){opened.clear();first=null;busy=false;if(matched.length==cards.length){cards=[...base,...base]..shuffle();matched.clear();}});}@override Widget build(BuildContext context)=>LessonShell(title:'لعبة الذاكرة',child:GridView.builder(padding:const EdgeInsets.all(20),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,childAspectRatio:1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:cards.length,itemBuilder:(c,i)=>InkWell(onTap:()=>tap(i),child:Container(decoration:BoxDecoration(color:matched.contains(i)?Colors.green.shade100:Colors.indigo.shade100,borderRadius:BorderRadius.circular(16)),child:Center(child:Text(opened.contains(i)||matched.contains(i)?cards[i]:'❔',style:const TextStyle(fontSize:38)))))));}

class ProgressPage extends StatelessWidget{final int stars;final List<String> completed;final String name;const ProgressPage({super.key,required this.stars,required this.completed,required this.name});@override Widget build(BuildContext context)=>LessonShell(title:'إنجازاتي',child:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('🏆',style:TextStyle(fontSize:90)),Text('أحسنت يا $name!',style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),Text('جمعت $stars نجمة ⭐',style:const TextStyle(fontSize:23)),const SizedBox(height:18),Text('الأقسام التي زرتها: ${completed.length}',style:const TextStyle(fontSize:18)),const SizedBox(height:12),Wrap(spacing:8,children:completed.map((x)=>Chip(label:Text(x))).toList())])));}

class KnowledgeCityPage extends StatelessWidget{final void Function(String) onComplete;const KnowledgeCityPage({super.key,required this.onComplete});@override Widget build(BuildContext context){final places=<Map<String,Object>>[{'emoji':'🏫','title':'مدرسة الحروف','page':LettersPage(onCorrect:()=>onComplete('letters'))},{'emoji':'🔢','title':'حديقة الأرقام','page':NumbersPage(onCorrect:()=>onComplete('numbers'))},{'emoji':'🐾','title':'مزرعة الحيوانات','page':AnimalsPage(onCorrect:()=>onComplete('animals'))},{'emoji':'📚','title':'مكتبة القصص','page':StoriesPage(onCorrect:()=>onComplete('stories'))},{'emoji':'🔬','title':'مختبر العلوم','page':ScienceLabPage(onCorrect:()=>onComplete('science'))},{'emoji':'🎨','title':'حديقة المهارات','page':SkillsPage(onCorrect:()=>onComplete('skills'))}];return LessonShell(title:'مدينة المعرفة',child:Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(22),color:const Color(0xffd7f1ff),child:const Column(children:[Text('🏙️',style:TextStyle(fontSize:76)),Text('مرحباً بك في مدينة المعرفة!',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text('اختر مبنى واكتشف عالماً جديداً')])),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:places.length,itemBuilder:(c,i)=>_LearnCard(emoji:places[i]['emoji'] as String,title:places[i]['title'] as String,subtitle:'ادخل واكتشف',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>places[i]['page'] as Widget)))))]));}}

class ScienceExperiment {
  final String emoji, title, explanation, observation, diagram;
  const ScienceExperiment(this.emoji, this.title, this.explanation, this.observation, this.diagram);
}
const scienceExperiments = <ScienceExperiment>[
  ScienceExperiment('🌱', 'ماذا يحتاج النبات؟', 'يحتاج النبات إلى الماء والضوء والهواء، كما تساعده التربة على تثبيت جذوره والحصول على بعض المواد.', 'راقب نبتة قرب النافذة وأخرى في مكان مظلم، وسجل الفرق بعد عدة أيام.', 'plant'),
  ScienceExperiment('🧲', 'المغناطيس', 'يجذب المغناطيس مواد معينة مثل الحديد. لا تنجذب إليه كل المعادن ولا الخشب أو الورق.', 'قرّب المغناطيس من مشبك ورق وقطعة خشب وممحاة، ثم دوّن ما انجذب.', 'magnet'),
  ScienceExperiment('☀️', 'كيف يتكوّن الظل؟', 'يتكون الظل عندما يعترض جسم معتم طريق الضوء. يتغير مكان الظل وطوله بتغير موضع مصدر الضوء.', 'استعمل مصباحاً ودمية وحائطاً، وغيّر مكان المصباح ولاحظ الظل.', 'shadow'),
  ScienceExperiment('💧', 'رحلة الماء', 'يوجد الماء في حالات مختلفة: سائل ومجمد وبخار. التبخر والتكاثف والتجمد والانصهار تغيرات فيزيائية.', 'شاهد قطرات الماء على سطح كأس بارد، ولا تلمس الماء الساخن أو البخار.', 'water'),
  ScienceExperiment('🌈', 'ألوان الضوء', 'يتكون الضوء الأبيض من ألوان متعددة، ويمكن أن تظهر ألوان الطيف عند تشتت الضوء.', 'لاحظ ألوان قوس قزح بعد المطر أو باستعمال منشور تحت إشراف بالغ.', 'rainbow'),
  ScienceExperiment('⚖️', 'الأجسام والكتلة', 'لكل جسم كتلة. نستعمل الميزان للمقارنة بين كتل الأجسام، ولا يعني الحجم الأكبر دائماً كتلة أكبر.', 'قارن بين جسمين آمنين باستعمال ميزان منزلي مع شخص بالغ.', 'scale'),
  ScienceExperiment('🔊', 'كيف ينتقل الصوت؟', 'ينتج الصوت عن اهتزاز، وينتقل عبر الأوساط مثل الهواء والماء والأجسام الصلبة.', 'المس برفق حنجرتك أثناء الكلام، ولاحظ الاهتزاز.', 'sound'),
  ScienceExperiment('🌬️', 'الهواء موجود حولنا', 'الهواء خليط من الغازات ويشغل حيزاً رغم أننا لا نراه. يمكن ملاحظة أثره في حركة الأشياء.', 'اغمر كأساً مقلوباً في وعاء ماء بإشراف بالغ ولاحظ فقاعات الهواء.', 'air'),
  ScienceExperiment('🪨', 'مواد تطفو ومواد تغوص', 'تختلف الأجسام في سلوكها داخل الماء بحسب كثافتها وشكلها والهواء الموجود فيها.', 'اختبر قطعة فلين وحجراً صغيراً في وعاء ماء، ثم صف ما تراه.', 'float'),
  ScienceExperiment('🦋', 'دورة حياة الفراشة', 'تمر الفراشة بمراحل: بيضة، يرقة، عذراء، ثم فراشة بالغة. يسمى ذلك التحول الكامل.', 'رتب صور مراحل الفراشة وتابع صورها في كتاب العلوم.', 'butterfly'),
];

class ScienceLabPage extends StatefulWidget {
  final VoidCallback onCorrect;
  const ScienceLabPage({super.key, required this.onCorrect});
  @override State<ScienceLabPage> createState() => _ScienceLabPageState();
}
class _ScienceLabPageState extends State<ScienceLabPage> {
  int completed = 0;
  @override Widget build(BuildContext context) => LessonShell(title: 'مختبر العلوم والاكتشاف', child: ListView(
    padding: const EdgeInsets.all(14), children: [
      _ColorBanner(emoji: '🔬🧪', title: 'مرحباً أيها العالم الصغير!', subtitle: 'عشر محطات للاكتشاف والملاحظة والتجربة الآمنة.'),
      const SizedBox(height: 12),
      Card(color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [const Icon(Icons.eco, color: Colors.green), const SizedBox(width: 8), Expanded(child: Text('استكملت قراءة $completed من ${scienceExperiments.length} تجارب', style: const TextStyle(fontWeight: FontWeight.bold)))]))),
      ...scienceExperiments.asMap().entries.map((entry) { final i = entry.key; final e = entry.value; return Card(margin: const EdgeInsets.only(bottom: 12), clipBehavior: Clip.antiAlias, child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: Colors.cyan.shade50, child: Text(e.emoji, style: const TextStyle(fontSize: 25))),
        title: Text('${i + 1}. ${e.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('افتح المحطة وشاهد الرسم التوضيحي'),
        children: [Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ScienceDiagram(kind: e.diagram), const SizedBox(height: 12),
          Text(e.explanation, style: const TextStyle(fontSize: 17, height: 1.7)),
          const SizedBox(height: 10), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(14)), child: Text('🔎 لاحظ واكتشف: ${e.observation}', style: const TextStyle(fontSize: 16, height: 1.6))),
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: () { speech.sayArabic('${e.title}. ${e.explanation}. ${e.observation}'); setState(() => completed = completed < scienceExperiments.length ? completed + 1 : completed); widget.onCorrect(); }, icon: const Icon(Icons.volume_up), label: const Text('استمع إلى التجربة'))),
        ]))],
      )); }),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(16)), child: const Text('⚠️ السلامة أولاً: لا تستخدم النار أو الكهرباء أو الماء الساخن أو المواد الكيميائية. نفّذ الأنشطة بمرافقة شخص بالغ.', style: TextStyle(fontWeight: FontWeight.w600, height: 1.6))),
    ],
  ));
}

class ScienceDiagram extends StatelessWidget {
  final String kind;
  const ScienceDiagram({super.key, required this.kind});
  @override Widget build(BuildContext context) {
    final scenes = <String, List<String>>{
      'plant': ['☀️', '💧', '🌱', '🟫'], 'magnet': ['🧲', '➜', '📎', '🪵'],
      'shadow': ['🔦', '➜', '🧸', '⬛'], 'water': ['☁️', '⬇️', '💧', '🌊'],
      'rainbow': ['☀️', '🌈', '💧', '👀'], 'scale': ['📦', '⚖️', '🪨', '📏'],
      'sound': ['🎵', '〰️', '👂', '🔔'], 'air': ['🥛', '💨', '💧', '🫧'],
      'float': ['🪵', '💧', '🪨', '⬇️'], 'butterfly': ['🥚', '➡️', '🐛', '➡️🦋'],
    };
    final items = scenes[kind] ?? ['🔬', '➡️', '🧪'];
    return Container(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xffe4f6ff), Color(0xfff5edff)]), borderRadius: BorderRadius.circular(18)), child: Wrap(alignment: WrapAlignment.spaceEvenly, crossAxisAlignment: WrapCrossAlignment.center, children: items.map((x) => Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: Text(x, style: const TextStyle(fontSize: 34)))).toList()));
  }
}

class _ColorBanner extends StatelessWidget {
  final String emoji, title, subtitle;
  const _ColorBanner({required this.emoji, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xff71c9f4), Color(0xffa78bfa), Color(0xffffb86b)]), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.deepPurple.withOpacity(.15), blurRadius: 12, offset: const Offset(0, 5))]), child: Column(children: [Text(emoji, style: const TextStyle(fontSize: 48)), Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)), const SizedBox(height: 6), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5))]));
}


// -----------------------------------------------------------------------------
// المسار الدراسي: الطور الأول (1-2)، الطور الثاني (3-4)، الطور الثالث (5).
// المحتوى المرفق نماذج تأسيسية منظمة حسب المستوى، ويمكن توسيعه بوحدات المنهاج.
// -----------------------------------------------------------------------------

class SchoolStagesPage extends StatelessWidget {
  final void Function(String) onComplete;
  const SchoolStagesPage({super.key, required this.onComplete});

  @override
  Widget build(BuildContext context) => LessonShell(
    title: 'الأطوار التعليمية',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Text(
            'اختر الطور ثم السنة الدراسية لعرض المواد والدروس المناسبة. هذه وحدات تأسيسية قابلة للتوسعة وفق الكتاب المدرسي وتدرج الأستاذ.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        _StageCard(
          emoji: '🌱', title: 'الطور الأول', subtitle: 'السنة الأولى والثانية ابتدائي',
          color: Colors.green, grades: const [1, 2], onComplete: onComplete,
        ),
        _StageCard(
          emoji: '📘', title: 'الطور الثاني', subtitle: 'السنة الثالثة والرابعة ابتدائي',
          color: Colors.blue, grades: const [3, 4], onComplete: onComplete,
        ),
        _StageCard(
          emoji: '🎓', title: 'الطور الثالث', subtitle: 'السنة الخامسة ابتدائي',
          color: Colors.deepOrange, grades: const [5], onComplete: onComplete,
        ),
      ],
    ),
  );
}

class _StageCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  final List<int> grades;
  final void Function(String) onComplete;
  const _StageCard({required this.emoji, required this.title, required this.subtitle,
    required this.color, required this.grades, required this.onComplete});

  @override
  Widget build(BuildContext context) => Card(
    color: color.withOpacity(.09),
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Text(emoji, style: const TextStyle(fontSize: 38)), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            Text(subtitle),
          ]))]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: grades.map((grade) => FilledButton.tonal(
          onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => GradeSubjectsPage(grade: grade, onComplete: onComplete))),
          child: Text('السنة $grade ابتدائي'),
        )).toList()),
      ]),
    ),
  );
}

class SchoolSubject {
  final String name, emoji, language;
  final List<SchoolLesson> lessons;
  const SchoolSubject(this.name, this.emoji, this.language, this.lessons);
}

class SchoolLesson {
  final String title, body;
  const SchoolLesson(this.title, this.body);
}

List<SchoolSubject> subjectsForGrade(int grade) {
  final subjects = <SchoolSubject>[
    SchoolSubject('اللغة العربية', '📖', 'ar', [
      SchoolLesson('القراءة والفهم', grade <= 2
        ? 'أقرأ الكلمات والجمل قراءة واضحة، وأفهم معناها، ثم أجيب عن أسئلة بسيطة حول النص.'
        : 'أقرأ النص قراءة سليمة، أحدد فكرته العامة وأستخرج المعلومات والشخصيات والأحداث.'),
      SchoolLesson('القواعد والتراكيب', grade <= 2
        ? 'أتعرف الجملة والكلمة والحرف، وأرتب الكلمات لتكوين جملة مفيدة.'
        : 'أتعرف أنواع الكلمات وأوظف التراكيب وعلامات الترقيم في جمل صحيحة.'),
      SchoolLesson('التعبير الكتابي', 'أكتب جملاً مترابطة، وأصف صورة أو حدثاً، وأراجع الإملاء والخط.'),
      SchoolLesson('الإملاء والخط', 'أميز الحروف المتشابهة رسماً وصوتاً، وأكتب كلمات وجملاً مع احترام المسافات والنقاط.'),
      SchoolLesson('المفردات والتواصل', 'أستعمل كلمات جديدة في جمل من إنشائي، وأطرح سؤالاً وأجيب عنه بوضوح.'),
    ]),
    SchoolSubject('الرياضيات', '➗', 'ar', [
      SchoolLesson('الأعداد والحساب', grade == 1 ? 'أقرأ الأعداد وأكتبها وأقارن بينها، وأتعلم الجمع والطرح باستعمال أشياء محسوسة.'
        : grade == 2 ? 'أرتب الأعداد وأقارنها وأتدرب على الجمع والطرح في وضعيات بسيطة.'
        : 'أقرأ الأعداد وأفككها وأقارنها، وأوظف العمليات الأربع في مسائل من الحياة اليومية.'),
      SchoolLesson('الهندسة والقياس', 'أتعرف الأشكال الهندسية وأقيس الأطوال وأستعمل الوحدات المناسبة حسب المستوى.'),
      SchoolLesson('حل المشكلات', 'أقرأ المسألة جيداً، أحدد المعطيات والمطلوب، أختار العملية المناسبة ثم أتحقق من النتيجة.'),
      SchoolLesson('الضرب والقسمة', 'أفهم الضرب بوصفه جمعاً متكرراً، وأفهم القسمة بوصفها توزيعاً متساوياً، ثم أتدرب على العمليات حسب السنة.'),
      SchoolLesson('الأعداد العشرية والكسور', 'أتعرف أجزاء الوحدة والكسور البسيطة، وأمثل الأعداد العشرية وأقارن بينها في المستويات المناسبة.'),
      SchoolLesson('المسائل المركبة', 'أحل وضعيات تتطلب أكثر من خطوة، وأكتب مراحل الحل وأراجع معقولية النتيجة.'),
    ]),
    SchoolSubject('التربية الإسلامية', '🕌', 'ar', [
      SchoolLesson('الأخلاق والآداب', 'أتعلم الصدق والأمانة والاحترام وبر الوالدين ومساعدة الآخرين.'),
      SchoolLesson('العبادات', 'أتعرف مبادئ الطهارة والصلاة والصوم بما يناسب سني ومستواي الدراسي.'),
      SchoolLesson('السيرة والقيم', 'أتعرف مواقف من السيرة النبوية وأستخلص منها الرحمة والتعاون وحسن المعاملة.'),
    ]),
    SchoolSubject('التربية العلمية والتكنولوجية', '🔬', 'ar', [
      SchoolLesson('الكائنات الحية', 'ألاحظ النباتات والحيوانات وأتعرف حاجاتها وطرق المحافظة على البيئة.'),
      SchoolLesson('المادة والظواهر', 'ألاحظ الماء والهواء والضوء والحرارة، وأصف التغيرات البسيطة من حولي.'),
      SchoolLesson('الصحة والسلامة', 'أتعلم قواعد النظافة والغذاء المتوازن والسلامة في البيت والمدرسة.'),
      SchoolLesson('الطاقة والحركة', 'ألاحظ مصادر الضوء والحرارة والصوت، وأصف حركة الأجسام وتأثير القوى البسيطة.'),
      SchoolLesson('البيئة والتوازن', 'أتعرف العلاقات بين الكائنات ووسط عيشها، وأقترح سلوكيات لحماية الماء والتربة والهواء.'),
    ]),
    SchoolSubject('التربية المدنية', '🤝', 'ar', [
      SchoolLesson('الحياة في الجماعة', 'أحترم زملائي وأتعاون معهم وألتزم بقواعد القسم والمدرسة.'),
      SchoolLesson('الحقوق والواجبات', 'أتعرف حقوق الطفل وواجباته وأحافظ على الممتلكات العامة.'),
    ]),
    SchoolSubject('التربية الفنية', '🎨', 'ar', [
      SchoolLesson('الرسم والألوان', 'أستعمل الخطوط والأشكال والألوان للتعبير عن فكرة أو منظر.'),
      SchoolLesson('الأعمال اليدوية', 'أنجز عملاً فنياً بسيطاً باستعمال الورق والأدوات الآمنة.'),
    ]),
    SchoolSubject('التربية البدنية', '⚽', 'ar', [
      SchoolLesson('الحركة والتوازن', 'أمارس الجري والقفز والتوازن وأحترم قواعد اللعب والعمل الجماعي.'),
    ]),
  ];

  if (grade >= 3) {
    subjects.addAll([
      SchoolSubject('اللغة الفرنسية', '🇫🇷', 'fr', [
        SchoolLesson('Saluer et se présenter', 'Bonjour ! Je m’appelle Lina. J’ai neuf ans. Comment tu t’appelles ?'),
        SchoolLesson('Les nombres et les couleurs', 'Un, deux, trois, quatre, cinq. Rouge, bleu, jaune et vert.'),
        SchoolLesson('Les objets de la classe', 'Dans ma trousse, il y a un stylo, un crayon, une gomme et une règle. Je range mes affaires.'),
        SchoolLesson('Les animaux', 'Le chat miaule. Le chien aboie. Le cheval court. Les animaux ont besoin de nourriture et d’eau.'),
        SchoolLesson('La famille et l’école', 'Voici ma famille. À l’école, je lis, j’écris et je joue avec mes amis.'),
      ]),
      SchoolSubject('اللغة الإنجليزية', '🇬🇧', 'en', [
        SchoolLesson('Greetings', 'Hello! Good morning! My name is Adam. How are you? I am fine, thank you.'),
        SchoolLesson('Numbers and colours', 'One, two, three, four, five. Red, blue, yellow and green.'),
        SchoolLesson('My daily routine', 'I wake up, wash my face, have breakfast and go to school. I read and play.'),
        SchoolLesson('Food and animals', 'I like apples and milk. A bird can fly. A fish can swim. A rabbit can hop.'),
        SchoolLesson('Family and school', 'This is my family. I go to school. I read, write and play.'),
      ]),
    ]);
  }
  if (grade >= 3) {
    subjects.addAll([
      SchoolSubject('التاريخ', '🏺', 'ar', [
        SchoolLesson('الزمن والتاريخ', 'أتعرف تعاقب الأحداث وأستعمل مفاهيم الأمس واليوم والغد والخط الزمني.'),
        SchoolLesson('تاريخ الجزائر', 'أتعرف محطات وشخصيات من تاريخ الجزائر وأهمية المحافظة على الذاكرة الوطنية.'),
        SchoolLesson('مصادر التاريخ', 'أتعرف الوثائق والصور والآثار والشهادات بوصفها مصادر تساعدنا على فهم الماضي.'),
      ]),
      SchoolSubject('الجغرافيا', '🗺️', 'ar', [
        SchoolLesson('المكان والخريطة', 'أتعرف الاتجاهات وأقرأ رموزاً بسيطة على الخريطة.'),
        SchoolLesson('الجزائر ومظاهرها', 'أتعرف تنوع التضاريس والمناخ والموارد في الجزائر.'),
        SchoolLesson('الاتجاهات والمقياس', 'أستعمل الجهات الأصلية وأتعرف دور المفتاح والمقياس في قراءة الخريطة.'),
      ]),
    ]);
  }
  return subjects;
}

class GradeSubjectsPage extends StatelessWidget {
  final int grade;
  final void Function(String) onComplete;
  const GradeSubjectsPage({super.key, required this.grade, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    final subjects = subjectsForGrade(grade);
    return LessonShell(
      title: 'السنة $grade ابتدائي',
      child: ListView.builder(
        padding: const EdgeInsets.all(12), itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Text(subject.emoji, style: const TextStyle(fontSize: 32)),
            title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${subject.lessons.length} وحدات تعليمية'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 17),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => SubjectLessonsPage(grade: grade, subject: subject,
                onComplete: () => onComplete('grade_${grade}_${subject.name}')))),
          ));
        },
      ),
    );
  }
}

class SubjectLessonsPage extends StatelessWidget {
  final int grade;
  final SchoolSubject subject;
  final VoidCallback onComplete;
  const SubjectLessonsPage({super.key, required this.grade, required this.subject, required this.onComplete});

  @override
  Widget build(BuildContext context) => LessonShell(
    title: subject.name,
    child: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(color: Colors.lightBlue.shade50, child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('السنة $grade ابتدائي • ${subject.name}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        )),
        ...subject.lessons.map((lesson) => Card(child: ListTile(
          leading: const Icon(Icons.menu_book, color: Colors.deepPurple),
          title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('اضغط لفتح الدرس والتعلم'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            onComplete();
            Navigator.push(context, MaterialPageRoute(builder: (_) =>
              SchoolLessonPage(subject: subject, lesson: lesson)));
          },
        ))),
      ],
    ),
  );
}

class SchoolLessonPage extends StatelessWidget {
  final SchoolSubject subject;
  final SchoolLesson lesson;
  const SchoolLessonPage({super.key, required this.subject, required this.lesson});

  Future<void> _read() {
    if (subject.language == 'fr') return speech.sayFrench('${lesson.title}. ${lesson.body}');
    if (subject.language == 'en') return speech.sayEnglish('${lesson.title}. ${lesson.body}');
    return speech.sayArabic('${lesson.title}. ${lesson.body}');
  }

  @override
  Widget build(BuildContext context) => LessonShell(
    title: lesson.title,
    child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(subject.emoji, style: const TextStyle(fontSize: 72)),
        const SizedBox(height: 16),
        Text(lesson.title, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Text(lesson.body, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, height: 1.8)),
        const SizedBox(height: 26),
        FilledButton.icon(onPressed: _read,
          icon: const Icon(Icons.volume_up), label: const Text('استمع إلى الدرس')),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => ThinkAndWritePage(title: lesson.title, subject: subject.name, language: subject.language))),
          icon: const Icon(Icons.edit_note), label: const Text('تدرّب بنفسك')),
      ],
    ))),
  );
}

class ThinkAndWritePage extends StatefulWidget {
  final String title, subject, language;
  const ThinkAndWritePage({super.key, required this.title, required this.subject, required this.language});
  @override State<ThinkAndWritePage> createState() => _ThinkAndWritePageState();
}
class _ThinkAndWritePageState extends State<ThinkAndWritePage> {
  final answer = TextEditingController();
  bool saved = false;
  @override void dispose() { answer.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => LessonShell(title: 'مساحة التفكير', child: ListView(padding: const EdgeInsets.all(20), children: [
    _ColorBanner(emoji: '🧠✍️', title: 'فكّر ثم أجب', subtitle: 'اكتب إجابتك بطريقتك. لن تظهر لك اختيارات أو إجابة جاهزة.'),
    const SizedBox(height: 18),
    Text(widget.subject, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), Text('موضوع التدريب: ${widget.title}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
    const SizedBox(height: 18),
    const Text('اكتب ما فهمته أو حلّ التمرين في المساحة التالية:', style: TextStyle(fontSize: 18, height: 1.6)),
    const SizedBox(height: 10),
    TextField(controller: answer, minLines: 5, maxLines: 10, textDirection: widget.language == 'ar' ? TextDirection.rtl : TextDirection.ltr, decoration: InputDecoration(hintText: 'مساحة إجابتك...', alignLabelWithHint: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
    const SizedBox(height: 14),
    FilledButton.icon(onPressed: () { if (answer.text.trim().isEmpty) return; setState(() => saved = true); FocusScope.of(context).unfocus(); }, icon: const Icon(Icons.bookmark_added), label: const Text('اعرض محاولتي')),
    if (saved) const Padding(padding: EdgeInsets.only(top: 12), child: Text('أحسنت على المحاولة! راجع إجابتك مع أستاذك أو ولي أمرك.', textAlign: TextAlign.center, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
  ]));
}

class _LearnCard extends StatelessWidget{final String emoji,title,subtitle;final VoidCallback onTap;const _LearnCard({required this.emoji,required this.title,required this.subtitle,required this.onTap});@override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xffffffff),Color(0xfffff3df)]),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.orange.shade200,width:2),boxShadow:[BoxShadow(color:Colors.deepPurple.withOpacity(.08),blurRadius:9,offset:const Offset(0,4))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:38)),const SizedBox(height:5),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text(subtitle,textAlign:TextAlign.center,style:TextStyle(color:Colors.grey.shade700))])));}
