import 'package:flutter/material.dart';

void main() => runApp(const ETajarApp());

class ETajarApp extends StatelessWidget {
  const ETajarApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-TAJAR',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  int idx = 0;
  final screens = const [Dashboard(), BillScreen(), KhataScreen(), StockScreen(), ReportScreen()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: Colors.green,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => idx = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Bill'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Khata'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Report'),
        ],
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('E-TAJAR', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
      const Text('Har Dukaandaar Ka Digital Saathi'),
      const SizedBox(height: 20),
      const Text('Aaj Ka Khulasa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: Card(child: Padding(padding: EdgeInsets.all(16), child: Column(children: [Text('Total Sale'), Text('Rs. 28,450', style: TextStyle(fontWeight: FontWeight.bold))])))), Expanded(child: Card(child: Padding(padding: EdgeInsets.all(16), child: Column(children: [Text('Total Udhaar'), Text('Rs. 15,200', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))]))))]),
      const SizedBox(height: 20),
      ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(double.infinity, 50)), child: Text('Naya Bill Banayein', style: TextStyle(color: Colors.white))),
    ])));
  }
}

class BillScreen extends StatelessWidget {
  const BillScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Naya Bill')), body: ListView(padding: EdgeInsets.all(16), children: [ListTile(title: Text('Cheeni 5kg'), trailing: Text('Rs. 700')), ListTile(title: Text('Chawal 2kg'), trailing: Text('Rs. 480')), ListTile(title: Text('Oil 1L'), trailing: Text('Rs. 380')), Divider(), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), Text('Rs. 1,560', style: TextStyle(fontWeight: FontWeight.bold))]), SizedBox(height: 16), ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size(double.infinity, 50)), child: Text('Bill Banayein', style: TextStyle(color: Colors.white)))]));
}

class KhataScreen extends StatelessWidget {
  const KhataScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Khata / Udhaar')), body: ListView(padding: EdgeInsets.all(16), children: [Card(child: ListTile(title: Text('Ahmed Traders'), trailing: Text('Rs. 12,500', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)))), Card(child: ListTile(title: Text('Bilal Store'), trailing: Text('Rs. 8,200', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))))]));
}

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Stock')), body: ListView(padding: EdgeInsets.all(16), children: [Card(child: ListTile(title: Text('Basmati Chawal 5kg'), subtitle: Text('Baqi: 8'), trailing: Text('Rs. 1350'))), Card(child: ListTile(title: Text('Cooking Oil 1L'), subtitle: Text('Baqi: 5 - LOW'), trailing: Text('Rs. 620')))]));
}

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Report / Munafa')), body: Padding(padding: EdgeInsets.all(16), child: Column(children: [Card(child: ListTile(title: Text('Total Sale'), trailing: Text('Rs. 1,25,450'))), Card(child: ListTile(title: Text('Munafa'), trailing: Text('Rs. 32,800')))])));
}
