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
  Widget _homeTile(String title,String emoji,Color color,VoidCallback tap)=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(20),child:Container(decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(20),border:Border.all(color:color.withOpacity(.35),width:2)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:38)),const SizedBox(height:6),Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))])));
}

class LessonShell extends StatelessWidget {final String title;final Widget child;const LessonShell({super.key,required this.title,required this.child});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xfffffbf1),appBar:AppBar(title:Text(title),backgroundColor:const Color(0xffffe0a3)),body:SafeArea(child:child));}

class LettersPage extends StatefulWidget {final VoidCallback onCorrect;const LettersPage({super.key,required this.onCorrect});@override State<LettersPage> createState()=>_LettersPageState();}
class _LettersPageState extends State<LettersPage>{
  bool english=false; bool quiz=false; int question=0; int score=0; late Map<String,String> target; late List<Map<String,String>> choices;
  List<Map<String,String>> get data=>english?englishLetters:arabicLetters;
  @override void initState(){super.initState();_newQuestion();}
  void _newQuestion(){final pool=data;target=pool[Random().nextInt(pool.length)];final others=List<Map<String,String>>.from(pool)..remove(target)..shuffle();choices=[target,...others.take(3)]..shuffle();}
  void _answer(Map<String,String> item){if(item['letter']==target['letter']){score++;widget.onCorrect();speech.praiseChild();}else{speech.encourage();}setState((){question++;_newQuestion();});}
  @override Widget build(BuildContext context){return LessonShell(title:'مدرسة الحروف',child:Column(children:[Padding(padding:const EdgeInsets.all(10),child:Column(children:[SegmentedButton<bool>(segments:const[ButtonSegment(value:false,label:Text('العربية')),ButtonSegment(value:true,label:Text('English'))],selected:{english},onSelectionChanged:(s)=>setState((){english=s.first;_newQuestion();})),const SizedBox(height:8),SegmentedButton<bool>(segments:const[ButtonSegment(value:false,label:Text('تعلم الحروف')),ButtonSegment(value:true,label:Text('اختبر نفسك'))],selected:{quiz},onSelectionChanged:(s)=>setState((){quiz=s.first;_newQuestion();}))])),if(!quiz)Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,childAspectRatio:.9,crossAxisSpacing:10,mainAxisSpacing:10),itemCount:data.length,itemBuilder:(c,i){final x=data[i];return _LearnCard(emoji:x['emoji']!,title:x['letter']!,subtitle:x['word']!,onTap:(){if(english){speech.sayEnglish('${x['letter']}. ${x['word']}');}else{speech.sayArabic('${x['letter']}، ${x['word']}');}});} )) else Expanded(child:Center(child:Padding(padding:const EdgeInsets.all(18),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text('السؤال ${question+1} • نتيجتك $score ⭐',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:18),Text(english?'Choose the letter for:':'اختر الحرف الذي تبدأ به الكلمة:',style:const TextStyle(fontSize:20)),const SizedBox(height:12),Text(target['word']!,style:const TextStyle(fontSize:32,fontWeight:FontWeight.bold)),Text(target['emoji']!,style:const TextStyle(fontSize:55)),const SizedBox(height:20),Wrap(spacing:12,runSpacing:12,alignment:WrapAlignment.center,children:choices.map((x)=>FilledButton(onPressed:()=>_answer(x),child:Text(x['letter']!,style:const TextStyle(fontSize:26)))).toList())]))))]));}
}

class NumbersPage extends StatefulWidget {final VoidCallback onCorrect;const NumbersPage({super.key,required this.onCorrect});@override State<NumbersPage> createState()=>_NumbersPageState();}
class _NumbersPageState extends State<NumbersPage>{bool english=false;@override Widget build(BuildContext context)=>LessonShell(title:'حديقة الأرقام',child:Column(children:[SwitchListTile(title:const Text('التعلم باللغة الإنجليزية'),value:english,onChanged:(v)=>setState(()=>english=v)),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:5,childAspectRatio:1,crossAxisSpacing:7,mainAxisSpacing:7),itemCount:101,itemBuilder:(c,i)=>InkWell(onTap:(){if(english){speech.sayEnglish(englishNumber(i));}else{speech.sayArabic('$i');}widget.onCorrect();},child:Container(decoration:BoxDecoration(color:Colors.primaries[i%Colors.primaries.length].shade100,borderRadius:BorderRadius.circular(12)),child:Center(child:Text('$i',style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold)))))))]));}

class MathPage extends StatefulWidget{final VoidCallback onCorrect;const MathPage({super.key,required this.onCorrect});@override State<MathPage> createState()=>_MathPageState();}
class _MathPageState extends State<MathPage> {int a=2,b=3,answer=5;String op='+';void next(){final r=Random();a=r.nextInt(9)+1;b=r.nextInt(9)+1;op=['+','−','×'][r.nextInt(3)];if(op=='−'&&a<b){final t=a;a=b;b=t;}answer=op=='+'?a+b:op=='−'?a-b:a*b;setState((){});}void check(int n){if(n==answer){widget.onCorrect();speech.praiseChild();next();}else{speech.encourage();}}@override Widget build(BuildContext context)=>LessonShell(title:'مملكة الرياضيات',child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('احسب الناتج',style:TextStyle(fontSize:24)),Text('$a $op $b = ؟',style:const TextStyle(fontSize:48,fontWeight:FontWeight.bold)),Wrap(alignment:WrapAlignment.center,children:List.generate(4,(i){final choices=[answer,answer+1,max(0,answer-1),answer+2];return Padding(padding:const EdgeInsets.all(8),child:FilledButton(onPressed:()=>check(choices[i]),child:Text('${choices[i]}',style:const TextStyle(fontSize:24))));}))]));}

class AnimalsPage extends StatefulWidget{final VoidCallback onCorrect;const AnimalsPage({super.key,required this.onCorrect});@override State<AnimalsPage> createState()=>_AnimalsPageState();}
class _AnimalsPageState extends State<AnimalsPage>{bool english=false;@override Widget build(BuildContext context)=>LessonShell(title:'مزرعة الحيوانات',child:Column(children:[Padding(padding:const EdgeInsets.all(10),child:SegmentedButton<bool>(segments:const[ButtonSegment(value:false,label:Text('العربية')),ButtonSegment(value:true,label:Text('English'))],selected:{english},onSelectionChanged:(s)=>setState(()=>english=s.first))),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:animals.length,itemBuilder:(c,i){final a=animals[i];return _LearnCard(emoji:a['emoji']!,title:english?a['en']!:a['ar']!,subtitle:english?a['descEn']!:a['sound']!,onTap:(){if(english){speech.sayEnglish('${a['en']}. ${a['descEn']}');}else{speech.sayArabic('${a['ar']}، ${a['sound']}');}widget.onCorrect();});}))]));}

class SkillsPage extends StatefulWidget{final VoidCallback onCorrect;const SkillsPage({super.key,required this.onCorrect});@override State<SkillsPage> createState()=>_SkillsPageState();}
class _SkillsPageState extends State<SkillsPage>{final List<Map<String,String>> items=[{'e':'🔴','a':'أحمر','b':'Red'},{'e':'🔵','a':'أزرق','b':'Blue'},{'e':'🟡','a':'أصفر','b':'Yellow'},{'e':'🟩','a':'أخضر','b':'Green'},{'e':'🔺','a':'مثلث','b':'Triangle'},{'e':'🟦','a':'مربع','b':'Square'},{'e':'⚪','a':'دائرة','b':'Circle'},{'e':'🍓','a':'فراولة','b':'Strawberry'},{'e':'🥕','a':'جزر','b':'Carrot'},{'e':'🍌','a':'موز','b':'Banana'}];@override Widget build(BuildContext context)=>LessonShell(title:'حديقة المهارات',child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:10,mainAxisSpacing:10),itemCount:items.length,itemBuilder:(c,i)=>_LearnCard(emoji:items[i]['e']!,title:items[i]['a']!,subtitle:items[i]['b']!,onTap:(){speech.sayArabic(items[i]['a']!);widget.onCorrect();})));}

class ValuesPage extends StatelessWidget{final VoidCallback onCorrect;const ValuesPage({super.key,required this.onCorrect});static const values=[['🧼','غسل اليدين','نغسل أيدينا بالماء والصابون قبل الطعام وبعده.'],['🪥','تنظيف الأسنان','ننظف أسناننا صباحاً ومساءً.'],['🚦','السلامة المرورية','نعبر الطريق من ممر المشاة بعد النظر يميناً ويساراً.'],['🤝','احترام الآخرين','نتحدث بلطف ونساعد أصدقاءنا.'],['🍎','غذاء صحي','نأكل الفواكه والخضر ونشرب الماء.'],['🧸','ترتيب الألعاب','نعيد ألعابنا إلى مكانها بعد اللعب.']];@override Widget build(BuildContext context)=>LessonShell(title:'القيم والسلوك',child:ListView(padding:const EdgeInsets.all(12),children:values.map((v)=>Card(child:ListTile(leading:Text(v[0],style:const TextStyle(fontSize:32)),title:Text(v[1],style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(v[2]),onTap:(){speech.sayArabic('${v[1]}. ${v[2]}');onCorrect();}))).toList()));}

class StoriesPage extends StatelessWidget{final VoidCallback onCorrect;const StoriesPage({super.key,required this.onCorrect});static const stories=[['🐜','النملة النشيطة','كانت نملة صغيرة تجمع الطعام وتعمل بنشاط، وتعاونت مع صديقاتها حتى امتلأ بيتها. نتعلم أن العمل والتعاون مهمان.'],['🌱','البذرة الصغيرة','زرع طفل بذرة وسقاها كل يوم، وبعد مدة نمت وأصبحت نبتة جميلة. نتعلم الصبر والعناية بالطبيعة.'],['🐢','السلحفاة المثابرة','واصلت السلحفاة السير بهدوء ولم تستسلم، فوصلت إلى هدفها. نتعلم أن المثابرة تقود إلى النجاح.'],['❤️','هدية المحبة','ساعد طفل صديقه عندما احتاج إليه، فشكره صديقه وأصبحا أكثر قرباً. نتعلم أن اللطف يصنع الصداقة.']];@override Widget build(BuildContext context)=>LessonShell(title:'مكتبة القصص',child:ListView(padding:const EdgeInsets.all(12),children:stories.map((s)=>Card(child:ListTile(leading:Text(s[0],style:const TextStyle(fontSize:35)),title:Text(s[1]),subtitle:const Text('اضغط لقراءة القصة'),onTap:(){Navigator.push(context,MaterialPageRoute(builder:(_)=>StoryDetailPage(emoji:s[0],title:s[1],body:s[2])));speech.sayArabic(s[2]);onCorrect();}))).toList()));}
class StoryDetailPage extends StatelessWidget{final String emoji,title,body;const StoryDetailPage({super.key,required this.emoji,required this.title,required this.body});@override Widget build(BuildContext context)=>LessonShell(title:title,child:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:90)),Text(title,style:const TextStyle(fontSize:28,fontWeight:FontWeight.bold)),const SizedBox(height:20),Text(body,textAlign:TextAlign.center,style:const TextStyle(fontSize:22,height:1.7)),const SizedBox(height:20),FilledButton(onPressed:()=>speech.sayArabic(body),child:const Text('استمع إلى القصة 🔊'))]))));}

class MemoryPage extends StatefulWidget{final VoidCallback onCorrect;const MemoryPage({super.key,required this.onCorrect});@override State<MemoryPage> createState()=>_MemoryPageState();}
class _MemoryPageState extends State<MemoryPage>{final List<String> base=['🐱','🐶','🦁','🐸','🐼','🐰'];late List<String> cards;final Set<int> opened={};final Set<int> matched={};int? first;bool busy=false;@override void initState(){super.initState();cards=[...base,...base]..shuffle();}void tap(int i)async{if(busy||matched.contains(i)||opened.contains(i))return;setState(()=>opened.add(i));if(first==null){first=i;return;}busy=true;final f=first!;if(cards[f]==cards[i]){matched.addAll([f,i]);widget.onCorrect();speech.praiseChild();}await Future.delayed(const Duration(milliseconds:650));if(!mounted)return;setState((){opened.clear();first=null;busy=false;if(matched.length==cards.length){cards=[...base,...base]..shuffle();matched.clear();}});}@override Widget build(BuildContext context)=>LessonShell(title:'لعبة الذاكرة',child:GridView.builder(padding:const EdgeInsets.all(20),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,childAspectRatio:1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:cards.length,itemBuilder:(c,i)=>InkWell(onTap:()=>tap(i),child:Container(decoration:BoxDecoration(color:matched.contains(i)?Colors.green.shade100:Colors.indigo.shade100,borderRadius:BorderRadius.circular(16)),child:Center(child:Text(opened.contains(i)||matched.contains(i)?cards[i]:'❔',style:const TextStyle(fontSize:38)))))));}

class ProgressPage extends StatelessWidget{final int stars;final List<String> completed;final String name;const ProgressPage({super.key,required this.stars,required this.completed,required this.name});@override Widget build(BuildContext context)=>LessonShell(title:'إنجازاتي',child:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('🏆',style:TextStyle(fontSize:90)),Text('أحسنت يا $name!',style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),Text('جمعت $stars نجمة ⭐',style:const TextStyle(fontSize:23)),const SizedBox(height:18),Text('الأقسام التي زرتها: ${completed.length}',style:const TextStyle(fontSize:18)),const SizedBox(height:12),Wrap(spacing:8,children:completed.map((x)=>Chip(label:Text(x))).toList())])));}

class KnowledgeCityPage extends StatelessWidget{final void Function(String) onComplete;const KnowledgeCityPage({super.key,required this.onComplete});@override Widget build(BuildContext context){final places=<Map<String,Object>>[{'emoji':'🏫','title':'مدرسة الحروف','page':LettersPage(onCorrect:()=>onComplete('letters'))},{'emoji':'🔢','title':'حديقة الأرقام','page':NumbersPage(onCorrect:()=>onComplete('numbers'))},{'emoji':'🐾','title':'مزرعة الحيوانات','page':AnimalsPage(onCorrect:()=>onComplete('animals'))},{'emoji':'📚','title':'مكتبة القصص','page':StoriesPage(onCorrect:()=>onComplete('stories'))},{'emoji':'🔬','title':'مختبر العلوم','page':ScienceLabPage(onCorrect:()=>onComplete('science'))},{'emoji':'🎨','title':'حديقة المهارات','page':SkillsPage(onCorrect:()=>onComplete('skills'))}];return LessonShell(title:'مدينة المعرفة',child:Column(children:[Container(width:double.infinity,padding:const EdgeInsets.all(22),color:const Color(0xffd7f1ff),child:const Column(children:[Text('🏙️',style:TextStyle(fontSize:76)),Text('مرحباً بك في مدينة المعرفة!',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text('اختر مبنى واكتشف عالماً جديداً')])),Expanded(child:GridView.builder(padding:const EdgeInsets.all(12),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,childAspectRatio:1.1,crossAxisSpacing:12,mainAxisSpacing:12),itemCount:places.length,itemBuilder:(c,i)=>_LearnCard(emoji:places[i]['emoji'] as String,title:places[i]['title'] as String,subtitle:'ادخل واكتشف',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>places[i]['page'] as Widget)))))]));}}

class ScienceLabPage extends StatefulWidget{final VoidCallback onCorrect;const ScienceLabPage({super.key,required this.onCorrect});@override State<ScienceLabPage> createState()=>_ScienceLabPageState();}
class _ScienceLabPageState extends State<ScienceLabPage>{final experiments=[['☀️','الضوء والظل','يتكوّن الظل عندما يحجب جسمٌ الضوء. جرّب وضع يدك بين المصباح والحائط.'],['🧲','المغناطيس','يجذب المغناطيس بعض المعادن مثل الحديد، لكنه لا يجذب الخشب أو الورق.'],['💧','حالات الماء','الماء سائل، وعندما يتجمد يصبح ثلجاً، وعندما يسخن كثيراً يتحول إلى بخار.'],['🌱','نمو النبات','يحتاج النبات إلى الماء والضوء والهواء لينمو بشكل جيد.'],['🌈','ألوان قوس قزح','نرى قوس قزح عندما يمر ضوء الشمس بقطرات الماء.']];@override Widget build(BuildContext context)=>LessonShell(title:'مختبر العلوم',child:ListView(padding:const EdgeInsets.all(14),children:[Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:Colors.cyan.shade50,borderRadius:BorderRadius.circular(20)),child:const Column(children:[Text('🔬🧪',style:TextStyle(fontSize:55)),Text('علماء صغار',style:TextStyle(fontSize:25,fontWeight:FontWeight.bold)),Text('اكتشف العالم من حولك بأمان!')])),const SizedBox(height:12),...experiments.map((e)=>Card(child:ExpansionTile(leading:Text(e[0],style:const TextStyle(fontSize:30)),title:Text(e[1],style:const TextStyle(fontWeight:FontWeight.bold)),children:[Padding(padding:const EdgeInsets.all(16),child:Text(e[2],style:const TextStyle(fontSize:17))),Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:(){speech.sayArabic('${e[1]}. ${e[2]}');widget.onCorrect();},icon:const Icon(Icons.volume_up),label:const Text('استمع وتعلم')))]))),const SizedBox(height:12),const Text('⚠️ تنبيه: نفّذ التجارب البسيطة فقط مع إشراف شخص بالغ، ولا تلمس الكهرباء أو المواد الساخنة أو أي مواد مجهولة.') ]));}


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
    ]),
    SchoolSubject('الرياضيات', '➗', 'ar', [
      SchoolLesson('الأعداد والحساب', grade == 1 ? 'أقرأ الأعداد وأكتبها وأقارن بينها، وأتعلم الجمع والطرح باستعمال أشياء محسوسة.'
        : grade == 2 ? 'أرتب الأعداد وأقارنها وأتدرب على الجمع والطرح في وضعيات بسيطة.'
        : 'أقرأ الأعداد وأفككها وأقارنها، وأوظف العمليات الأربع في مسائل من الحياة اليومية.'),
      SchoolLesson('الهندسة والقياس', 'أتعرف الأشكال الهندسية وأقيس الأطوال وأستعمل الوحدات المناسبة حسب المستوى.'),
      SchoolLesson('حل المشكلات', 'أقرأ المسألة جيداً، أحدد المعطيات والمطلوب، أختار العملية المناسبة ثم أتحقق من النتيجة.'),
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
        SchoolLesson('La famille et l’école', 'Voici ma famille. À l’école, je lis, j’écris et je joue avec mes amis.'),
      ]),
      SchoolSubject('اللغة الإنجليزية', '🇬🇧', 'en', [
        SchoolLesson('Greetings', 'Hello! Good morning! My name is Adam. How are you? I am fine, thank you.'),
        SchoolLesson('Numbers and colours', 'One, two, three, four, five. Red, blue, yellow and green.'),
        SchoolLesson('Family and school', 'This is my family. I go to school. I read, write and play.'),
      ]),
    ]);
  }
  if (grade >= 3) {
    subjects.addAll([
      SchoolSubject('التاريخ', '🏺', 'ar', [
        SchoolLesson('الزمن والتاريخ', 'أتعرف تعاقب الأحداث وأستعمل مفاهيم الأمس واليوم والغد والخط الزمني.'),
        SchoolLesson('تاريخ الجزائر', 'أتعرف محطات وشخصيات من تاريخ الجزائر وأهمية المحافظة على الذاكرة الوطنية.'),
      ]),
      SchoolSubject('الجغرافيا', '🗺️', 'ar', [
        SchoolLesson('المكان والخريطة', 'أتعرف الاتجاهات وأقرأ رموزاً بسيطة على الخريطة.'),
        SchoolLesson('الجزائر ومظاهرها', 'أتعرف تنوع التضاريس والمناخ والموارد في الجزائر.'),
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
      ],
    ))),
  );
}

class _LearnCard extends StatelessWidget{final String emoji,title,subtitle;final VoidCallback onTap;const _LearnCard({required this.emoji,required this.title,required this.subtitle,required this.onTap});@override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.orange.shade100,width:2),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.04),blurRadius:5,offset:const Offset(0,3))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(emoji,style:const TextStyle(fontSize:38)),const SizedBox(height:5),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text(subtitle,textAlign:TextAlign.center,style:TextStyle(color:Colors.grey.shade700))])));}
