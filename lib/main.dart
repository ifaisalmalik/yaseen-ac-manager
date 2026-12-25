import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:local_auth/local_auth.dart';

const businessName = 'YASEEN Refrigeration & AC Works';
const businessPhone = '03002196130';
const businessAddress = 'Shop No. 4, Plot No. C8, Block T, Babar Manzil, North Nazimabad, Karachi, Pakistan';
final money = NumberFormat('#,##0.00', 'en_PK');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDb.instance.database;
  runApp(const YaseenApp());
}

class AppDb {
  AppDb._();
  static final instance = AppDb._();
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(p.join(root, 'yaseen_ac_manager.db'), version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, address TEXT, area TEXT, created_at TEXT)');
        await db.execute('CREATE TABLE jobs(id INTEGER PRIMARY KEY AUTOINCREMENT, customer_id INTEGER, customer_name TEXT, service TEXT, appliance TEXT, problem TEXT, labour REAL, parts REAL, discount REAL, total REAL, received REAL, status TEXT, created_at TEXT)');
        await db.execute('CREATE TABLE expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, amount REAL, note TEXT, created_at TEXT)');
        await db.execute('CREATE TABLE inventory(id INTEGER PRIMARY KEY AUTOINCREMENT, item TEXT, qty REAL, cost REAL, sale REAL)');
      });
    return _db!;
  }
}

class YaseenApp extends StatelessWidget {
  const YaseenApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'YASEEN AC Manager',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff123b5d)), useMaterial3: true),
    home: const LockPage());
}

class LockPage extends StatefulWidget { const LockPage({super.key}); @override State<LockPage> createState()=>_LockPageState(); }
class _LockPageState extends State<LockPage> {
  final pin = TextEditingController(); String error='';
  Future<void> unlock() async {
    final prefs=await SharedPreferences.getInstance();
    final saved=prefs.getString('owner_pin') ?? '1234';
    if(pin.text==saved){ if(mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder:(_)=>const HomePage())); }
    else setState(()=>error='غلط PIN۔ دوبارہ کوشش کریں۔');
  }
  Future<void> fingerprint() async {
    try { final auth=LocalAuthentication(); if(await auth.isDeviceSupported() && await auth.authenticate(localizedReason:'YASEEN AC Manager کھولنے کے لیے تصدیق کریں')) { if(mounted) Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomePage())); } }
    catch (_) { setState(()=>error='فنگرپرنٹ دستیاب نہیں۔ PIN استعمال کریں۔'); }
  }
  @override Widget build(BuildContext context)=>Scaffold(body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:360),child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.ac_unit,size:64,color:Color(0xff123b5d)),const SizedBox(height:12),const Text('YASEEN AC Manager',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),const Text('Owner Login'),const SizedBox(height:24),TextField(controller:pin,keyboardType:TextInputType.number,obscureText:true,maxLength:8,decoration:const InputDecoration(labelText:'PIN',border:OutlineInputBorder()),onSubmitted:(_)=>unlock()),if(error.isNotEmpty) Text(error,style:const TextStyle(color:Colors.red)),FilledButton(onPressed:unlock,child:const Text('Unlock')),TextButton.icon(onPressed:fingerprint,icon:const Icon(Icons.fingerprint),label:const Text('Fingerprint'))])))));
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
 int tab=0;
 final pages=const [DashboardPage(), CustomersPage(), JobsPage(), ExpensesPage(), InventoryPage(), ReportsPage(), SettingsPage()];
 final labels=['Dashboard','Customers','Service Jobs','Expenses','Stock','Reports','Settings'];
 final icons=[Icons.dashboard,Icons.people,Icons.build,Icons.money_off,Icons.inventory,Icons.bar_chart,Icons.settings];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(labels[tab]),backgroundColor:Theme.of(context).colorScheme.inversePrimary),body:pages[tab],bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:List.generate(labels.length,(i)=>NavigationDestination(icon:Icon(icons[i]),label:labels[i]))));
}

class DashboardPage extends StatefulWidget { const DashboardPage({super.key}); @override State<DashboardPage> createState()=>_DashboardPageState(); }
class _DashboardPageState extends State<DashboardPage> {
 Future<Map<String,double>> totals() async { final db=await AppDb.instance.database; final j=await db.query('jobs'); final e=await db.query('expenses'); double income=0,balance=0,cost=0; for(final r in j){income+=(r['received'] as num?)?.toDouble()??0; balance+=((r['total'] as num?)?.toDouble()??0)-((r['received'] as num?)?.toDouble()??0);} for(final r in e){cost+=(r['amount'] as num?)?.toDouble()??0;} return {'income':income,'balance':balance,'expenses':cost}; }
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,double>>(future:totals(),builder:(c,s){final d=s.data??{};return ListView(padding:const EdgeInsets.all(16),children:[const Text(businessName,style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),const Text(businessPhone),const SizedBox(height:18),Wrap(spacing:10,runSpacing:10,children:[_tile('Received',d['income']??0,Colors.green),_tile('Outstanding',d['balance']??0,Colors.orange),_tile('Expenses',d['expenses']??0,Colors.red)]),const SizedBox(height:18),const Text('Services',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const Text('AC Service • AC Installation • Gas Charging • AC Repair • Refrigerator Repair • Deep Freezer Repair • Water Dispenser Repair')]);});
 Widget _tile(String title,double value,Color color)=>SizedBox(width:155,child:Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title),const SizedBox(height:8),Text('Rs ${money.format(value)}',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold,color:color))]))));
}

class CustomersPage extends StatefulWidget { const CustomersPage({super.key}); @override State<CustomersPage> createState()=>_CustomersPageState(); }
class _CustomersPageState extends State<CustomersPage> {
 Future<List<Map<String,Object?>>> load() async=>(await AppDb.instance.database).query('customers',orderBy:'id DESC');
 Future<void> add() async { final name=TextEditingController(),phone=TextEditingController(),address=TextEditingController(),area=TextEditingController(); final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Add Customer'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Name *')),TextField(controller:phone,decoration:const InputDecoration(labelText:'Phone')),TextField(controller:address,decoration:const InputDecoration(labelText:'Address')),TextField(controller:area,decoration:const InputDecoration(labelText:'Area'))])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))])); if(ok==true&&name.text.trim().isNotEmpty){await (await AppDb.instance.database).insert('customers',{'name':name.text.trim(),'phone':phone.text,'address':address.text,'area':area.text,'created_at':DateTime.now().toIso8601String()});setState((){});} }
 @override Widget build(BuildContext context)=>Scaffold(floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:FutureBuilder<List<Map<String,Object?>>>(future:load(),builder:(c,s)=>ListView(children:(s.data??[]).map((r)=>ListTile(title:Text('${r['name']}'),subtitle:Text('${r['phone']??''} • ${r['area']??''}'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await (await AppDb.instance.database).delete('customers',where:'id=?',whereArgs:[r['id']]);setState((){});}))).toList())));
}

const services=['AC Service','AC Installation','Gas Charging','AC Repair','Refrigerator Repair','Deep Freezer Repair','Water Dispenser Repair'];
class JobsPage extends StatefulWidget { const JobsPage({super.key}); @override State<JobsPage> createState()=>_JobsPageState(); }
class _JobsPageState extends State<JobsPage> {
 Future<List<Map<String,Object?>>> load() async=>(await AppDb.instance.database).query('jobs',orderBy:'id DESC');
 Future<void> add() async { final db=await AppDb.instance.database; final customers=await db.query('customers'); if(!mounted)return; if(customers.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('پہلے Customer شامل کریں۔')));return;} int cid=customers.first['id'] as int; String cname=customers.first['name'] as String,service=services.first; final appliance=TextEditingController(),problem=TextEditingController(),labour=TextEditingController(text:'0'),parts=TextEditingController(text:'0'),discount=TextEditingController(text:'0'),received=TextEditingController(text:'0'); final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,set)=>AlertDialog(title:const Text('New Service Job'),content:SizedBox(width:360,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButtonFormField<int>(value:cid,items:customers.map((r)=>DropdownMenuItem(value:r['id'] as int,child:Text('${r['name']}'))).toList(),onChanged:(v)=>set(()=>cid=v!),decoration:const InputDecoration(labelText:'Customer')),DropdownButtonFormField<String>(value:service,items:services.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>set(()=>service=v!),decoration:const InputDecoration(labelText:'Service')),TextField(controller:appliance,decoration:const InputDecoration(labelText:'Appliance / Model')),TextField(controller:problem,decoration:const InputDecoration(labelText:'Problem')),TextField(controller:labour,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Labour Rs')),TextField(controller:parts,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Parts Rs')),TextField(controller:discount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Discount Rs')),TextField(controller:received,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Received Rs'))]))),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save Job'))]))); if(ok==true){double n(String s)=>double.tryParse(s)??0;final total=(n(labour.text)+n(parts.text)-n(discount.text)).clamp(0,double.infinity);await db.insert('jobs',{'customer_id':cid,'customer_name':cname,'service':service,'appliance':appliance.text,'problem':problem.text,'labour':n(labour.text),'parts':n(parts.text),'discount':n(discount.text),'total':total,'received':n(received.text).clamp(0,total),'status':'Pending','created_at':DateTime.now().toIso8601String()});setState((){});} }
 @override Widget build(BuildContext context)=>Scaffold(floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:FutureBuilder<List<Map<String,Object?>>>(future:load(),builder:(c,s)=>ListView(children:(s.data??[]).map((r)=>Card(child:ListTile(title:Text('#${r['id']} • ${r['customer_name']}'),subtitle:Text('${r['service']}\nTotal Rs ${money.format(r['total'])} | Balance Rs ${money.format(((r['total'] as num)- (r['received'] as num)))}'),isThreeLine:true,trailing:PopupMenuButton<String>(onSelected:(v)async{await (await AppDb.instance.database).update('jobs',{'status':v},where:'id=?',whereArgs:[r['id']]);setState((){});},itemBuilder:(_)=>['Pending','In Progress','Completed'].map((x)=>PopupMenuItem(value:x,child:Text(x))).toList())))).toList())));
}

class ExpensesPage extends StatefulWidget { const ExpensesPage({super.key}); @override State<ExpensesPage> createState()=>_ExpensesPageState(); }
class _ExpensesPageState extends State<ExpensesPage>{ Future<List<Map<String,Object?>>> load()async=>(await AppDb.instance.database).query('expenses',orderBy:'id DESC'); Future<void> add()async{final t=TextEditingController(),a=TextEditingController(),n=TextEditingController();final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Add Expense'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:t,decoration:const InputDecoration(labelText:'Expense title')),TextField(controller:a,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Amount Rs')),TextField(controller:n,decoration:const InputDecoration(labelText:'Note'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))]));if(ok==true&&t.text.isNotEmpty){await(await AppDb.instance.database).insert('expenses',{'title':t.text,'amount':double.tryParse(a.text)??0,'note':n.text,'created_at':DateTime.now().toIso8601String()});setState((){});}} @override Widget build(BuildContext context)=>Scaffold(floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:FutureBuilder<List<Map<String,Object?>>>(future:load(),builder:(c,s)=>ListView(children:(s.data??[]).map((r)=>ListTile(title:Text('${r['title']}'),subtitle:Text('${r['note']??''}'),trailing:Text('Rs ${money.format(r['amount'])}'))).toList())));}

class InventoryPage extends StatefulWidget { const InventoryPage({super.key}); @override State<InventoryPage> createState()=>_InventoryPageState(); }
class _InventoryPageState extends State<InventoryPage>{Future<List<Map<String,Object?>>> load()async=>(await AppDb.instance.database).query('inventory',orderBy:'id DESC');Future<void> add()async{final item=TextEditingController(),qty=TextEditingController(text:'1'),cost=TextEditingController(text:'0'),sale=TextEditingController(text:'0');final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Add Stock Item'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:item,decoration:const InputDecoration(labelText:'Item name')),TextField(controller:qty,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity')),TextField(controller:cost,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Purchase cost')),TextField(controller:sale,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Sale price'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))]));if(ok==true&&item.text.isNotEmpty){await(await AppDb.instance.database).insert('inventory',{'item':item.text,'qty':double.tryParse(qty.text)??0,'cost':double.tryParse(cost.text)??0,'sale':double.tryParse(sale.text)??0});setState((){});}}@override Widget build(BuildContext context)=>Scaffold(floatingActionButton:FloatingActionButton(onPressed:add,child:const Icon(Icons.add)),body:FutureBuilder<List<Map<String,Object?>>>(future:load(),builder:(c,s)=>ListView(children:(s.data??[]).map((r)=>ListTile(title:Text('${r['item']}'),subtitle:Text('Qty ${r['qty']} • Cost Rs ${r['cost']}'),trailing:Text('Sale Rs ${r['sale']}'))).toList())));}

class ReportsPage extends StatelessWidget { const ReportsPage({super.key}); Future<void> pdfReport(BuildContext context)async{final db=await AppDb.instance.database;final customers=await db.query('customers');final jobs=await db.query('jobs');final expenses=await db.query('expenses');final doc=pw.Document();doc.addPage(pw.MultiPage(build:(c)=>[pw.Text(businessName,style:pw.TextStyle(fontSize:20,fontWeight:pw.FontWeight.bold)),pw.Text('Phone: $businessPhone'),pw.SizedBox(height:12),pw.Text('Report generated: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}'),pw.Text('Customers: ${customers.length}'),pw.Text('Service jobs: ${jobs.length}'),pw.Text('Expenses: ${expenses.length}'),pw.SizedBox(height:12),pw.Table.fromTextArray(headers:['Job','Customer','Service','Total','Received'],data:jobs.map((r)=>['${r['id']}','${r['customer_name']}','${r['service']}','${r['total']}','${r['received']}']).toList())]));await Printing.layoutPdf(onLayout:(_)=>doc.save());} @override Widget build(BuildContext context)=>Center(child:FilledButton.icon(onPressed:()=>pdfReport(context),icon:const Icon(Icons.picture_as_pdf),label:const Text('Generate PDF Report')));}

class SettingsPage extends StatefulWidget { const SettingsPage({super.key}); @override State<SettingsPage> createState()=>_SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage>{final pin=TextEditingController();Future<void> savePin()async{if(pin.text.length<4){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('PIN کم از کم 4 ہندسوں کا ہونا چاہیے۔')));return;}final p=await SharedPreferences.getInstance();await p.setString('owner_pin',pin.text);pin.clear();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('PIN محفوظ ہو گیا۔')));}@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[const Text(businessName,style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const Text(businessAddress),const Text('Phone: $businessPhone'),const Divider(height:32),const Text('Change Owner PIN',style:TextStyle(fontWeight:FontWeight.bold)),TextField(controller:pin,keyboardType:TextInputType.number,obscureText:true,maxLength:8,decoration:const InputDecoration(labelText:'New PIN')),FilledButton(onPressed:savePin,child:const Text('Save PIN')),const Divider(height:32),const Text('Backup: Google Drive integration ابھی configure نہیں ہوئی۔ اپنا فون تبدیل کرنے سے پہلے ایپ ڈیٹا ضائع ہونے کا خطرہ ہے۔'),const SizedBox(height:8),const Text('Security: PIN فعال ہے۔ Fingerprint فون کے biometric نظام کے ذریعے دستیاب ہونے پر کام کرے گا۔')]);}
