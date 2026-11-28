import 'package:flutter/material.dart';

void main() {
  runApp(const ETajarApp());
}

bool isUrdu = false;

String T(String en, String ur) {
  return isUrdu ? ur : en;
}

class ETajarApp extends StatefulWidget {
  const ETajarApp({super.key});
  @override
  State<ETajarApp> createState() => _ETajarAppState();
}

class _ETajarAppState extends State<ETajarApp> {
  List<Map<String, dynamic>> products = [
    {"name": "Chawal 5kg", "nameUr": "چاول 5 کلو", "price": 1200, "stock": 10, "image": "https://picsum.photos/200?1"},
    {"name": "Cheeni 5kg", "nameUr": "چینی 5 کلو", "price": 850, "stock": 15, "image": "https://picsum.photos/200?2"},
    {"name": "Ghee 5kg", "nameUr": "گھی 5 کلو", "price": 2800, "stock": 8, "image": "https://picsum.photos/200?3"},
    {"name": "Daal 2kg", "nameUr": "دال 2 کلو", "price": 650, "stock": 20, "image": "https://picsum.photos/200?4"},
    {"name": "Oil 5 Liter", "nameUr": "تیل 5 لیٹر", "price": 3200, "stock": 12, "image": "https://picsum.photos/200?5"},
  ];

  List<Map<String, dynamic>> cart = [];

  void addToCart(Map<String, dynamic> p) {
    setState(() {
      cart.add(p);
    });
  }

  double get subtotal {
    double total = 0;
    for (var item in cart) {
      total += (item["price"] as num).toDouble();
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.green,
          title: Text(T("E-TAJAR", "ای تجار")),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  isUrdu = !isUrdu;
                });
              },
              child: Text(
                isUrdu ? "English" : "اردو",
                style: const TextStyle(color: Colors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: Text(
                  "${T("Cart", "ٹوکری")}: ${cart.length}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.green.shade100,
              padding: const EdgeInsets.all(12),
              child: Text(
                "${T("Total", "ٹوٹل")}: Rs ${subtotal.toStringAsFixed(0)}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  var p = products[index];
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          p["image"],
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.shopping_bag, size: 50),
                        ),
                      ),
                      title: Text(isUrdu ? p["nameUr"] : p["name"]),
                      subtitle: Text(
                        "Rs ${p["price"]} | ${T("Stock", "اسٹاک")}: ${p["stock"]}",
                      ),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () => addToCart(p),
                        child: Text(T("Add", "شامل کریں")),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (cart.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.green,
                child: Text(
                  "${T("Cart Total", "ٹوکری کا ٹوٹل")}: Rs ${subtotal.toStringAsFixed(0)}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
