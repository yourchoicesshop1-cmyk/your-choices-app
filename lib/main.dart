
import 'package:flutter/material.dart';

void main() {
  runApp(const YourChoicesApp());
}

const Color gold = Color(0xFFD4AF37);
const Color black = Color(0xFF101010);
const Color cream = Color(0xFFFFFDF5);
const Color darkGold = Color(0xFF8D7025);

class Product {
  final String name;
  final String category;
  final String description;
  final double price;
  final double oldPrice;
  final String image;
  final List<String> variations;
  final int stock;

  const Product({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.image,
    this.variations = const [],
    this.stock = 10,
  });

  double get discount =>
      oldPrice > price ? ((oldPrice - price) / oldPrice * 100) : 0;
}

const List<Product> demoProducts = [
  Product(
    name: 'Wireless Earbuds',
    category: 'Electronics',
    description: 'Premium wireless earbuds with clear sound and comfortable fit.',
    price: 1250,
    oldPrice: 1800,
    image: '🎧',
    variations: ['Black', 'White'],
  ),
  Product(
    name: 'Luxury Smart Watch',
    category: 'Watches',
    description: 'Elegant smart watch with fitness tracking and notifications.',
    price: 2200,
    oldPrice: 3000,
    image: '⌚',
    variations: ['Black', 'Silver', 'Gold'],
  ),
  Product(
    name: 'Premium Sunglasses',
    category: 'Fashion',
    description: 'Stylish sunglasses for everyday use.',
    price: 850,
    oldPrice: 1200,
    image: '🕶️',
    variations: ['Black', 'Brown'],
  ),
  Product(
    name: 'Smart Phone',
    category: 'Electronics',
    description: 'Modern smartphone with a beautiful display.',
    price: 14500,
    oldPrice: 16500,
    image: '📱',
    variations: ['Black', 'Blue'],
  ),
  Product(
    name: 'Beauty Skin Care',
    category: 'Beauty',
    description: 'A simple skincare product for your daily routine.',
    price: 650,
    oldPrice: 850,
    image: '🧴',
  ),
  Product(
    name: 'Mobile Accessories',
    category: 'Electronics',
    description: 'Useful accessories for your mobile phone.',
    price: 450,
    oldPrice: 600,
    image: '🔌',
  ),
  Product(
    name: 'Fashion Bag',
    category: 'Fashion',
    description: 'Elegant everyday fashion bag.',
    price: 1850,
    oldPrice: 2400,
    image: '👜',
    variations: ['Black', 'Cream', 'Brown'],
  ),
  Product(
    name: 'Home Decor',
    category: 'Home',
    description: 'Beautiful decoration for your home.',
    price: 950,
    oldPrice: 1250,
    image: '🏡',
  ),
];

class CartItem {
  final Product product;
  final String variation;
  int quantity;

  CartItem(this.product, this.variation, {this.quantity = 1});

  double get total => product.price * quantity;
}

class YourChoicesApp extends StatelessWidget {
  const YourChoicesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Your Choices',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: black,
          secondary: gold,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: gold,
          centerTitle: true,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  final List<CartItem> cart = [];
  final List<Product> wishlist = [];
  final List<String> orders = [];
  final List<String> addresses = [];
  final Set<Product> reviewedProducts = {};
  final TextEditingController searchController = TextEditingController();

  String search = '';
  String selectedCategory = 'All';
  String sortBy = 'Default';
  String coupon = '';
  String userName = '';
  String userEmail = '';
  String userPhone = '';
  bool loggedIn = false;
  bool notificationsEnabled = true;
  bool showSocial = true;
  String paymentMethod = 'Cash on Delivery';

  final List<String> categories = [
    'All',
    'Electronics',
    'Watches',
    'Fashion',
    'Beauty',
    'Home',
  ];

  double get subtotal =>
      cart.fold(0, (sum, item) => sum + item.total);

  double get discount =>
      coupon.toUpperCase() == 'WELCOME10' ? subtotal * .10 : 0;

  double get delivery => cart.isEmpty ? 0 : 80;

  double get total => subtotal - discount + delivery;

  List<Product> get filteredProducts {
    List<Product> result = demoProducts.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase()) ||
          p.category.toLowerCase().contains(search.toLowerCase());
      final matchesCategory =
          selectedCategory == 'All' || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    if (sortBy == 'Price: Low to High') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'Price: High to Low') {
      result.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'Discount') {
      result.sort((a, b) => b.discount.compareTo(a.discount));
    }
    return result;
  }

  void addToCart(Product product, String variation) {
    setState(() {
      final index = cart.indexWhere(
        (item) =>
            item.product.name == product.name &&
            item.variation == variation,
      );
      if (index >= 0) {
        cart[index].quantity++;
      } else {
        cart.add(CartItem(product, variation));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart')),
    );
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          onAdd: (variation) => addToCart(product, variation),
          onWishlist: () {
            setState(() {
              if (wishlist.contains(product)) {
                wishlist.remove(product);
              } else {
                wishlist.add(product);
              }
            });
          },
          isWishlisted: wishlist.contains(product),
          onReview: () => showReviewDialog(product),
        ),
      ),
    );
  }

  void showReviewDialog(Product product) {
    int rating = 5;
    final comment = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Review ${product.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Your rating'),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    onPressed: () => setDialogState(() => rating = i + 1),
                    icon: Icon(
                      Icons.star,
                      color: i < rating ? gold : Colors.grey,
                    ),
                  ),
                ),
              ),
              TextField(
                controller: comment,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Write your review',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => reviewedProducts.add(product));
                Navigator.pop(context);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Demo review submitted successfully'),
                  ),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  void showLogin() {
    final name = TextEditingController(text: userName);
    final phone = TextEditingController(text: userPhone);
    final email = TextEditingController(text: userEmail);
    final password = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Your Choices Account'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              const Icon(Icons.account_circle, size: 65, color: gold),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
              ),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email address'),
              ),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 12),
              const Text(
                'OTP and account verification are Demo only. '
                'Laravel API connection is required for real authentication.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: black,
              foregroundColor: gold,
            ),
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().isEmpty ||
                  password.text.isEmpty) {
                return;
              }
              setState(() {
                userName = name.text.trim();
                userPhone = phone.text.trim();
                userEmail = email.text.trim();
                loggedIn = true;
              });
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('Demo login successful')),
              );
            },
            child: const Text('Login / Register'),
          ),
        ],
      ),
    );
  }

  void showAddresses() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('My Addresses'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Enter your delivery address',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      setState(() => addresses.add(controller.text.trim()));
                      setDialogState(() {});
                      controller.clear();
                    }
                  },
                  child: const Text('Add Address'),
                ),
                ...addresses.map(
                  (address) => ListTile(
                    title: Text(address),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        setState(() => addresses.remove(address));
                        setDialogState(() {});
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void checkout() {
    if (cart.isEmpty) return;

    final name = TextEditingController(text: userName);
    final phone = TextEditingController(text: userPhone);
    final address = TextEditingController(
      text: addresses.isNotEmpty ? addresses.first : '',
    );
    final note = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Checkout'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                TextField(
                  controller: address,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Delivery address'),
                ),
                TextField(
                  controller: note,
                  decoration: const InputDecoration(labelText: 'Order note (optional)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: paymentMethod,
                  decoration: const InputDecoration(labelText: 'Payment method'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Cash on Delivery',
                      child: Text('Cash on Delivery'),
                    ),
                    DropdownMenuItem(
                      value: 'Online Payment (Demo)',
                      child: Text('Online Payment (Demo)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => paymentMethod = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text('Total: ৳${total.toStringAsFixed(0)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.text.trim().isEmpty ||
                    phone.text.trim().isEmpty ||
                    address.text.trim().isEmpty) {
                  return;
                }
                setState(() {
                  orders.insert(
                    0,
                    'Order #YC${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}'
                    '\n${name.text}\n${phone.text}\n${address.text}'
                    '\nTotal: ৳${total.toStringAsFixed(0)}'
                    '\nStatus: Pending (Demo)',
                  );
                  cart.clear();
                  coupon = '';
                  userName = name.text.trim();
                  userPhone = phone.text.trim();
                });
                Navigator.pop(dialogContext);
                showDialog(
                  context: this.context,
                  builder: (context) => AlertDialog(
                    title: const Text('Order placed!'),
                    content: const Text(
                      'Your demo order has been created. '
                      'It has not been sent to your website yet.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() => tab = 3);
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget productCard(Product product) {
    return InkWell(
      onTap: () => openProduct(product),
      child: Card(
        color: Colors.white,
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF3F0E8),
                    child: Center(
                      child: Text(
                        product.image,
                        style: const TextStyle(fontSize: 65),
                      ),
                    ),
                  ),
                  if (product.discount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: black,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${product.discount.toStringAsFixed(0)}% OFF',
                          style: const TextStyle(
                            color: gold,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          if (wishlist.contains(product)) {
                            wishlist.remove(product);
                          } else {
                            wishlist.add(product);
                          }
                        });
                      },
                      icon: Icon(
                        wishlist.contains(product)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: darkGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '৳${product.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: black,
                        foregroundColor: gold,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                      ),
                      onPressed: () => openProduct(product),
                      child: const Text('View Product'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: black,
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [black, Color(0xFF39301A)],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR CHOICES',
                style: TextStyle(
                  color: gold,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Discover Quality Products',
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
              Text(
                'Luxury • Style • Everyday Essentials',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: searchController,
          onChanged: (value) => setState(() => search = value),
          decoration: InputDecoration(
            hintText: 'Search products...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Shop by Category'),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories.map((category) {
              final selected = selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  selectedColor: gold,
                  onSelected: (_) =>
                      setState(() => selectedCategory = category),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(child: SectionTitle(title: 'Our Products')),
            DropdownButton<String>(
              value: sortBy,
              items: const [
                DropdownMenuItem(value: 'Default', child: Text('Default')),
                DropdownMenuItem(
                  value: 'Price: Low to High',
                  child: Text('Price ↑'),
                ),
                DropdownMenuItem(
                  value: 'Price: High to Low',
                  child: Text('Price ↓'),
                ),
                DropdownMenuItem(value: 'Discount', child: Text('Discount')),
              ],
              onChanged: (value) =>
                  setState(() => sortBy = value ?? 'Default'),
            ),
          ],
        ),
        if (filteredProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('No products found')),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .67,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) =>
                productCard(filteredProducts[index]),
          ),
        const SizedBox(height: 20),
        footer(),
      ],
    );
  }

  Widget footer() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR CHOICES',
            style: TextStyle(
              color: gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover quality products at affordable prices.',
            style: TextStyle(color: Colors.white70),
          ),
          const Divider(color: Colors.white24),
          footerLink('About Us'),
          footerLink('Contact Information'),
          footerLink('Privacy Policy'),
          footerLink('Terms & Conditions'),
          footerLink('Return & Refund Policy'),
          footerLink('Delivery Information'),
        ],
      ),
    );
  }

  Widget footerLink(String title) {
    return TextButton(
      onPressed: () => showInfo(title),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(color: Colors.white70)),
      ),
    );
  }

  void showInfo(String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: const Text(
          'This information page will be connected to yourchoices.shop '
          'when the Laravel API and website pages are integrated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget cartPage() {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const SectionTitle(title: 'My Cart'),
        if (cart.isEmpty)
          const Padding(
            padding: EdgeInsets.all(35),
            child: Center(child: Text('Your cart is empty')),
          ),
        ...cart.map((item) => Card(
              child: ListTile(
                leading: Text(item.product.image,
                    style: const TextStyle(fontSize: 30)),
                title: Text(item.product.name),
                subtitle: Text(
                  '${item.variation.isEmpty ? '' : '${item.variation} • '}'
                  '৳${item.product.price.toStringAsFixed(0)}',
                ),
                trailing: SizedBox(
                  width: 115,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() {
                          item.quantity--;
                          if (item.quantity <= 0) cart.remove(item);
                        }),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        onPressed: () => setState(() => item.quantity++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ),
              ),
            )),
        if (cart.isNotEmpty) ...[
          const SizedBox(height: 15),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Coupon code',
              hintText: 'Try WELCOME10',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => coupon = value),
          ),
          const SizedBox(height: 10),
          if (coupon.isNotEmpty)
            Text(
              coupon.toUpperCase() == 'WELCOME10'
                  ? '10% demo discount applied'
                  : 'Invalid demo coupon',
              style: TextStyle(
                color: coupon.toUpperCase() == 'WELCOME10'
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          summaryRow('Subtotal', subtotal),
          summaryRow('Discount', -discount),
          summaryRow('Delivery', delivery),
          const Divider(),
          summaryRow('Total', total, bold: true),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: black,
              foregroundColor: gold,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: checkout,
            child: const Text('Proceed to Checkout'),
          ),
        ],
      ],
    );
  }

  Widget summaryRow(String label, double amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              )),
          Text(
            '৳${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: bold ? darkGold : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget wishlistPage() {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const SectionTitle(title: 'My Wishlist'),
        if (wishlist.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: Text('No saved products yet')),
          ),
        ...wishlist.map(
          (product) => Card(
            child: ListTile(
              leading: Text(product.image,
                  style: const TextStyle(fontSize: 30)),
              title: Text(product.name),
              subtitle: Text('৳${product.price.toStringAsFixed(0)}'),
              onTap: () => openProduct(product),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => wishlist.remove(product)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: black,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 35,
                backgroundColor: gold,
                child: Icon(Icons.person, size: 42, color: black),
              ),
              const SizedBox(height: 10),
              Text(
                loggedIn ? userName : 'Welcome to Your Choices',
                style: const TextStyle(
                  color: gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                loggedIn ? userPhone : 'Sign in to your account',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: black,
                ),
                onPressed: showLogin,
                child: Text(loggedIn ? 'Edit Profile / Login' : 'Login / Register'),
              ),
              if (loggedIn)
                TextButton(
                  onPressed: () => setState(() => loggedIn = false),
                  child: const Text('Logout',
                      style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        profileTile(Icons.shopping_bag_outlined, 'My Orders', () {
          showOrders();
        }),
        profileTile(Icons.location_on_outlined, 'My Addresses', showAddresses),
        profileTile(Icons.favorite_border, 'My Wishlist',
            () => setState(() => tab = 2)),
        profileTile(Icons.notifications_outlined, 'Notifications', () {
          setState(() => notificationsEnabled = !notificationsEnabled);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(notificationsEnabled
                  ? 'Demo notifications enabled'
                  : 'Demo notifications disabled'),
            ),
          );
        }, trailing: notificationsEnabled ? 'ON' : 'OFF'),
        profileTile(Icons.support_agent, 'Customer Support', showSupport),
        profileTile(Icons.star_border, 'My Reviews', () {
          showInfo('My Reviews');
        }),
        profileTile(Icons.info_outline, 'About Your Choices',
            () => showInfo('About Us')),
      ],
    );
  }

  Widget profileTile(IconData icon, String title, VoidCallback action,
      {String? trailing}) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: darkGold),
        title: Text(title),
        trailing: trailing != null
            ? Text(trailing)
            : const Icon(Icons.chevron_right),
        onTap: action,
      ),
    );
  }

  void showOrders() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('My Orders'),
        content: SizedBox(
          width: double.maxFinite,
          child: orders.isEmpty
              ? const Text('You have no demo orders yet.')
              : ListView(
                  shrinkWrap: true,
                  children: orders
                      .map((order) => Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(order),
                            ),
                          ))
                      .toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void showSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Customer Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.chat, color: Colors.green),
              title: Text('WhatsApp Support'),
              subtitle: Text('WhatsApp API connection required'),
            ),
            ListTile(
              leading: Icon(Icons.email, color: gold),
              title: Text('Email Support'),
              subtitle: Text('Email support connection required'),
            ),
            ListTile(
              leading: Icon(Icons.help_outline),
              title: Text('Help Center'),
              subtitle: Text('Coming with website integration'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      cartPage(),
      wishlistPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'YOUR CHOICES',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () => setState(() => tab = 2),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'Cart',
            onPressed: () => setState(() => tab = 1),
            icon: Stack(
              children: [
                const Icon(Icons.shopping_bag_outlined),
                if (cart.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: CircleAvatar(
                      radius: 7,
                      backgroundColor: Colors.red,
                      child: Text(
                        '${cart.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => setState(() => tab = 3),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: tab,
            children: pages,
          ),
          if (showSocial)
            Positioned(
              right: 10,
              bottom: 18,
              child: Draggable(
                feedback: socialButtons(),
                childWhenDragging: const SizedBox.shrink(),
                child: socialButtons(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: black,
        indicatorColor: gold.withAlpha(55),
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: gold),
            selectedIcon: Icon(Icons.home, color: gold),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined, color: gold),
            selectedIcon: Icon(Icons.shopping_cart, color: gold),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border, color: gold),
            selectedIcon: Icon(Icons.favorite, color: gold),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: gold),
            selectedIcon: Icon(Icons.person, color: gold),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget socialButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        floatingSocial(Icons.facebook, Colors.blue),
        const SizedBox(height: 8),
        floatingSocial(Icons.chat, Colors.green),
        const SizedBox(height: 8),
        floatingSocial(Icons.email, darkGold),
      ],
    );
  }

  Widget floatingSocial(IconData icon, Color color) {
    return CircleAvatar(
      radius: 23,
      backgroundColor: color,
      child: IconButton(
        onPressed: () => showSupport(),
        icon: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: black,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final Function(String) onAdd;
  final VoidCallback onWishlist;
  final VoidCallback onReview;
  final bool isWishlisted;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onWishlist,
    required this.onReview,
    required this.isWishlisted,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  String selectedVariation = '';
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    if (widget.product.variations.isNotEmpty) {
      selectedVariation = widget.product.variations.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final related = demoProducts
        .where((p) =>
            p.category == widget.product.category &&
            p.name != widget.product.name)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            onPressed: widget.onWishlist,
            icon: Icon(
              widget.isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: const Color(0xFFF1EEE5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                widget.product.image,
                style: const TextStyle(fontSize: 110),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            widget.product.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            '৳${widget.product.price.toStringAsFixed(0)}',
            style: const TextStyle(
              color: darkGold,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '৳${widget.product.oldPrice.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(height: 10),
          Text('Category: ${widget.product.category}'),
          Text('Stock: ${widget.product.stock > 0 ? 'In Stock' : 'Out of Stock'}'),
          if (widget.product.variations.isNotEmpty) ...[
            const SizedBox(height: 15),
            const Text(
              'Choose Variation',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 8,
              children: widget.product.variations.map((variation) {
                return ChoiceChip(
                  label: Text(variation),
                  selected: selectedVariation == variation,
                  selectedColor: gold,
                  onSelected: (_) =>
                      setState(() => selectedVariation = variation),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 15),
          Row(
            children: [
              const Text('Quantity: '),
              IconButton(
                onPressed: () {
                  if (quantity > 1) setState(() => quantity--);
                },
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$quantity'),
              IconButton(
                onPressed: () => setState(() => quantity++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: black,
                    foregroundColor: gold,
                  ),
                  onPressed: widget.product.stock <= 0
                      ? null
                      : () {
                          for (int i = 0; i < quantity; i++) {
                            widget.onAdd(selectedVariation);
                          }
                        },
                  child: const Text('Add to Cart'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onReview,
                  child: const Text('Write Review'),
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          const SectionTitle(title: 'Product Description'),
          const SizedBox(height: 8),
          Text(
            widget.product.description,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
          const Divider(height: 30),
          const SectionTitle(title: 'Related Products'),
          const SizedBox(height: 10),
          if (related.isEmpty)
            const Text('More products coming soon.')
          else
            SizedBox(
              height: 180,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: related
                    .map(
                      (product) => SizedBox(
                        width: 145,
                        child: Card(
                          child: InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailsPage(
                                    product: product,
                                    onAdd: widget.onAdd,
                                    onWishlist: widget.onWishlist,
                                    onReview: widget.onReview,
                                    isWishlisted: false,
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      product.image,
                                      style: const TextStyle(fontSize: 55),
                                    ),
                                  ),
                                ),
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '৳${product.price.toStringAsFixed(0)}',
                                  style: const TextStyle(color: darkGold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
