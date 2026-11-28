import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() => runApp(ETajarPro());

bool isUrdu = false;
String T(String en, String ur) => isUrdu ? ur : en;

class ETajarPro extends StatefulWidget {
  @override
  _ETajarProState createState() => _ETajarProState();
}

class _ETajarProState extends State<ETajarPro> {
  @override
  void initState() { super.initState(); _loadLang(); }
  Future<void> _loadLang() async {
    final p = await SharedPreferences.getInstance();
    setState(() => isUrdu = p.getBool('isUrdu') ?? false);
  }
  Future<void> _toggleLang() async {
    final p = await SharedPreferences.getInstance();
    setState(() => isUrdu = !isUrdu);
    await p.setBool('isUrdu', isUrdu);
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-TAJR PRO',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      home: MainScreen(onToggleLang: _toggleLang),
    );
  }
}

class MainScreen extends StatefulWidget {
  final VoidCallback onToggleLang;
  MainScreen({required this.onToggleLang});
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> suppliers = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> bills = [];
  List<Map<String, dynamic>> purchases = [];
  List<Map<String, dynamic>> expenses = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      customers = _dec(p.getString('customers'));
      suppliers = _dec(p.getString('suppliers'));
      products = _dec(p.getString('products'));
      bills = _dec(p.getString('bills'));
      purchases = _dec(p.getString('purchases'));
      expenses = _dec(p.getString('expenses'));
    });
  }
  List<Map<String, dynamic>> _dec(String? s) => s == null ? [] : List<Map<String, dynamic>>.from(jsonDecode(s));
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('customers', jsonEncode(customers));
    await p.setString('suppliers', jsonEncode(suppliers));
    await p.setString('products', jsonEncode(products));
    await p.setString('bills', jsonEncode(bills));
    await p.setString('purchases', jsonEncode(purchases));
    await p.setString('expenses', jsonEncode(expenses));
  }

  double get todaySale {
    double t = 0; String today = DateTime.now().toString().substring(0, 10);
    for (var b in bills) if (b['date'].toString().startsWith(today)) t += (b['total'] ?? 0).toDouble();
    return t;
  }
  double get totalUdhaar {
    double t = 0; for (var c in customers) t += (c['balance'] ?? 0).toDouble(); return t;
  }
  double get totalProfit {
    double t = 0;
    for (var b in bills) for (var it in (b['items'] as List)) {
      double buy = (it['buyPrice'] ?? it['price']).toDouble();
      t += ((it['price'] as num).toDouble() - buy) * (it['qty'] as num).toDouble();
    }
    return t;
  }
  double get cashInHand {
    double saleCash = 0; for (var b in bills) if (b['payMode'] == 'Cash') saleCash += (b['paid'] ?? 0).toDouble();
    double exp = 0; for (var e in expenses) exp += (e['amount'] ?? 0).toDouble();
    double purCash = 0; for (var pu in purchases) if (pu['payMode'] == 'Cash') purCash += (pu['total'] ?? 0).toDouble();
    return saleCash - exp - purCash;
  }

  // ===== PRINT - THERMAL + A4 =====
  Future<void> printBill(Map<String, dynamic> bill, bool isThermal) async {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: isThermal ? PdfPageFormat(58 * PdfPageFormat.mm, double.infinity, marginAll: 4 * PdfPageFormat.mm) : PdfPageFormat.a4,
      build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Center(child: pw.Text('E-TAJR PRO', style: pw.TextStyle(fontSize: isThermal ? 16 : 28, fontWeight: pw.FontWeight.bold))),
        pw.Center(child: pw.Text('Dinga, Punjab - 100% Free & Offline', style: pw.TextStyle(fontSize: isThermal ? 9 : 12))),
        pw.Divider(),
        pw.Text('Bill No: #${bill['billNo']}  |  Date: ${bill['date'].toString().substring(0, 16)}'),
        pw.Text('Customer: ${bill['customer']}  |  Payment: ${bill['payMode']}'),
        pw.Divider(),
        ...List<pw.Widget>.from((bill['items'] as List).map((it) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Expanded(child: pw.Text('${it['name']} x ${it['qty']}')),
          pw.Text('Rs ${(it['price'] * it['qty']).toStringAsFixed(0)}'),
        ]))),
        pw.Divider(),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Discount:'), pw.Text('- Rs ${bill['discount'] ?? 0}')]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('TOTAL:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)), pw.Text('Rs ${bill['total']}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16))]),
        pw.SizedBox(height: 10),
        pw.Center(child: pw.Text('Shukriya! Dobara Zaroor Aayein ❤️', style: pw.TextStyle(fontSize: isThermal ? 9 : 12))),
        pw.Center(child: pw.Text('Powered by E-TAJR PRO', style: pw.TextStyle(fontSize: 8))),
      ]),
    ));
    await Printing.layoutPdf(onLayout: (f) async => doc.save(), name: 'Bill-${bill['billNo']}');
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      HomePro(todaySale: todaySale, totalUdhaar: totalUdhaar, profit: totalProfit, cash: cashInHand, customers: customers, products: products, bills: bills, onAddExpense: _addExpense, onToggleLang: widget.onToggleLang),
      BillPro(products: products, customers: customers, onBill: _makeBill, bills: bills, onPrint: printBill),
      KhataPro(customers: customers, onAdd: _addCustomer, onUdhaar: _udhaar, onPayment: _payment),
      StockPro(products: products, onAdd: _addProduct, onQty: _editQty, onDelete: (i) { setState(() => products.removeAt(i)); _save(); }),
      PurchasePro(products: products, suppliers: suppliers, purchases: purchases, onAddSupplier: _addSupplier, onPurchase: _makePurchase),
      ReportPro(customers: customers, bills: bills, purchases: purchases, expenses: expenses, todaySale: todaySale, totalUdhaar: totalUdhaar, profit: totalProfit, cash: cashInHand),
    ];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index, type: BottomNavigationBarType.fixed, selectedItemColor: Colors.teal,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: T('Home', 'ہوم')),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: T('Bill', 'بل')),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: T('Khata', 'کھاتہ')),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: T('Stock', 'سٹاک')),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: T('Purchase', 'خریداری')),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: T('Report', 'رپورٹ')),
        ],
      ),
    );
  }

  void _makeBill(String cust, List<Map> items, double total, double paid, String payMode, double discount) {
    Map<String, dynamic> newBill = {'billNo': bills.length + 1, 'customer': cust, 'items': items, 'total': total, 'paid': paid, 'payMode': payMode, 'discount': discount, 'date': DateTime.now().toString()};
    setState(() {
      bills.add(newBill);
      double udhaar = total - paid;
      if (udhaar > 0 && cust != 'Cash Customer') {
        int idx = customers.indexWhere((c) => c['name'] == cust);
        if (idx >= 0) customers[idx]['balance'] = (customers[idx]['balance'] ?? 0).toDouble() + udhaar;
      }
      for (var it in items) {
        int pi = products.indexWhere((p) => p['name'] == it['name']);
        if (pi >= 0) products[pi]['qty'] = (products[pi]['qty'] as num).toDouble() - (it['qty'] as num).toDouble();
      }
    });
    _save();
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(T('Bill Save!', 'بل محفوظ!')), content: Text('${T('Bill', 'بل')} #${newBill['billNo']} - Rs $total'), actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(T('Close', 'بند کریں'))),
      ElevatedButton(onPressed: () { Navigator.pop(context); printBill(newBill, true); }, child: Text('🖨️ ${T('Thermal Print', 'تھرمل پرنٹ')}')),
      ElevatedButton(onPressed: () { Navigator.pop(context); printBill(newBill, false); }, child: Text('📄 ${T('A4 Print', 'اے فور پرنٹ')}')),
    ]));
  }

  void _makePurchase(String supplier, String prodName, double buyPrice, double sellPrice, double qty, String payMode, String category) {
    setState(() {
      purchases.add({'supplier': supplier, 'product': prodName, 'buyPrice': buyPrice, 'sellPrice': sellPrice, 'qty': qty, 'total': buyPrice * qty, 'payMode': payMode, 'date': DateTime.now().toString()});
      int pi = products.indexWhere((p) => p['name'] == prodName);
      if (pi >= 0) { products[pi]['qty'] = (products[pi]['qty'] as num).toDouble() + qty; products[pi]['buyPrice'] = buyPrice; products[pi]['price'] = sellPrice; }
      else { products.add({'name': prodName, 'price': sellPrice, 'buyPrice': buyPrice, 'qty': qty, 'category': category}); }
      if (payMode == 'Udhaar') {
        int si = suppliers.indexWhere((s) => s['name'] == supplier);
        if (si >= 0) suppliers[si]['balance'] = (suppliers[si]['balance'] ?? 0).toDouble() + (buyPrice * qty);
        else suppliers.add({'name': supplier, 'phone': '', 'balance': buyPrice * qty});
      }
    });
    _save();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(T('Purchase Save! Stock Increased', 'خریداری محفوظ! سٹاک بڑھ گیا'))));
  }

  void _addCustomer() { _simpleDialog(T('New Customer', 'نیا گاہک'), ['Name / نام', 'Phone / فون'], (vals) { setState(() => customers.add({'name': vals[0], 'phone': vals[1], 'balance': 0.0})); _save(); }); }
  void _addSupplier() { _simpleDialog(T('New Supplier', 'نیا سپلائر'), ['Name / نام', 'Phone / فون'], (vals) { setState(() => suppliers.add({'name': vals[0], 'phone': vals[1], 'balance': 0.0})); _save(); }); }
  void _addProduct() { _simpleDialog(T('New Item', 'نیا سامان'), ['Name / نام', 'Sell Price', 'Buy Price', 'Qty', 'Category'], (vals) { setState(() => products.add({'name': vals[0], 'price': double.tryParse(vals[1]) ?? 0, 'buyPrice': double.tryParse(vals[2]) ?? 0, 'qty': double.tryParse(vals[3]) ?? 0, 'category': vals[4]})); _save(); }); }
  void _addExpense() { _simpleDialog(T('New Expense', 'نیا خرچہ'), ['Kis Cheez Ka?', 'Kitne Rs?'], (vals) { setState(() => expenses.add({'title': vals[0], 'amount': double.tryParse(vals[1]) ?? 0, 'date': DateTime.now().toString()})); _save(); }); }

  void _simpleDialog(String title, List<String> labels, Function(List<String>) onSave) {
    List<String> vals = List.filled(labels.length, '');
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: List.generate(labels.length, (i) => Padding(padding: EdgeInsets.only(bottom: 8), child: TextField(decoration: InputDecoration(labelText: labels[i], border: OutlineInputBorder()), keyboardType: i == 0 ? TextInputType.text : TextInputType.numberWithOptions(decimal: true), onChanged: (v) => vals[i] = v))))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(T('Cancel', 'کینسل'))), ElevatedButton(onPressed: () { if (vals[0].isNotEmpty) { onSave(vals); Navigator.pop(context); } }, child: Text(T('Save', 'محفوظ')))]));
  }
  void _udhaar(int i) { _amountDialog('${T('Udhaar', 'ادھار')} - ${customers[i]['name']}', (amt) { setState(() => customers[i]['balance'] = (customers[i]['balance'] ?? 0).toDouble() + amt); _save(); }); }
  void _payment(int i) { _amountDialog('${T('Payment Received', 'پیسے ملے')} - ${customers[i]['name']}', (amt) { setState(() => customers[i]['balance'] = (customers[i]['balance'] ?? 0).toDouble() - amt); _save(); }); }
  void _amountDialog(String title, Function(double) onOk) {
    String v = '';
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title), content: TextField(decoration: InputDecoration(labelText: 'Rs'), keyboardType: TextInputType.number, onChanged: (x) => v = x), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(T('Cancel', 'کینسل'))), ElevatedButton(onPressed: () { onOk(double.tryParse(v) ?? 0); Navigator.pop(context); }, child: Text(T('Save', 'محفوظ')))]));
  }
  void _editQty(int i, double ch) { setState(() { products[i]['qty'] = (products[i]['qty'] as num).toDouble() + ch; if ((products[i]['qty'] as num) < 0) products[i]['qty'] = 0; }); _save(); }
}

// HOME
class HomePro extends StatelessWidget {
  final double todaySale, totalUdhaar, profit, cash; final List customers, products, bills; final VoidCallback onAddExpense, onToggleLang;
  HomePro({required this.todaySale, required this.totalUdhaar, required this.profit, required this.cash, required this.customers, required this.products, required this.bills, required this.onAddExpense, required this.onToggleLang});
  @override
  Widget build(BuildContext context) {
    var low = products.where((p) => (p['qty'] as num) < 10).toList();
    return Scaffold(
      appBar: AppBar(title: Text('E-TAJR PRO'), backgroundColor: Colors.teal, foregroundColor: Colors.white, actions: [TextButton(onPressed: onToggleLang, child: Text(isUrdu ? 'ENGLISH' : 'اردو', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)))]),
      body: SingleChildScrollView(padding: EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: EdgeInsets.all(18), decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal, Colors.teal.shade700]), borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(T('Today Sale', 'آج کی سیل'), style: TextStyle(color: Colors.white70)), Text('Rs ${todaySale.toStringAsFixed(0)}', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)), SizedBox(height: 10), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('${T('Cash In Hand', 'ہاتھ میں کیش')}: Rs ${cash.toStringAsFixed(0)}', style: TextStyle(color: Colors.white)), Text('${T('Bills', 'بل')}: ${bills.length}', style: TextStyle(color: Colors.white))])])),
        SizedBox(height: 16),
        Row(children: [Expanded(child: _card(T('Total Udhaar', 'کل ادھار'), totalUdhaar, Colors.red, Icons.book)), SizedBox(width: 12), Expanded(child: _card(T('Total Profit', 'کل منافع'), profit, Colors.green, Icons.trending_up))]),
        SizedBox(height: 12),
        Row(children: [Expanded(child: _card(T('Customers', 'گاہک'), customers.length.toDouble(), Colors.blue, Icons.people)), SizedBox(width: 12), Expanded(child: _card(T('Products', 'سامان'), products.length.toDouble(), Colors.orange, Icons.inventory))]),
        SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(T('Add Expense', 'خرچہ لکھیں'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), ElevatedButton.icon(onPressed: onAddExpense, icon: Icon(Icons.add), label: Text(T('Expense', 'خرچہ')))]),
        SizedBox(height: 16),
        Text(T('Low Stock Alert', 'کم سٹاک الرٹ'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        if (low.isEmpty) Text(T('All Stock is OK ✅', 'سب سٹاک ٹھیک ہے ✅')),
        ...low.map((p) => ListTile(leading: Icon(Icons.warning, color: Colors.red), title: Text(p['name']), subtitle: Text('${T('Only', 'صرف')} ${p['qty']} ${T('left!', 'بچا ہے!')}'))).toList(),
      ]))),
    );
  }
  Widget _card(String t, double v, Color c, IconData ic) => Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: c.withOpacity(0.3))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(ic, color: c), SizedBox(height: 6), Text('Rs ${v.toStringAsFixed(0)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(t)]));
}

// BILL
class BillPro extends StatefulWidget { final List products, customers, bills; final Function(String, List<Map>, double, double, String, double) onBill; final Function(Map<String, dynamic>, bool) onPrint; BillPro({required this.products, required this.customers, required this.onBill, required this.bills, required this.onPrint}); @override _BillProState createState() => _BillProState(); }
class _BillProState extends State<BillPro> {
  Map<String, double> cart = {}; String cust = 'Cash Customer'; String payMode = 'Cash'; double discount = 0; String search = '';
  double get subtotal { double t = 0; cart.forEach((k, q) { var p = widget.products.firstWhere((e) => e['name'] == k); t += (p['price'] as num).toDouble() * q; }); return t; }
  double get total => subtotal - discount;
  @override
  Widget build(BuildContext context) {
    var filtered = widget.products.where((p) => p['name'].toString().toLowerCase().contains(search.toLowerCase())).toList();
    return Scaffold(appBar: AppBar(title: Text('${T('Bill', 'بل')} - #${widget.bills.length + 1}'), backgroundColor: Colors.teal, foregroundColor: Colors.white), body: Column(children: [
      Padding(padding: EdgeInsets.all(12), child: Column(children: [
        DropdownButtonFormField<String>(value: cust, decoration: InputDecoration(labelText: T('Customer', 'گاہک'), border: OutlineInputBorder()), items: ['Cash Customer', ...widget.customers.map((c) => c['name'].toString())].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => cust = v!)),
        SizedBox(height: 8),
        TextField(decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: T('Search Item...', 'سامان ڈھونڈیں...'), border: OutlineInputBorder()), onChanged: (v) => setState(() => search = v)),
        SizedBox(height: 8),
        Row(children: [Expanded(child: DropdownButtonFormField<String>(value: payMode, decoration: InputDecoration(labelText: T('Payment', 'ادائیگی'), border: OutlineInputBorder()), items: ['Cash', 'Udhaar', 'JazzCash', 'EasyPaisa', 'Bank'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => payMode = v!))), SizedBox(width: 8), Expanded(child: TextField(decoration: InputDecoration(labelText: T('Discount Rs', 'رعایت'), border: OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (v) => setState(() => discount = double.tryParse(v) ?? 0)))]),
      ])),
      Expanded(child: ListView.builder(itemCount: filtered.length, itemBuilder: (_, i) { var p = filtered[i]; double q = cart[p['name']] ?? 0; return ListTile(title: Text(p['name']), subtitle: Text('Rs ${p['price']} | ${T('Stock', 'سٹاک')}: ${p['qty']}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(Icons.remove), onPressed: () => setState(() { if (q > 0) { if (q == 1) cart.remove(p['name']); else cart[p['name']] = q - 1; } })), Text('$q'), IconButton(icon: Icon(Icons.add), onPressed: () => setState(() => cart[p['name']] = q + 1))])); })),
      Container(padding: EdgeInsets.all(14), color: Colors.grey[100], child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('${T('Subtotal', 'ٹوٹل')}: Rs ${subtotal.toStr
