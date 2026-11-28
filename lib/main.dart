import 'package:flutter/material.dart';
void main() => runApp(const ETajarApp());
class ETajarApp extends StatelessWidget {
  const ETajarApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'E-TAJAR', theme: ThemeData(primarySwatch: Colors.green), home: const HomeScreen());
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
    return Scaffold(body: screens[idx], bottomNavigationBar: BottomNavigationBar(currentIndex: idx, selectedItemColor: Colors.green, type: BottomNavigationBarType.fixed, onTap: (i) => setState(() => idx = i), items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Bill'), BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Khata'), BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Stock'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Report')]));
  }
}
class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('E-TAJAR', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)), const Text('Har Dukaandaar Ka Digital Saathi'), const SizedBox(height: 20), const Text('Aaj Ka Khulasa', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 12), const Text('Total Sale: Rs. 28,450'), const Text('Total Udhaar: Rs. 15,200')])));
  }
}
class BillScreen extends StatelessWidget { const BillScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Naya Bill')), body: const Center(child: Text('Bill Screen'))); }
class KhataScreen extends StatelessWidget { const KhataScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Khata')), body: const Center(child: Text('Khata Screen'))); }
class StockScreen extends StatelessWidget { const StockScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Stock')), body: const Center(child: Text('Stock Screen'))); }
class ReportScreen extends StatelessWidget { const ReportScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Report')), body: const Center(child: Text('Report Screen'))); }
