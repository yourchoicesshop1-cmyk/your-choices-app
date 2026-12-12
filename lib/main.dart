
import 'package:flutter/material.dart';

void main() {
  runApp(const YourChoicesApp());
}

// ================= THEME =================

const Color gold = Color(0xFFD4AF37);
const Color black = Color(0xFF101010);
const Color darkGold = Color(0xFF8D7025);
const Color cream = Color(0xFFFFFDF5);

// ================= PRODUCT MODEL =================

class Product {
  final String name;
  final String description;
  final String category;
  final double price;
  final double oldPrice;
  final String image;
  final int stock;
  final double rating;
  final List<String> variations;

  const Product({
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.oldPrice,
    required this.image,
    required this.stock,
    this.rating = 4.8,
    this.variations = const [],
  });
}

const List<Product> products = [
  Product(
    name: 'Wireless Earbuds',
    category: 'Electronics',
    description: 'Premium wireless earbuds with clear sound and long battery life.',
    price: 1250,
    oldPrice: 1650,
    image: '🎧',
    stock: 25,
    variations: ['Black', 'White'],
  ),
  Product(
    name: 'Luxury Smart Watch',
    category: 'Watches',
    description: 'Elegant smartwatch with modern features and premium design.',
    price: 2200,
    oldPrice: 2800,
    image: '⌚',
    stock: 15,
    variations: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    name: 'Premium Sunglasses',
    category: 'Fashion',
    description: 'Stylish sunglasses with a premium modern frame.',
    price: 850,
    oldPrice: 1100,
    image: '🕶️',
    stock: 30,
  ),
  Product(
    name: 'Smart Phone',
    category: 'Electronics',
    description: 'A stylish smartphone for everyday use.',
    price: 18500,
    oldPrice: 21000,
    image: '📱',
    stock: 10,
  ),
  Product(
    name: 'Beauty Skin Care',
    category: 'Beauty',
    description: 'A premium skincare product for your daily beauty routine.',
    price: 950,
    oldPrice: 1250,
    image: '🧴',
    stock: 20,
  ),
  Product(
    name: 'Mobile Accessories',
    category: 'Accessories',
    description: 'Useful and stylish accessories for your smartphone.',
    price: 450,
    oldPrice: 600,
    image: '🔌',
    stock: 40,
  ),
  Product(
    name: 'Fashion Bag',
    category: 'Fashion',
    description: 'Elegant fashion bag with a premium finish.',
    price: 1750,
    oldPrice: 2200,
    image: '👜',
    stock: 12,
  ),
  Product(
    name: 'Home Decor',
    category: 'Home',
    description: 'Beautiful home decoration for a modern living space.',
    price: 1200,
    oldPrice: 1500,
    image: '🏠',
    stock: 18,
  ),
];

// ================= CART MODEL =================

class CartItem {
  final Product product;
  int quantity;
  String variation;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.variation = '',
  });
}

// ================= MAIN APP =================

class YourChoicesApp extends StatefulWidget {
  const YourChoicesApp({super.key});

  @override
  State<YourChoicesApp> createState() => _YourChoicesAppState();
}

class _YourChoicesAppState extends State<YourChoicesApp> {
  bool loggedIn = false;
  String customerName = '';
  String customerEmail = '';
  String customerPassword = '';

  final List<Product> wishlist = [];
  final List<CartItem> cart = [];
  final List<String> orders = [];

  void login(String email, String password) {
    setState(() {
      loggedIn = true;
      customerEmail = email;
    });
  }

  void logout() {
    setState(() {
      loggedIn = false;
      customerName = '';
    });
  }

  void addToCart(Product product, String variation, int quantity) {
    setState(() {
      final index = cart.indexWhere(
        (item) =>
            item.product.name == product.name &&
            item.variation == variation,
      );

      if (index >= 0) {
        cart[index].quantity += quantity;
      } else {
        cart.add(CartItem(
          product: product,
          variation: variation,
          quantity: quantity,
        ));
      }
    });
  }

  void toggleWishlist(Product product) {
    setState(() {
      if (wishlist.contains(product)) {
        wishlist.remove(product);
      } else {
        wishlist.add(product);
      }
    });
  }

  void removeCartItem(CartItem item) {
    setState(() {
      cart.remove(item);
    });
  }

  double get subtotal {
    return cart.fold(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
  }

  void placeOrder(String area, double deliveryCharge) {
    setState(() {
      orders.add(
        'Order #${orders.length + 1001} | $area | ৳${(subtotal + deliveryCharge).toStringAsFixed(0)}',
      );
      cart.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Your Choices',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: gold,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: loggedIn
          ? MainScreen(
              customerName: customerName,
              wishlist: wishlist,
              cart: cart,
              orders: orders,
              subtotal: subtotal,
              onLogout: logout,
              onAddToCart: addToCart,
              onWishlist: toggleWishlist,
              onRemoveCart: removeCartItem,
              onPlaceOrder: placeOrder,
            )
          : LoginScreen(
              onLogin: login,
              onRegister: (name, email, password) {
                setState(() {
                  customerName = name;
                  customerEmail = email;
                  customerPassword = password;
                });
              },
            ),
    );
  }
}

// ================= LOGIN SCREEN =================

class LoginScreen extends StatefulWidget {
  final Function(String, String) onLogin;
  final Function(String, String, String) onRegister;

  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(Icons.shopping_bag, color: gold, size: 75),
                const SizedBox(height: 15),
                const Text(
                  'YOUR CHOICES',
                  style: TextStyle(
                    color: gold,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const Text(
                  'Premium Shopping Experience',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 40),
                const Text(
                  'Welcome Back',
                  style: TextStyle(
                    color: gold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _field(emailController, 'Email Address or Phone'),
                const SizedBox(height: 15),
                _field(
                  passwordController,
                  'Password',
                  obscure: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => showMessage(
                      'Password recovery API পরে যুক্ত করতে হবে।',
                    ),
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: gold),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: black,
                    ),
                    onPressed: () {
                      final email = emailController.text.trim();
                      final password = passwordController.text;

                      if (email.isEmpty || password.isEmpty) {
                        showMessage('Email এবং Password লিখুন।');
                        return;
                      }

                      widget.onLogin(email, password);
                    },
                    child: const Text(
                      'LOGIN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'New Customer?',
                  style: TextStyle(color: Colors.white70),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegisterScreen(
                          onRegister: widget.onRegister,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'CREATE NEW ACCOUNT',
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Google / Facebook Login will be connected through API.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF242424),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: gold),
        ),
      ),
    );
  }
}

// ================= REGISTRATION SCREEN =================

class RegisterScreen extends StatefulWidget {
  final Function(String, String, String) onRegister;

  const RegisterScreen({super.key, required this.onRegister});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final otpController = TextEditingController();

  bool otpSent = false;
  bool verified = false;

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(title: const Text('CREATE ACCOUNT')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(Icons.person_add_alt_1, color: gold, size: 55),
            const SizedBox(height: 20),
            _field(nameController, 'Full Name'),
            _field(phoneController, 'Phone Number'),
            _field(emailController, 'Email Address'),
            _field(passwordController, 'Password', obscure: true),
            _field(confirmController, 'Confirm Password', obscure: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: black,
                ),
                onPressed: () {
                  if (nameController.text.trim().isEmpty ||
                      phoneController.text.trim().isEmpty ||
                      emailController.text.trim().isEmpty ||
                      passwordController.text.isEmpty ||
                      confirmController.text.isEmpty) {
                    message('সব তথ্য পূরণ করুন।');
                    return;
                  }

                  if (passwordController.text != confirmController.text) {
                    message('দুটি Password মিলছে না।');
                    return;
                  }

                  setState(() {
                    otpSent = true;
                  });

                  message('Demo OTP পাঠানো হয়েছে: 123456');
                },
                child: Text(otpSent ? 'RESEND DEMO OTP' : 'SEND OTP'),
              ),
            ),
            if (otpSent) ...[
              const SizedBox(height: 15),
              _field(otpController, 'Enter OTP'),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: gold,
                  side: const BorderSide(color: gold),
                ),
                onPressed: () {
                  if (otpController.text.trim() == '123456') {
                    setState(() {
                      verified = true;
                    });
                    message('OTP Verified Successfully!');
                  } else {
                    message('ভুল OTP। আবার চেষ্টা করুন।');
                  }
                },
                child: const Text('VERIFY OTP'),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: black,
                ),
                onPressed: () {
                  if (!verified) {
                    message('আগে OTP Verify করুন।');
                    return;
                  }

                  widget.onRegister(
                    nameController.text.trim(),
                    emailController.text.trim(),
                    passwordController.text,
                  );

                  Navigator.pop(context);
                  message('Registration complete. এখন Login করুন।');
                },
                child: const Text(
                  'CREATE ACCOUNT',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (verified)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'OTP Verified',
                  style: TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: const Color(0xFF242424),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

// ================= MAIN SCREEN =================

class MainScreen extends StatefulWidget {
  final String customerName;
  final List<Product> wishlist;
  final List<CartItem> cart;
  final List<String> orders;
  final double subtotal;

  final VoidCallback onLogout;
  final Function(Product, String, int) onAddToCart;
  final Function(Product) onWishlist;
  final Function(CartItem) onRemoveCart;
  final Function(String, double) onPlaceOrder;

  const MainScreen({
    super.key,
    required this.customerName,
    required this.wishlist,
    required this.cart,
    required this.orders,
    required this.subtotal,
    required this.onLogout,
    required this.onAddToCart,
    required this.onWishlist,
    required this.onRemoveCart,
    required this.onPlaceOrder,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  int sliderIndex = 0;

  String selectedCategory = 'All';
  String searchText = '';

  final searchController = TextEditingController();

  final categories = [
    'All',
    'Electronics',
    'Fashion',
    'Watches',
    'Beauty',
    'Accessories',
    'Home',
  ];

  List<Product> get filteredProducts {
    return products.where((product) {
      final categoryMatch = selectedCategory == 'All' ||
          product.category == selectedCategory;

      final searchMatch = product.name
              .toLowerCase()
              .contains(searchText.toLowerCase()) ||
          product.category.toLowerCase().contains(searchText.toLowerCase());

      return categoryMatch && searchMatch;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
            color: gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => setState(() => selectedTab = 2),
          ),
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                tooltip: 'Cart',
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => setState(() => selectedTab = 1),
              ),
              if (widget.cart.isNotEmpty)
                CircleAvatar(
                  radius: 9,
                  backgroundColor: gold,
                  child: Text(
                    '${widget.cart.length}',
                    style: const TextStyle(
                      color: black,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => setState(() => selectedTab = 3),
          ),
        ],
      ),
      body: pages[selectedTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: gold,
        unselectedItemColor: Colors.grey,
        backgroundColor: black,
        onTap: (index) => setState(() => selectedTab = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Wishlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ================= HOME =================

  Widget homePage() {
    final banners = [
      ('✨', 'LUXURY COLLECTION', 'Discover Something Special'),
      ('📱', 'SMART ACCESSORIES', 'Upgrade Your Lifestyle'),
      ('💄', 'BEAUTY & FASHION', 'Style Meets Elegance'),
    ];

    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        GestureDetector(
          onHorizontalDragEnd: (_) {
            setState(() {
              sliderIndex = (sliderIndex + 1) % banners.length;
            });
          },
          child: Container(
            height: 165,
            decoration: BoxDecoration(
              color: black,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold, width: 1.2),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    banners[sliderIndex].$1,
                    style: const TextStyle(fontSize: 35),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    banners[sliderIndex].$2,
                    style: const TextStyle(
                      color: gold,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    banners[sliderIndex].$3,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      banners.length,
                      (index) => GestureDetector(
                        onTap: () => setState(() => sliderIndex = index),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: sliderIndex == index ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: sliderIndex == index ? gold : Colors.white54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: searchController,
          onChanged: (value) => setState(() => searchText = value),
          decoration: InputDecoration(
            hintText: 'Search products...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Categories',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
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
                  onSelected: (_) {
                    setState(() => selectedCategory = category);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Featured Products',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product = filteredProducts[index];

            return productCard(product);
          },
        ),
        const SizedBox(height: 25),
        const Center(
          child: Text(
            'YOUR CHOICES • SHOP WITH CONFIDENCE',
            style: TextStyle(color: darkGold, fontSize: 11),
          ),
        ),
      ],
    );
  }

  // ================= PRODUCT CARD =================

  Widget productCard(Product product) {
    final isLiked = widget.wishlist.contains(product);

    return GestureDetector(
      onTap: () => openProduct(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gold.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      product.image,
                      style: const TextStyle(fontSize: 65),
                    ),
                  ),
                  Positioned(
                    right: 5,
                    top: 5,
                    child: IconButton(
                      onPressed: () {
                        widget.onWishlist(product);
                        setState(() {});
                      },
                      icon: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? Colors.red : black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: darkGold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '৳${product.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: black,
                        foregroundColor: gold,
                      ),
                      onPressed: () {
                        widget.onAddToCart(product, '', 1);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to Cart')),
                        );
                      },
                      child: const Text('ADD TO CART'),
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

  // ================= PRODUCT DETAILS =================

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          wishlist: widget.wishlist,
          onWishlist: widget.onWishlist,
          onAddToCart: widget.onAddToCart,
          onOpenProduct: openProduct,
        ),
      ),
    ).then((_) => setState(() {}));
  }

  // ================= CART =================

  Widget cartPage() {
    if (widget.cart.isEmpty) {
      return const Center(
        child: Text(
          'Your Cart is Empty',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: widget.cart.length,
            itemBuilder: (context, index) {
              final item = widget.cart[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Text(
                    item.product.image,
                    style: const TextStyle(fontSize: 35),
                  ),
                  title: Text(item.product.name),
                  subtitle: Text(
                    '৳${item.product.price.toStringAsFixed(0)} × ${item.quantity}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      widget.onRemoveCart(item);
                      setState(() {});
                    },
                  ),
                  onTap: () {
                    setState(() {
                      item.quantity++;
                    });
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text(
                'Subtotal: ৳${widget.subtotal.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: black,
                    foregroundColor: gold,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: checkout,
                  child: const Text('PROCEED TO CHECKOUT'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= CHECKOUT =================

  void checkout() {
    String? selectedArea;
    double deliveryCharge = 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            final total = widget.subtotal + deliveryCharge;

            return AlertDialog(
              title: const Text('Checkout'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Select Delivery Area',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Inside Dhaka'),
                      subtitle: const Text('Delivery Charge: ৳80'),
                      value: 'Inside Dhaka',
                      groupValue: selectedArea,
                      onChanged: (value) {
                        updateDialog(() {
                          selectedArea = value;
                          deliveryCharge = 80;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Outside Dhaka'),
                      subtitle: const Text('Delivery Charge: ৳120'),
                      value: 'Outside Dhaka',
                      groupValue: selectedArea,
                      onChanged: (value) {
                        updateDialog(() {
                          selectedArea = value;
                          deliveryCharge = 120;
                        });
                      },
                    ),
                    const Divider(),
                    Text(
                      'Subtotal: ৳${widget.subtotal.toStringAsFixed(0)}',
                    ),
                    Text(
                      'Delivery: ৳${deliveryCharge.toStringAsFixed(0)}',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total: ৳${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: darkGold,
                      ),
                    ),
                    if (selectedArea == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'অর্ডার করতে Delivery Area নির্বাচন করুন।',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: black,
                    foregroundColor: gold,
                  ),
                  onPressed: selectedArea == null
                      ? null
                      : () {
                          widget.onPlaceOrder(
                            selectedArea!,
                            deliveryCharge,
                          );

                          Navigator.pop(dialogContext);

                          setState(() {});

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Demo Order Placed Successfully!'),
                            ),
                          );
                        },
                  child: const Text('PLACE ORDER'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ================= WISHLIST =================

  Widget wishlistPage() {
    if (widget.wishlist.isEmpty) {
      return const Center(child: Text('Your Wishlist is Empty'));
    }

    return ListView(
      children: widget.wishlist.map((product) {
        return ListTile(
          leading: Text(product.image, style: const TextStyle(fontSize: 35)),
          title: Text(product.name),
          subtitle: Text('৳${product.price.toStringAsFixed(0)}'),
          trailing: IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              widget.onWishlist(product);
              setState(() {});
            },
          ),
          onTap: () => openProduct(product),
        );
      }).toList(),
    );
  }

  // ================= PROFILE =================

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const CircleAvatar(
          radius: 42,
          backgroundColor: black,
          child: Icon(Icons.person, size: 45, color: gold),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            widget.customerName.isEmpty
                ? 'My Account'
                : widget.customerName,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        profileOption(Icons.shopping_bag_outlined, 'My Orders', () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('My Orders'),
              content: SizedBox(
                width: double.maxFinite,
                child: widget.orders.isEmpty
                    ? const Text('No orders yet.')
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.orders.map((order) {
                          return ListTile(
                            title: Text(order),
                            subtitle: const Text('Demo order'),
                          );
                        }).toList(),
                      ),
              ),
            ),
          );
        }),
        profileOption(Icons.location_on_outlined, 'My Addresses', () {
          showMessage('Address management API পরে যুক্ত হবে।');
        }),
        profileOption(Icons.favorite_border, 'Wishlist', () {
          setState(() => selectedTab = 2);
        }),
        profileOption(Icons.notifications_outlined, 'Notifications', () {
          showMessage('Notification system পরে যুক্ত হবে।');
        }),
        profileOption(Icons.support_agent, 'Customer Support', () {
          showMessage('Customer support');
        }),
        profileOption(Icons.logout, 'Logout', widget.onLogout),
      ],
    );
  }

  Widget profileOption(
    IconData icon,
    String title,
    VoidCallback action,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: darkGold),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 15),
        onTap: action,
      ),
    );
  }

  void showMessage(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }
}

// ================= PRODUCT DETAILS PAGE =================

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final List<Product> wishlist;
  final Function(Product) onWishlist;
  final Function(Product, String, int) onAddToCart;
  final Function(Product) onOpenProduct;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.wishlist,
    required this.onWishlist,
    required this.onAddToCart,
    required this.onOpenProduct,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;
  String selectedVariation = '';

  @override
  void initState() {
    super.initState();

    if (widget.product.variations.isNotEmpty) {
      selectedVariation = widget.product.variations.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final liked = widget.wishlist.contains(product);

    final related = products
        .where((item) =>
            item.category == product.category &&
            item.name != product.name)
        .toList();

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text('PRODUCT DETAILS'),
        actions: [
          IconButton(
            icon: Icon(
              liked ? Icons.favorite : Icons.favorite_border,
              color: liked ? Colors.red : gold,
            ),
            onPressed: () {
              widget.onWishlist(product);
              setState(() {});
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Main product image placeholder
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold),
            ),
            child: Center(
              child: Text(
                product.image,
                style: const TextStyle(fontSize: 115),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Gallery thumbnail placeholders
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              4,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: gold.withOpacity(0.7)),
                ),
                child: Center(
                  child: Text(
                    product.image,
                    style: const TextStyle(fontSize: 25),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Product name
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Price and compact stock status
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '৳${product.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: darkGold,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '৳${product.oldPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: product.stock > 0
                      ? Colors.green.withOpacity(0.12)
                      : Colors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  product.stock > 0 ? 'In Stock' : 'Out of Stock',
                  style: TextStyle(
                    fontSize: 11,
                    color: product.stock > 0 ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.star, color: gold, size: 19),
              Text(' ${product.rating}'),
              const SizedBox(width: 15),
              const Text(
                'Delivery Time: 2–5 Days',
                style: TextStyle(color: darkGold),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Variations
          if (product.variations.isNotEmpty) ...[
            const Text(
              'Select Variation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: product.variations.map((variation) {
                return ChoiceChip(
                  label: Text(variation),
                  selected: selectedVariation == variation,
                  selectedColor: gold,
                  onSelected: (_) {
                    setState(() => selectedVariation = variation);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 15),
          ],

          // Quantity
          Row(
            children: [
              const Text(
                'Quantity',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  if (quantity > 1) {
                    setState(() => quantity--);
                  }
                },
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$quantity',
                style: const TextStyle(fontSize: 18),
              ),
              IconButton(
                onPressed: () {
                  if (quantity < product.stock) {
                    setState(() => quantity++);
                  }
                },
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: black,
                    foregroundColor: gold,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: product.stock <= 0
                      ? null
                      : () {
                          widget.onAddToCart(
                            product,
                            selectedVariation,
                            quantity,
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to Cart')),
                          );
                        },
                  child: const Text('ADD TO CART'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: product.stock <= 0
                      ? null
                      : () {
                          widget.onAddToCart(
                            product,
                            selectedVariation,
                            quantity,
                          );
                          Navigator.pop(context);
                        },
                  child: const Text('BUY NOW'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Description directly after product details
          const Text(
            'Product Description',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),

          const SizedBox(height: 25),

          // Related products
          if (related.isNotEmpty) ...[
            const Text(
              'Related Products',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 145,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: related.map((item) {
                  return GestureDetector(
                    onTap: () => widget.onOpenProduct(item),
                    child: Container(
                      width: 125,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: gold.withOpacity(0.5)),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.image,
                            style: const TextStyle(fontSize: 45),
                          ),
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '৳${item.price.toStringAsFixed(0)}',
                            style: const TextStyle(color: darkGold),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
