import 'package:flutter/material.dart';

void main() {
  runApp(const ProApp());
}

class ProApp extends StatelessWidget {
  const ProApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProHome(),
    );
  }
}

class ProHome extends StatefulWidget {
  const ProHome({super.key});
  @override
  State<ProHome> createState() => _ProHomeState();
}

class _ProHomeState extends State<ProHome> {
  int tab = 0;
  bool wholesale = false;
  bool urdu = false;

  String t(String en, String ur) => urdu ? ur : en;

  // DATA
  List<Map<String, dynamic>> items = [
    {'name': 'Chawal 5kg', 'retail': 1200, 'ws': 1100, 'cost': 1000, 'stock': 20},
    {'name': 'Cheeni 5kg', 'retail': 850, 'ws': 780, 'cost': 720, 'stock': 15},
    {'name': 'Ghee 5kg', 'retail': 2800, 'ws': 2600, 'cost': 2500, 'stock': 3},
    {'name': 'Oil 5L', 'retail': 3200, 'ws': 3000, 'cost': 2900, 'stock': 12},
    {'name': 'Surf 1kg', 'retail': 450, 'ws': 400, 'cost': 380, 'stock': 25},
  ];

  List<Map<String, dynamic>> cart = [];
  List<Map<String, dynamic>> parties = [
    {'name': 'Ahmed Bhai', 'phone': '0300-1234567', 'lena': 2500, 'dena': 0},
    {'name': 'Supplier Imran', 'phone': '0321-9876543', 'lena': 0, 'dena': 5000},
  ];
  List<Map<String, dynamic>> purchases = [];
  List<Map<String, dynamic>> cashbook = [
    {'title': 'Opening Cash', 'type': 'IN', 'amount': 10000},
  ];
  List<Map<String, dynamic>> employees = [
    {'name': 'Bilal', 'salary': 25000, 'advance': 2000, 'hazri': 5}
  ];
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> allSales = [];

  double todaySale = 0;
  double todayProfit = 0;
  double todayKharid = 0;

  double cartTotal() {
    double total = 0;
    for (var i in cart) {
      double p = wholesale ? i['ws'].toDouble() : i['retail'].toDouble();
      total += p * i['qty'];
    }
    return total;
  }

  double totalLena() {
    double t = 0;
    for (var p in parties) { t += p['lena']; }
    return t;
  }

  double totalDena() {
    double t = 0;
    for (var p in parties) { t += p['dena']; }
    return t;
  }

  double cashIn() {
    double t = 0;
    for (var c in cashbook) { if (c['type'] == 'IN') t += c['amount']; }
    return t;
  }

  double cashOut() {
    double t = 0;
    for (var c in cashbook) { if (c['type'] == 'OUT') t += c['amount']; }
    return t;
  }

  double expenseTotal() {
    double t = 0;
    for (var e in expenses) { t += e['amount']; }
    return t;
  }

  double stockValue() {
    double t = 0;
    for (var p in items) { t += p['cost'] * p['stock']; }
    return t;
  }

  double totalSaleAll() {
    double t = 0;
    for (var s in allSales) { t += s['amount']; }
    return t + todaySale;
  }

  void addToCart(Map<String, dynamic> p) {
    setState(() {
      int idx = cart.indexWhere((e) => e['name'] == p['name']);
      if (idx == -1) {
        cart.add({'name': p['name'], 'retail': p['retail'], 'ws': p['ws'], 'cost': p['cost'], 'qty': 1});
      } else {
        cart[idx]['qty'] = cart[idx]['qty'] + 1;
      }
    });
  }

  void checkout(bool isUdhaar) {
    if (cart.isEmpty) return;
    double profit = 0;
    for (var item in cart) {
      double sp = wholesale ? item['ws'].toDouble() : item['retail'].toDouble();
      profit += (sp - item['cost']) * item['qty'];
    }
    setState(() {
      todaySale += cartTotal();
      todayProfit += profit;
      allSales.add({'title': 'Bill Rs ${cartTotal().toInt()} - ${wholesale ? 'Wholesale' : 'Retail'}', 'amount': cartTotal(), 'profit': profit});
      if (isUdhaar) {
        parties.add({'name': 'Bill Customer', 'phone': '', 'lena': cartTotal().toInt(), 'dena': 0});
      } else {
        cashbook.add({'title': 'Sale Cash', 'type': 'IN', 'amount': cartTotal().toInt()});
      }
      for (var c in cart) {
        int pi = items.indexWhere((p) => p['name'] == c['name']);
        if (pi != -1) items[pi]['stock'] = items[pi]['stock'] - c['qty'] as int;
      }
      cart.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t('Bill Done! Profit', 'بل ہو گیا! منافع')} Rs ${profit.toInt()}')));
  }

  void openAdd(String type) {
    String v1 = '';
    String v2 = '';
    String v3 = '';
    String title = '';
    String l1 = '';
    String l2 = '';
    String l3 = '';
    if (type == 'Item') { title = t('Naya Item', 'نیا سامان'); l1 = t('Naam', 'نام'); l2 = t('Retail', 'پرچون'); l3 = t('Wholesale', 'ہول سیل'); }
    if (type == 'Party') { title = t('Nayi Party', 'نئی پارٹی'); l1 = t('Naam', 'نام'); l2 = t('Phone', 'فون'); l3 = t('Lena Hai', 'لینا ہے'); }
    if (type == 'Purchase') { title = t('Nayi Kharid', 'نئی خرید'); l1 = t('Saman', 'سامان'); l2 = t('Supplier', 'سپلائر'); l3 = t('Raqam', 'رقم'); }
    if (type == 'Employee') { title = t('Naya Mulazim', 'نیا ملازم'); l1 = t('Naam', 'نام'); l2 = t('Tankhwa', 'تنخواہ'); l3 = t('Advance', 'ایڈوانس'); }
    if (type == 'Expense') { title = t('Kharcha', 'خرچہ'); l1 = t('Kis Cheez Ka', 'کس چیز کا'); l2 = t('Raqam', 'رقم'); l3 = ''; }
    if (type == 'Cash') { title = t('Cash Entry', 'کیش انٹری'); l1 = t('Kis Cheez Ka', 'کس چیز کا'); l2 = t('Raqam', 'رقم'); l3 = ''; }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: l1), onChanged: (v) => v1 = v),
            const SizedBox(height: 8),
            TextField(decoration: InputDecoration(labelText: l2), onChanged: (v) => v2 = v),
            if (l3 != '') const SizedBox(height: 8),
            if (l3 != '') TextField(decoration: InputDecoration(labelText: l3), onChanged: (v) => v3 = v),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('Cancel', 'منسوخ'))),
          ElevatedButton(
            onPressed: () {
              if (v1.isEmpty) return;
              setState(() {
                if (type == 'Item') items.add({'name': v1, 'retail': int.tryParse(v2) ?? 0, 'ws': int.tryParse(v3) ?? 0, 'cost': (int.tryParse(v3) ?? 0) - 50, 'stock': 10});
                if (type == 'Party') parties.add({'name': v1, 'phone': v2, 'lena': int.tryParse(v3) ?? 0, 'dena': 0});
                if (type == 'Purchase') {
                  purchases.add({'name': v1, 'supplier': v2, 'amount': int.tryParse(v3) ?? 0});
                  todayKharid += (int.tryParse(v3) ?? 0);
                  cashbook.add({'title': 'Kharid - $v1', 'type': 'OUT', 'amount': int.tryParse(v3) ?? 0});
                }
                if (type == 'Employee') employees.add({'name': v1, 'salary': int.tryParse(v2) ?? 0, 'advance': int.tryParse(v3) ?? 0, 'hazri': 0});
                if (type == 'Expense') {
                  expenses.add({'name': v1, 'amount': int.tryParse(v2) ?? 0});
                  cashbook.add({'title': 'Kharcha - $v1', 'type': 'OUT', 'amount': int.tryParse(v2) ?? 0});
                }
                if (type == 'Cash') cashbook.add({'title': v1, 'type': 'IN', 'amount': int.tryParse(v2) ?? 0});
              });
              Navigator.pop(ctx);
            },
            child: Text(t('Save', 'محفوظ')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B4D8C),
        title: Text(t('VYAPAR PRO', 'ویاپار پرو')),
        actions: [
          TextButton(onPressed: () => setState(() => wholesale = !wholesale), child: Text(wholesale ? 'WHOLESALE' : 'RETAIL', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          IconButton(icon: const Icon(Icons.language), onPressed: () => setState(() => urdu = !urdu)),
        ],
      ),
      body: tab == 0
          ? dashboardPage()
          : tab == 1
              ? reportPage()
              : tab == 2
                  ? itemPage()
                  : tab == 3
                      ? salePage()
                      : tab == 4
                          ? partyPage()
                          : tab == 5
                              ? cashbookPage()
                              : tab == 6
                                  ? purchasePage()
                                  : tab == 7
                                      ? employeePage()
                                      : expensePage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab, type: BottomNavigationBarType.fixed, selectedItemColor: const Color(0xFF0B4D8C), unselectedItemColor: Colors.grey, selectedFontSize: 10, unselectedFontSize: 10,
        onTap: (i) => setState(() => tab = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.dashboard), label: t('Dashboard', 'ڈیش بورڈ')),
          BottomNavigationBarItem(icon: const Icon(Icons.bar_chart), label: t('Reports', 'رپورٹس')),
          BottomNavigationBarItem(icon: const Icon(Icons.inventory), label: t('Items', 'سامان')),
          BottomNavigationBarItem(icon: const Icon(Icons.point_of_sale), label: '${t('Sale', 'سیل')} (${cart.length})'),
          BottomNavigationBarItem(icon: const Icon(Icons.group), label: t('Party', 'پارٹی')),
          BottomNavigationBarItem(icon: const Icon(Icons.account_balance_wallet), label: t('Galla', 'گلہ')),
          BottomNavigationBarItem(icon: const Icon(Icons.shopping_bag), label: t('Kharid', 'خرید')),
          BottomNavigationBarItem(icon: const Icon(Icons.people), label: t('Mulazim', 'ملازم')),
          BottomNavigationBarItem(icon: const Icon(Icons.money_off), label: t('Kharcha', 'خرچہ')),
        ],
      ),
      floatingActionButton: tab == 2
          ? FloatingActionButton(backgroundColor: const Color(0xFF0B4D8C), onPressed: () => openAdd('Item'), child: const Icon(Icons.add))
          : tab == 4
              ? FloatingActionButton(backgroundColor: Colors.orange, onPressed: () => openAdd('Party'), child: const Icon(Icons.add))
              : tab == 5
                  ? FloatingActionButton(backgroundColor: Colors.green, onPressed: () => openAdd('Cash'), child: const Icon(Icons.add))
                  : tab == 6
                      ? FloatingActionButton(backgroundColor: Colors.blue, onPressed: () => openAdd('Purchase'), child: const Icon(Icons.add))
                      : tab == 7
                          ? FloatingActionButton(backgroundColor: Colors.purple, onPressed: () => openAdd('Employee'), child: const Icon(Icons.add))
                          : tab == 8
                              ? FloatingActionButton(backgroundColor: Colors.red, onPressed: () => openAdd('Expense'), child: const Icon(Icons.add))
                              : null,
    );
  }

  Widget box(String title, String val, Color c, IconData ic) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [Icon(ic, color: Colors.white), const SizedBox(height: 4), Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)), Text(title, style: const TextStyle(color: Colors.white, fontSize: 11), textAlign: TextAlign.center)]),
      ),
    );
  }

  Widget reportRow(String title, String val, Color c) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: c, child: const Icon(Icons.check, color: Colors.white, size: 18)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(val, style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget dashboardPage() {
    double cashBaki = cashIn() - cashOut();
    int low = items.where((p) => p['stock'] < 5).length;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('Assalam-o-Alaikum Malik Sahab!', 'اسلام علیکم مالک صاحب!'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(wholesale ? t('Mode: WHOLESALE', 'موڈ: ہول سیل') : t('Mode: RETAIL', 'موڈ: پرچون'), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF0B4D8C), borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Text(t('GALLA ME CASH', 'گلہ میں کیش'), style: const TextStyle(color: Colors.white70)),
              Text('Rs ${cashBaki.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              Text('${t('Cash Aaya', 'کیش آیا')} Rs ${cashIn().toInt()} | ${t('Cash Gaya', 'کیش گیا')} Rs ${cashOut().toInt()}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [box(t('Aaj Ki Sale', 'آج کی سیل'), 'Rs ${todaySale.toInt()}', Colors.green, Icons.attach_money), const SizedBox(width: 8), box(t('Aaj Ka Profit', 'آج کا منافع'), 'Rs ${todayProfit.toInt()}', Colors.blue, Icons.trending_up)]),
          const SizedBox(height: 8),
          Row(children: [box(t('Lena Hai', 'لینا ہے'), 'Rs ${totalLena().toInt()}', Colors.orange, Icons.arrow_upward), const SizedBox(width: 8), box(t('Dena Hai', 'دینا ہے'), 'Rs ${totalDena().toInt()}', Colors.red, Icons.arrow_downward)]),
          const SizedBox(height: 8),
          Row(children: [box(t('Kharid', 'خریداری'), 'Rs ${todayKharid.toInt()}', Colors.teal, Icons.shopping_bag), const SizedBox(width: 8), box(t('Kharcha', 'خرچہ'), 'Rs ${expenseTotal().toInt()}', Colors.pink, Icons.money_off)]),
          const SizedBox(height: 12),
          if (low > 0)
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.shade200)), child: Text('⚠️ $low ${t('Items Low Stock!', 'سامان ختم ہونے والا ہے!')}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B4D8C), padding: const EdgeInsets.all(14)), onPressed: () => setState(() => tab = 1), child: Text(t('Full Report Dekho', 'مکمل رپورٹ دیکھو')))),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(14)), onPressed: () => setState(() => tab = 3), child: Text(t('Sale Shuru Karo', 'سیل شروع کرو')))),
        ],
      ),
    );
  }

  Widget reportPage() {
    double cashBaki = cashIn() - cashOut();
    double netProfit = todayProfit - expenseTotal();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('TOTAL REPORTS - PRO', 'مکمل رپورٹس - پرو'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(t('Aaj Ki Date', 'آج کی تاریخ') + ': ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [Text(t('NET PROFIT (Profit - Kharcha)', 'خالص منافع'), style: const TextStyle(color: Colors.white70)), Text('Rs ${netProfit.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))]),
          ),
          const SizedBox(height: 12),
          Text(t('SALE REPORT', 'سیل رپورٹ'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          reportRow(t('Aaj Ki Sale', 'آج کی سیل'), 'Rs ${todaySale.toInt()}', Colors.green),
          reportRow(t('Total Sale (All)', 'کل سیل'), 'Rs ${totalSaleAll().toInt()}', Colors.green),
          reportRow(t('Total Profit', 'کل منافع'), 'Rs ${todayProfit.toInt()}', Colors.blue),
          reportRow(t('Total Bills', 'کل بل'), '${allSales.length}', Colors.blue),
          const SizedBox(height: 10),
          Text(t('CASH & KHATA REPORT', 'کیش اور کھاتہ رپورٹ'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          reportRow(t('Galla Cash Baki', 'گلہ کیش باقی'), 'Rs ${cashBaki.toInt()}', Colors.teal),
          reportRow(t('Cash Aaya (IN)', 'کیش آیا'), 'Rs ${cashIn().toInt()}', Colors.teal),
          reportRow(t('Cash Gaya (OUT)', 'کیش گیا'), 'Rs ${cashOut().toInt()}', Colors.red),
          reportRow(t('Lena Hai (Customers)', 'لینا ہے'), 'Rs ${totalLena().toInt()}', Colors.orange),
          reportRow(t('Dena Hai (Suppliers)', 'دینا ہے'), 'Rs ${totalDena().toInt()}', Colors.red),
          const SizedBox(height: 10),
          Text(t('STOCK & KHARCHA REPORT', 'اسٹاک اور خرچہ رپورٹ'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          reportRow(t('Total Kharid', 'کل خریداری'), 'Rs ${todayKharid.toInt()}', Colors.teal),
          reportRow(t('Total Kharcha', 'کل خرچہ'), 'Rs ${expenseTotal().toInt()}', Colors.pink),
          reportRow(t('Stock Ki Value', 'اسٹاک کی قیمت'), 'Rs ${stockValue().toInt()}', Colors.purple),
          reportRow(t('Total Items', 'کل سامان'), '${items.length}', Colors.purple),
          reportRow(t('Total Parties', 'کل پارٹیاں'), '${parties.length}', Colors.orange),
          reportRow(t('Total Mulazim', 'کل ملازم'), '${employees.length}', Colors.brown),
          const SizedBox(height: 12),
          Text(t('BILL HISTORY', 'بل کی تاریخ'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ...allSales.map((s) => Card(child: ListTile(leading: const Icon(Icons.receipt, color: Colors.green), title: Text(s['title']), trailing: Text('Profit Rs ${s['profit'].toInt()}')))),
        ],
      ),
    );
  }

  Widget itemPage() {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        var p = items[i];
        double price = wholesale ? p['ws'].toDouble() : p['retail'].toDouble();
        bool low = p['stock'] < 5;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: low ? Colors.red.shade100 : Colors.blue.shade100, child: Text(p['name'].toString().substring(0, 1), style: TextStyle(color: low ? Colors.red : Colors.blue, fontWeight: FontWeight.bold))),
            title: Text(p['name']),
            subtitle: Text('Rs $price | ${t('Stock', 'اسٹاک')}: ${p['stock']} ${low ? 'LOW!' : ''}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => items.removeAt(i))), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B4D8C)), onPressed: () => addToCart(p), child: Text(t('Add', 'شامل')))]),
          ),
        );
      },
    );
  }

  Widget salePage() {
    if (cart.isEmpty) return Center(child: Text(t('Cart Khali Hai', 'ٹوکری خالی ہے')));
    return Column(
      children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(10), color: wholesale ? Colors.blue.shade100 : Colors.green.shade100, child: Text(wholesale ? t('WHOLESALE RATE', 'ہول سیل 
