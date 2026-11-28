import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(ETajarApp());

class ETajarApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-TAJAR',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> bills = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      customers = _decode(p.getString('customers'));
      products = _decode(p.getString('products'));
      bills = _decode(p.getString('bills'));
      if (products.isEmpty) {
        products = [
          {'name': 'Cheeni (1kg)', 'price': 180.0, 'qty': 50},
          {'name': 'Aata (5kg)', 'price': 650.0, 'qty': 20},
          {'name': 'Chai Patti', 'price': 450.0, 'qty': 30},
          {'name': 'Oil (1L)', 'price': 520.0, 'qty': 15},
        ];
      }
    });
  }

  List<Map<String, dynamic>> _decode(String? s) {
    if (s == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(s));
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('customers', jsonEncode(customers));
    await p.setString('products', jsonEncode(products));
    await p.setString('bills', jsonEncode(bills));
  }

  double get totalUdhaar {
    double t = 0;
    for (var c in customers) t += (c['balance'] ?? 0).toDouble();
    return t;
  }

  double get todaySale {
    double t = 0;
    String today = DateTime.now().toString().substring(0, 10);
    for (var b in bills) {
      if ((b['date'] ?? '').toString().startsWith(today)) t += (b['total'] ?? 0).toDouble();
    }
    return t;
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      HomePage(totalUdhaar: totalUdhaar, todaySale: todaySale, customers: customers, products: products, onAddCustomer: _addCustomerDialog, onAddProduct: _addProductDialog),
      BillPage(products: products, customers: customers, onBill: _makeBill),
      KhataPage(customers: customers, onAdd: _addCustomerDialog, onUdhaar: _udhaarDialog, onPayment: _paymentDialog, onDelete: (i) { setState(() { customers.removeAt(i); }); _save(); }),
      StockPage(products: products, onAdd: _addProductDialog, onEditQty: _editQty, onDelete: (i) { setState(() { products.removeAt(i); }); _save(); }),
      ReportPage(customers: customers, bills: bills, totalUdhaar: totalUdhaar, todaySale: todaySale),
    ];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Bill'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Khata'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Report'),
        ],
      ),
    );
  }

  void _makeBill(String cust, List<Map> items, double total, double paid) {
    setState(() {
      bills.add({'customer': cust, 'items': items.map((e) => {'name': e['name'], 'qty': e['qty'], 'price': e['price']}).toList(), 'total': total, 'paid': paid, 'date': DateTime.now().toString()});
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bill Save Ho Gaya! Rs $total')));
  }

  void _addCustomerDialog() {
    String name = '', phone = '';
    showDialog(context: context, builder: (_) => AlertDialog(title: Text('Naya Customer'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(decoration: InputDecoration(labelText: 'Naam'), onChanged: (v) => name = v), TextField(decoration: InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone, onChanged: (v) => phone = v)]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')), ElevatedButton(onPressed: () { if (name.isNotEmpty) { setState(() { customers.add({'name': name, 'phone': phone, 'balance': 0.0}); }); _save(); Navigator.pop(context); } }, child: Text('Save'))]));
  }

  void _addProductDialog() {
    String name = ''; String price = '', qty = '';
    showDialog(context: context, builder: (_) => AlertDialog(title: Text('Naya Saman'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(decoration: InputDecoration(labelText: 'Saman Ka Naam'), onChanged: (v) => name = v), TextField(decoration: InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number, onChanged: (v) => price = v), TextField(decoration: InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number, onChanged: (v) => qty = v)]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')), ElevatedButton(onPressed: () { if (name.isNotEmpty) { setState(() { products.add({'name': name, 'price': double.tryParse(price) ?? 0, 'qty': double.tryParse(qty) ?? 0}); }); _save(); Navigator.pop(context); } }, child: Text('Save'))]));
  }

  void _udhaarDialog(int i) {
    String amt = '';
    showDialog(context: context, builder: (_) => AlertDialog(title: Text('Udhaar Likhen - ${customers[i]['name']}'), content: TextField(decoration: InputDecoration(labelText: 'Kitne Rs Udhaar?'), keyboardType: TextInputType.number, onChanged: (v) => amt = v), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')), ElevatedButton(onPressed: () { setState(() { customers[i]['balance'] = (customers[i]['balance'] ?? 0).toDouble() + (double.tryParse(amt) ?? 0); }); _save(); Navigator.pop(context); }, child: Text('Add'))]));
  }

  void _paymentDialog(int i) {
    String amt = '';
    showDialog(context: context, builder: (_) => AlertDialog(title: Text('Paise Mile - ${customers[i]['name']}'), content: TextField(decoration: InputDecoration(labelText: 'Kitne Rs Mile?'), keyboardType: TextInputType.number, onChanged: (v) => amt = v), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { setState(() { customers[i]['balance'] = (customers[i]['balance'] ?? 0).toDouble() - (double.tryParse(amt) ?? 0); }); _save(); Navigator.pop(context); }, child: Text('Wasool'))]));
  }

  void _editQty(int i, double change) {
    setState(() { products[i]['qty'] = (products[i]['qty'] as num).toDouble() + change; if ((products[i]['qty'] as num) < 0) products[i]['qty'] = 0; });
    _save();
  }
}

// HOME
class HomePage extends StatelessWidget {
  final double totalUdhaar, todaySale; final List customers, products; final VoidCallback onAddCustomer, onAddProduct;
  HomePage({required this.totalUdhaar, required this.todaySale, required this.customers, required this.products, required this.onAddCustomer, required this.onAddProduct});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('E-TAJAR - Dinga'), backgroundColor: Colors.teal, foregroundColor: Colors.white), body: SingleChildScrollView(padding: EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Assalam-o-Alaikum, Ameen Bhai!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      SizedBox(height: 16),
      Row(children: [Expanded(child: _card('Aaj Ki Sale', 'Rs ${todaySale.toStringAsFixed(0)}', Colors.green, Icons.attach_money)), SizedBox(width: 12), Expanded(child: _card('Total Udhaar', 'Rs ${totalUdhaar.toStringAsFixed(0)}', Colors.red, Icons.book))]),
      SizedBox(height: 12),
      Row(children: [Expanded(child: _card('Customers', '${customers.length}', Colors.blue, Icons.people)), SizedBox(width: 12), Expanded(child: _card('Products', '${products.length}', Colors.orange, Icons.inventory))]),
      SizedBox(height: 20),
      Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      Row(children: [Expanded(child: ElevatedButton.icon(onPressed: onAddCustomer, icon: Icon(Icons.person_add), label: Text('Naya Customer'))), SizedBox(width: 10), Expanded(child: ElevatedButton.icon(onPressed: onAddProduct, icon: Icon(Icons.add_box), label: Text('Naya Saman')))]),
      SizedBox(height: 20),
      Text('Low Stock Alert', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ...products.where((p) => (p['qty'] as num) < 10).map((p) => ListTile(leading: Icon(Icons.warning, color: Colors.red), title: Text(p['name']), subtitle: Text('Sirf ${p['qty']} bacha hai!'))).toList(),
      if (products.where((p) => (p['qty'] as num) < 10).isEmpty) Text('Sab Stock Theek Hai ✅'),
    ])));
  }
  Widget _card(String t, String v, Color c, IconData ic) => Container(padding: EdgeInsets.all(16), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: c)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(ic, color: c), SizedBox(height: 8), Text(v, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(t)]));
}

// BILL
class BillPage extends StatefulWidget {
  final List products, customers; final Function(String, List<Map>, double, double) onBill;
  BillPage({required this.products, required this.customers, required this.onBill});
  @override
  _BillPageState createState() => _BillPageState();
}
class _BillPageState extends State<BillPage> {
  Map<String, double> cart = {}; String selectedCust = 'Cash Customer';
  double get total { double t = 0; cart.forEach((k, q) { var p = widget.products.firstWhere((e) => e['name'] == k); t += (p['price'] as num).toDouble() * q; }); return t; }
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('Naya Bill Banao'), backgroundColor: Colors.teal, foregroundColor: Colors.white), body: Column(children: [
      Padding(padding: EdgeInsets.all(12), child: DropdownButtonFormField<String>(value: selectedCust, decoration: InputDecoration(labelText: 'Customer Chunen', border: OutlineInputBorder()), items: ['Cash Customer', ...widget.customers.map((c) => c['name'].toString())].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => selectedCust = v!))),
      Expanded(child: ListView.builder(itemCount: widget.products.length, itemBuilder: (_, i) { var p = widget.products[i]; double q = cart[p['name']] ?? 0; return ListTile(title: Text(p['name']), subtitle: Text('Rs ${p['price']} | Stock: ${p['qty']}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(Icons.remove), onPressed: () => setState(() { if (q > 0) { if (q == 1) cart.remove(p['name']); else cart[p['name']] = q - 1; } })), Text('$q', style: TextStyle(fontWeight: FontWeight.bold)), IconButton(icon: Icon(Icons.add), onPressed: () => setState(() => cart[p['name']] = q + 1))])); })),
      Container(padding: EdgeInsets.all(16), color: Colors.grey[100], child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('Rs ${total.toStringAsFixed(0)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal))]), SizedBox(height: 10), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: total == 0 ? null : () => _payDialog(), child: Text('Bill Pakka Karo'), style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 14))))])),
    ]));
  }
  void _payDialog() {
    String paidStr = total.toStringAsFixed(0);
    showDialog(context: context, builder: (_) => AlertDialog(title: Text('Payment'), content: Column(mainAxisSize: MainAxisSize.min, children: [Text('Total: Rs ${total.toStringAsFixed(0)}'), SizedBox(height: 10), TextField(decoration: InputDecoration(labelText: 'Kitne Paise Mile?'), keyboardType: TextInputType.number, controller: TextEditingController(text: paidStr), onChanged: (v) => paidStr = v)]), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')), ElevatedButton(onPressed: () { double paid = double.tryParse(paidStr) ?? 0; List<Map> items = []; cart.forEach((k, q) { var p = widget.products.firstWhere((e) => e['name'] == k); items.add({'name': k, 'qty': q, 'price': p['price']}); }); widget.onBill(selectedCust, items, total, paid); setState(() => cart.clear()); Navigator.pop(context); }, child: Text('Save Bill'))]));
  }
}

// KHATA
class KhataPage extends StatelessWidget {
  final List customers; final VoidCallback onAdd; final Function(int) onUdhaar, onPayment; final Function(int) onDelete;
  KhataPage({required this.customers, required this.onAdd, required this.onUdhaar, required this.onPayment, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('Khata Book'), backgroundColor: Colors.teal, foregroundColor: Colors.white, actions: [IconButton(icon: Icon(Icons.add), onPressed: onAdd)]), body: customers.isEmpty ? Center(child: Text('Koi Customer Nahi\n+ dabaa kar add karen', textAlign: TextAlign.center)) : ListView.builder(itemCount: customers.length, itemBuilder: (_, i) { var c = customers[i]; double bal = (c['balance'] ?? 0).toDouble(); return Card(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: ListTile(leading: CircleAvatar(child: Text(c['name'][0].toUpperCase())), title: Text(c['name'], style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(c['phone'] ?? ''), trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text('Rs ${bal.toStringAsFixed(0)}', style: TextStyle(color: bal > 0 ? Colors.red : Colors.green, fontWeight: FontWeight.bold)), Text(bal > 0 ? 'Lena Hai' : 'Clear ✅', style: TextStyle(fontSize: 11))]), onTap: () => showDialog(context: context, builder: (_) => AlertDialog(title: Text(c['name']), content: Text('Balance: Rs ${bal.toStringAsFixed(0)}'), actions: [TextButton(onPressed: () { Navigator.pop(context); onUdhaar(i); }, child: Text('Udhaar +')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { Navigator.pop(context); onPayment(i); }, child: Text('Paise Mile'))]))),); }), floatingActionButton: FloatingActionButton(onPressed: onAdd, child: Icon(Icons.person_add)));
  }
}

// STOCK
class StockPage extends StatelessWidget {
  final List products; final VoidCallback onAdd; final Function(int, double) onEditQty; final Function(int) onDelete;
  StockPage({required this.products, required this.onAdd, required this.onEditQty, required this.onDelete});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text('Stock'), backgroundColor: Colors.teal, foregroundColor: Colors.white), body: ListView.builder(itemCount: products.length, itemBuilder: (_, i) { var p = products[i]; return Card(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: ListTile(leading: CircleAvatar(backgroundColor: (p['qty'] as num) < 10 ? Colors.red : Colors.teal, child: Icon(Icons.inventory, color: Colors.white)), title: Text(p['name'], style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('Price: Rs ${p['price']} | Qty: ${p['qty']}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(Icons.remove), onPressed: () => onEditQty(i, -1)), IconButton(icon: Icon(Icons.add), onPressed: () => onEditQty(i, 1)), IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => onDelete(i))]))); }), floatingActionButton: FloatingActionButton(onPressed: onAdd, child: Icon(Icons.add)));
  }
}

// REPORT
class ReportPage extends StatelessWidget {
  final List customers, bills; final double totalUdhaar, todaySale;
  ReportPage({required this.customers, required this.bills, required this.totalUdhaar, required this.todaySale});
  @override
  Widget build(BuildContext context) {
    double totalSale = 0; for (var b in bills) totalSale += (b['total'] ?? 0).toDouble();
    return Scaffold(appBar: AppBar(title: Text('Report'), backgroundColor: Colors.teal, foregroundColor: Colors.white), body: Padding(padding: EdgeInsets.all(16), child: Column(children: [
      _row('Aaj Ki Sale', todaySale), _row('Total Sale (Sab Din)', totalSale), _row('Total Udhaar (Lena Hai)', totalUdhaar), _row('Total Bills', bills.length.toDouble()),
      SizedBox(height: 20), Text('Aakhri Bills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Expanded(child: bills.isEmpty ? Center(child: Text('Abhi Koi Bill Nahi')) : ListView.builder(reverse: true, itemCount: bills.length, itemBuilder: (_, i) { var b = bills[i]; return ListTile(title: Text('${b['customer']}'), subtitle: Text('${b['date'].toString().substring(0, 16)}'), trailing: Text('Rs ${b['total']}', style: TextStyle(fontWeight: FontWeight.bold))); })),
    ])));
  }
  Widget _row(String t, double v) => Container(margin: EdgeInsets.only(bottom: 10), padding: EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.teal.withOpacity(0.08), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t, style: TextStyle(fontWeight: FontWeight.bold)), Text('Rs ${v.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal))]));
}
