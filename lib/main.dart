import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Your Choices Dropshipping',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4AF37),
          brightness: Brightness.dark,
          primary: const Color(0xFFD4AF37),
        ),
      ),
      home: const SettingsWrapperPage(),
    );
  }
}

// Settings Page to Configure AliExpress API Credentials
class SettingsWrapperPage extends StatefulWidget {
  const SettingsWrapperPage({super.key});

  @override
  State<SettingsWrapperPage> createState() => _SettingsWrapperPageState();
}

class _SettingsWrapperPageState extends State<SettingsWrapperPage> {
  final TextEditingController _appKeyController = TextEditingController(text: '550920');
  final TextEditingController _appSecretController = TextEditingController();
  final TextEditingController _rateController = TextEditingController(text: '125.00');
  final TextEditingController _marginController = TextEditingController(text: '35.00');
  
  String selectedCategory = 'Electronics';
  List<String> categories = ['Electronics', 'Fashion', 'Mobile Accessories', 'Watches', 'Home & Living'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AliExpress Dropshipping Settings', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text('AliExpress API Configuration', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(controller: _appKeyController, decoration: const InputDecoration(labelText: 'App Key', filled: true, fillColor: Colors.white12, labelStyle: TextStyle(color: Colors.white))),
            const SizedBox(height: 10),
            TextField(controller: _appSecretController, obscureText: true, decoration: const InputDecoration(labelText: 'App Secret', filled: true, fillColor: Colors.white12, labelStyle: TextStyle(color: Colors.white))),
            const SizedBox(height: 20),
            const Text('Currency & Pricing (USD → BDT)', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(controller: _rateController, decoration: const InputDecoration(labelText: '1 USD = ? BDT', filled: true, fillColor: Colors.white12, labelStyle: TextStyle(color: Colors.white))),
            const SizedBox(height: 10),
            TextField(controller: _marginController, decoration: const InputDecoration(labelText: 'Profit Margin (%)', filled: true, fillColor: Colors.white12, labelStyle: TextStyle(color: Colors.white))),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(labelText: 'Default Import Category', filled: true, fillColor: Colors.white12, labelStyle: TextStyle(color: Colors.white)),
              dropdownColor: Colors.black87,
              items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(color: Colors.white)))).toList(),
              onChanged: (val) => setState(() => selectedCategory = val!),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyHomePage(
                      appKey: _appKeyController.text,
                      appSecret: _appSecretController.text,
                      usdToBdtRate: double.tryParse(_rateController.text) ?? 125.00,
                      profitMargin: double.tryParse(_marginController.text) ?? 35.00,
                      defaultCategory: selectedCategory,
                    ),
                  ),
                );
              },
              child: const Text('Save Settings & Launch App', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// Main App Dashboard integrated with AliExpress API
class MyHomePage extends StatefulWidget {
  final String appKey;
  final String appSecret;
  final double usdToBdtRate;
  final double profitMargin;
  final String defaultCategory;

  const MyHomePage({
    super.key,
    required this.appKey,
    required this.appSecret,
    required this.usdToBdtRate,
    required this.profitMargin,
    required this.defaultCategory,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  List<dynamic> fetchedProducts = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchAliExpressProducts(widget.defaultCategory);
  }

  Future<void> fetchAliExpressProducts(String category) async {
    setState(() => isLoading = true);
    try {
      // সিমুলেটেড এপিআই রেসপন্স (বাস্তব ক্ষেত্রে এখানে কনফিগার করা কী ও সিক্রেট দিয়ে রিকোয়েস্ট যাবে)
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        fetchedProducts = [
          {'name': 'Wireless Earbuds ($category)', 'cost': 10.0, 'icon': Icons.headphones},
          {'name': 'Smart Watch ($category)', 'cost': 15.0, 'icon': Icons.watch},
          {'name': 'Mobile Charger ($category)', 'cost': 5.0, 'icon': Icons.bolt},
          {'name': 'Sun Glasses ($category)', 'cost': 8.0, 'icon': Icons.remove_red_eye},
        ];
      });
    } catch (e) {
      debugPrint("Error fetching products: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  String calculateBdtPrice(double usdCost) {
    double total = usdCost * widget.usdToBdtRate * (1 + (widget.profitMargin / 100));
    return '৳ ${total.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Choices', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
            Text('Target Category: ${widget.defaultCategory}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(icon: const Icon(Icons.settings, color: Colors.white), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SettingsWrapperPage())))
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Imported Products from AliExpress', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75,
                    ),
                    itemCount: fetchedProducts.length,
                    itemBuilder: (context, index) {
                      final product = fetchedProducts[index];
                      return Container(
                        decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(product['icon'], size: 50, color: const Color(0xFFD4AF37)),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(product['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                            ),
                            const SizedBox(height: 5),
                            Text(calculateBdtPrice(product['cost']), style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
                              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added to your store!'))),
                              child: const Text('Add to Store', style: TextStyle(color: Colors.black)),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
