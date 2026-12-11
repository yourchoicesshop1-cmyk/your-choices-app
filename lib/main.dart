
import 'package:flutter/material.dart';

void main() => runApp(const YourChoicesApp());

const gold = Color(0xFFD4AF37);
const black = Color(0xFF101010);
const cream = Color(0xFFFFFDF5);

class Product {
  final String name, category, description;
  final double price, oldPrice;
  final IconData icon;
  final List<String> sizes, colors;

  const Product({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.icon,
    this.sizes = const ['Standard'],
    this.colors = const ['Black', 'White'],
  });

  int get discount => oldPrice > price
      ? ((oldPrice - price) / oldPrice * 100).round()
      : 0;
}

class CartItem {
  final Product product;
  final String size, color;
  int quantity;

  CartItem({
    required this.product,
    required this.size,
    required this.color,
    this.quantity = 1,
  });

  String get id => '${product.name}_$size\_$color';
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
        colorScheme: ColorScheme.fromSeed(seedColor: gold),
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
  int selectedIndex = 0;
  String selectedCategory = 'All';
  String searchQuery = '';

  final TextEditingController searchController = TextEditingController();

  final Map<String, CartItem> cart = {};

  final List<String> categories = [
    'All',
    'Electronics',
    'Fashion',
    'Cosmetics',
    'Watches',
    'Accessories',
    'Home & Living',
  ];

  final List<Product> products = const [
    Product(
      name: 'Wireless Earbuds',
      category: 'Electronics',
      price: 1250,
      oldPrice: 1600,
      icon: Icons.headphones,
      description: 'Enjoy clear sound and comfortable listening with wireless earbuds.',
    ),
    Product(
      name: 'Smart Watch',
      category: 'Watches',
      price: 1850,
      oldPrice: 2500,
      icon: Icons.watch,
      description: 'A stylish smart watch for your everyday lifestyle.',
      colors: ['Black', 'Gold', 'Silver'],
    ),
    Product(
      name: 'Premium Sunglasses',
      category: 'Fashion',
      price: 950,
      oldPrice: 1200,
      icon: Icons.visibility,
      description: 'Complete your look with premium stylish sunglasses.',
    ),
    Product(
      name: 'Smart Phone',
      category: 'Electronics',
      price: 12500,
      oldPrice: 14000,
      icon: Icons.smartphone,
      description: 'Explore modern technology with this smartphone.',
      colors: ['Black', 'Blue', 'White'],
    ),
    Product(
      name: 'Beauty Skin Care',
      category: 'Cosmetics',
      price: 1450,
      oldPrice: 1800,
      icon: Icons.spa,
      description: 'A beauty and skincare collection for your daily care.',
    ),
    Product(
      name: 'Mobile Accessories',
      category: 'Accessories',
      price: 650,
      oldPrice: 850,
      icon: Icons.cable,
      description: 'Useful mobile accessories for everyday smartphone needs.',
    ),
    Product(
      name: 'Fashion Bag',
      category: 'Fashion',
      price: 2200,
      oldPrice: 2800,
      icon: Icons.shopping_bag,
      description: 'A fashionable bag for everyday use.',
      sizes: ['Small', 'Medium', 'Large'],
      colors: ['Black', 'Brown', 'Pink'],
    ),
    Product(
      name: 'Home Decor',
      category: 'Home & Living',
      price: 1800,
      oldPrice: 2200,
      icon: Icons.chair,
      description: 'Beautiful home decor for your living space.',
    ),
  ];

  int get cartCount =>
      cart.values.fold(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      cart.values.fold(0, (sum, item) => sum + item.total);

  List<Product> get filteredProducts {
    return products.where((p) {
      final categoryMatch =
          selectedCategory == 'All' || p.category == selectedCategory;
      final searchMatch =
          p.name.toLowerCase().contains(searchQuery.toLowerCase());
      return categoryMatch && searchMatch;
    }).toList();
  }

  void addToCart(Product product, String size, String color) {
    final item = CartItem(
      product: product,
      size: size,
      color: color,
    );

    setState(() {
      if (cart.containsKey(item.id)) {
        cart[item.id]!.quantity++;
      } else {
        cart[item.id] = item;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
        backgroundColor: black,
      ),
    );
  }

  void updateQuantity(CartItem item, int amount) {
    setState(() {
      item.quantity += amount;
      if (item.quantity <= 0) {
        cart.remove(item.id);
      }
    });
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          product: product,
          onAdd: (size, color) => addToCart(product, size, color),
        ),
      ),
    );
  }

  void checkout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          total: cartTotal,
          onOrderPlaced: () {
            setState(() => cart.clear());
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: Colors.white,
        title: const Text(
          'Your Choices',
          style: TextStyle(
            color: gold,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () => setState(() => selectedIndex = 2),
                icon: const Icon(Icons.shopping_cart_outlined, size: 28),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 4,
                  top: 3,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: gold,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          homePage(),
          categoriesPage(),
          cartPage(),
          accountPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (i) => setState(() => selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: cream,
        selectedItemColor: gold,
        unselectedItemColor: Colors.black54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }

  Widget homePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),
          const SizedBox(height: 18),
          cartSummary(),
          const SizedBox(height: 22),
          welcomeBanner(),
          const SizedBox(height: 25),
          sectionTitle('Categories'),
          const SizedBox(height: 12),
          SizedBox(
            height: 115,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                categoryCard('Electronics', Icons.devices),
                categoryCard('Fashion', Icons.checkroom),
                categoryCard('Cosmetics', Icons.spa),
                categoryCard('Watches', Icons.watch),
                categoryCard('Accessories', Icons.headphones),
                categoryCard('Home & Living', Icons.chair),
              ],
            ),
          ),
          const SizedBox(height: 25),
          sectionTitle(
            searchQuery.isEmpty ? 'Featured Products' : 'Search Results',
          ),
          const SizedBox(height: 14),
          if (filteredProducts.isEmpty)
            const Center(child: Text('No products found'))
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredProducts.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.64,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) => productCard(filteredProducts[i]),
            ),
        ],
      ),
    );
  }

  Widget searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: gold),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (v) => setState(() {
          searchQuery = v;
          selectedCategory = 'All';
        }),
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: gold),
          hintText: 'Search products...',
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, color: gold),
            onPressed: () {
              searchController.clear();
              setState(() => searchQuery = '');
            },
          ),
        ),
      ),
    );
  }

  Widget cartSummary() {
    return InkWell(
      onTap: () => setState(() => selectedIndex = 2),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: gold),
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_cart, color: gold, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$cartCount items in your cart',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            Text(
              '৳${cartTotal.toStringAsFixed(0)}',
              style: const TextStyle(
                color: gold,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget welcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [black, Color(0xFF352B18)],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CHOICES',
            style: TextStyle(
              color: gold,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'Discover Quality Products',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Explore your favourite collections at affordable prices.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget categoryCard(String name, IconData icon) {
    final active = selectedCategory == name;

    return GestureDetector(
      onTap: () => setState(() {
        selectedCategory = active ? 'All' : name;
        searchQuery = '';
        searchController.clear();
      }),
      child: Container(
        width: 105,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: active ? black : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: active ? gold : Colors.transparent),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: gold, size: 32),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: active ? Colors.white : black,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget productCard(Product p) {
    return InkWell(
      onTap: () => openProduct(p),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: Icon(p.icon, size: 68, color: gold),
                  ),
                  if (p.discount > 0)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: black,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          '-${p.discount}%',
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                p.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Row(
                children: [
                  Text(
                    '৳${p.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (p.oldPrice > p.price)
                    Text(
                      '৳${p.oldPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: black,
                    foregroundColor: gold,
                  ),
                  onPressed: () => addToCart(p, p.sizes.first, p.colors.first),
                  child: const Text('Add to Cart'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categoriesPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        sectionTitle('All Categories'),
        const SizedBox(height: 12),
        ...categories.where((c) => c != 'All').map(
          (c) => Card(
            child: ListTile(
              leading: const Icon(Icons.category, color: gold),
              title: Text(c),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                setState(() {
                  selectedCategory = c;
                  searchQuery = '';
                  searchController.clear();
                  selectedIndex = 0;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget cartPage() {
    if (cart.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 75, color: gold),
            SizedBox(height: 12),
            Text(
              'Your cart is empty',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              sectionTitle('My Cart'),
              const SizedBox(height: 12),
              ...cart.values.map((item) => cartCard(item)),
            ],
          ),
        ),
        Container(
          color: black,
          padding: const EdgeInsets.all(18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Amount', style: TextStyle(color: gold)),
                  Text(
                    '৳${cartTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: black,
                ),
                onPressed: checkout,
                child: const Text('Checkout'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget cartCard(CartItem item) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Icon(item.product.icon, color: gold, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Size: ${item.size} | Color: ${item.color}'),
                  Text(
                    '৳${item.total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => cart.remove(item.id)),
                    child: const Text(
                      'Remove',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => updateQuantity(item, -1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(
              '${item.quantity}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: () => updateQuantity(item, 1),
              icon: const Icon(Icons.add_circle_outline, color: gold),
            ),
          ],
        ),
      ),
    );
  }

  Widget accountPage() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: gold,
            child: Icon(Icons.person, size: 50, color: black),
          ),
          SizedBox(height: 15),
          Text(
            'Welcome to Your Choices',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('Your account information will appear here.'),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: black,
        fontSize: 21,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// PRODUCT DETAILS SCREEN

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final Function(String, String) onAdd;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String selectedSize = '';
  String selectedColor = '';
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    selectedSize = widget.product.sizes.first;
    selectedColor = widget.product.colors.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: Colors.white,
        title: const Text(
          'Product Details',
          style: TextStyle(color: gold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(p.icon, size: 120, color: gold),
            ),
            const SizedBox(height: 20),
            Text(
              p.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '৳${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 10),
                if (p.oldPrice > p.price)
                  Text(
                    '৳${p.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                const SizedBox(width: 10),
                if (p.discount > 0)
                  Text(
                    '${p.discount}% OFF',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(p.description),
            const SizedBox(height: 22),
            const Text(
              'Select Size',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 9,
              children: p.sizes.map((size) {
                return ChoiceChip(
                  label: Text(size),
                  selected: selectedSize == size,
                  selectedColor: gold,
                  onSelected: (_) => setState(() => selectedSize = size),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Select Color',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 9,
              children: p.colors.map((color) {
                return ChoiceChip(
                  label: Text(color),
                  selected: selectedColor == color,
                  selectedColor: gold,
                  onSelected: (_) => setState(() => selectedColor = color),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            const Text(
              'Quantity',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (quantity > 1) setState(() => quantity--);
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(fontSize: 18),
                ),
                IconButton(
                  onPressed: () => setState(() => quantity++),
                  icon: const Icon(Icons.add_circle_outline, color: gold),
                ),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: black,
                  foregroundColor: gold,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  for (int i = 0; i < quantity; i++) {
                    widget.onAdd(selectedSize, selectedColor);
                  }
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.shopping_cart),
                label: const Text('ADD TO CART'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CHECKOUT SCREEN

class CheckoutScreen extends StatefulWidget {
  final double total;
  final VoidCallback onOrderPlaced;

  const CheckoutScreen({
    super.key,
    required this.total,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = 'Cash on Delivery';
  bool submitting = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void placeOrder() {
    if (!formKey.currentState!.validate()) return;

    setState(() => submitting = true);

    widget.onOrderPlaced();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Order Submitted'),
        content: const Text(
          'Your demo order has been submitted successfully. Website connection is not active yet.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text(
              'OK',
              style: TextStyle(color: gold),
            ),
          ),
        ],
      ),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: Colors.white,
        title: const Text(
          'Checkout',
          style: TextStyle(color: gold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Information',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              inputField('Full Name', nameController),
              inputField(
                'Phone Number',
                phoneController,
                type: TextInputType.phone,
              ),
              inputField(
                'Delivery Address',
                addressController,
                lines: 3,
              ),
              const SizedBox(height: 10),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              RadioListTile<String>(
                value: 'Cash on Delivery',
                groupValue: paymentMethod,
                activeColor: gold,
                title: const Text('Cash on Delivery'),
                onChanged: (v) {
                  if (v != null) setState(() => paymentMethod = v);
                },
              ),
              RadioListTile<String>(
                value: 'Online Payment',
                groupValue: paymentMethod,
                activeColor: gold,
                title: const Text('Online Payment (Demo)'),
                onChanged: (v) {
                  if (v != null) setState(() => paymentMethod = v);
                },
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: black,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Order Total',
                      style: TextStyle(color: gold, fontSize: 17),
                    ),
                    Text(
                      '৳${widget.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: black,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: submitting ? null : placeOrder,
                  child: const Text(
                    'CONFIRM ORDER',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
