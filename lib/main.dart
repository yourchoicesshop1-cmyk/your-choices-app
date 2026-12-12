
import 'package:flutter/material.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

void main() {
  runApp(const YourChoicesApp());
}

// ================= MODELS =================

class Product {
  final int id;
  final String name, category, description, image;
  final double price, oldPrice, rating;
  final int stock;
  final List<String> variations;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.variations,
    this.rating = 4.8,
    this.stock = 20,
  });
}

class CartItem {
  final Product product;
  final String variation;
  int quantity;

  CartItem(this.product, this.variation, this.quantity);
}

class ShopOrder {
  final String id;
  final String date;
  final String address;
  final String status;
  final double total;
  final List<String> items;

  ShopOrder({
    required this.id,
    required this.date,
    required this.address,
    required this.status,
    required this.total,
    required this.items,
  });
}

const products = <Product>[
  Product(
    id: 1,
    name: 'Premium Smart Watch',
    category: 'Watches',
    image: '⌚',
    price: 1850,
    oldPrice: 2400,
    description: 'Premium smart watch with stylish design and useful features.',
    variations: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    id: 2,
    name: 'Wireless Bluetooth Earbuds',
    category: 'Electronics',
    image: '🎧',
    price: 1250,
    oldPrice: 1650,
    description: 'Comfortable wireless earbuds with clear sound.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 3,
    name: 'Luxury Handbag',
    category: 'Fashion',
    image: '👜',
    price: 2200,
    oldPrice: 2800,
    description: 'Elegant handbag for everyday and special occasions.',
    variations: ['Black', 'Brown', 'Cream'],
  ),
  Product(
    id: 4,
    name: 'Skin Care Beauty Set',
    category: 'Beauty',
    image: '🧴',
    price: 1550,
    oldPrice: 1900,
    description: 'A beautiful skincare set for your daily routine.',
    variations: ['Set A', 'Set B'],
  ),
  Product(
    id: 5,
    name: 'Fast Charging Adapter',
    category: 'Electronics',
    image: '🔌',
    price: 650,
    oldPrice: 850,
    description: 'Compact fast charging adapter.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 6,
    name: 'Classic Sunglasses',
    category: 'Fashion',
    image: '🕶️',
    price: 950,
    oldPrice: 1250,
    description: 'Classic sunglasses with a modern look.',
    variations: ['Black', 'Brown'],
  ),
  Product(
    id: 7,
    name: 'Wireless Headphones',
    category: 'Electronics',
    image: '🎧',
    price: 1750,
    oldPrice: 2200,
    description: 'Wireless headphones for music and calls.',
    variations: ['Black', 'Blue'],
  ),
  Product(
    id: 8,
    name: 'Elegant Ladies Watch',
    category: 'Watches',
    image: '⌚',
    price: 1450,
    oldPrice: 1850,
    description: 'Elegant watch with a premium appearance.',
    variations: ['Gold', 'Silver'],
  ),
];

// ================= DEMO ACCOUNTS =================

class DemoAccount {
  final String name, email, mobile, password;

  DemoAccount({
    required this.name,
    required this.email,
    required this.mobile,
    required this.password,
  });
}

class DemoAccounts {
  static final Map<String, DemoAccount> accounts = {};

  static bool exists(String email) =>
      accounts.containsKey(email.trim().toLowerCase());

  static void register(DemoAccount account) {
    accounts[account.email.trim().toLowerCase()] = account;
  }

  static DemoAccount? login(String email, String password) {
    final account = accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) return null;
    return account;
  }
}

// ================= COMMON UI =================

Widget appInput(
  TextEditingController controller,
  String label,
  IconData icon, {
  bool obscure = false,
  Widget? suffix,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: cream),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: lightGold),
        prefixIcon: Icon(icon, color: gold),
        suffixIcon: suffix,
        filled: true,
        fillColor: black,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: gold),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: gold.withOpacity(.45)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: lightGold, width: 1.5),
        ),
      ),
    ),
  );
}

Widget goldButton(
  String text,
  VoidCallback onPressed, {
  bool expanded = true,
  IconData? icon,
}) {
  final button = ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: gold,
      foregroundColor: black,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    ),
  );

  return expanded ? SizedBox(width: double.infinity, child: button) : button;
}

Widget sectionTitle(String title, {String? subtitle}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: gold,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
      ],
    ),
  );
}

Widget goldCard({required Widget child}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: gold.withOpacity(.5)),
    ),
    child: child,
  );
}

// ================= APP ROOT =================

class YourChoicesApp extends StatefulWidget {
  const YourChoicesApp({super.key});

  @override
  State<YourChoicesApp> createState() => _YourChoicesAppState();
}

class _YourChoicesAppState extends State<YourChoicesApp> {
  bool loggedIn = false;

  String customerName = '';
  String customerEmail = '';
  String phone = '';

  final List<CartItem> cart = [];
  final Set<int> wishlist = {};
  final List<ShopOrder> orders = [];
  final List<String> addresses = [];

  String defaultAddress = '';

  int get cartCount =>
      cart.fold(0, (sum, item) => sum + item.quantity);

  void addToCart(Product product, String variation, int qty) {
    if (qty < 1 || qty > product.stock) return;

    setState(() {
      final index = cart.indexWhere(
        (e) => e.product.id == product.id &&
            e.variation == variation,
      );

      if (index >= 0) {
        cart[index].quantity += qty;
        if (cart[index].quantity > product.stock) {
          cart[index].quantity = product.stock;
        }
      } else {
        cart.add(CartItem(product, variation, qty));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to Cart')),
    );
  }

  void changeQty(int index, int amount) {
    setState(() {
      cart[index].quantity += amount;
      if (cart[index].quantity <= 0) {
        cart.removeAt(index);
      } else if (cart[index].quantity >
          cart[index].product.stock) {
        cart[index].quantity = cart[index].product.stock;
      }
    });
  }

  void toggleWishlist(Product product) {
    setState(() {
      if (wishlist.contains(product.id)) {
        wishlist.remove(product.id);
      } else {
        wishlist.add(product.id);
      }
    });
  }

  void signIn(String name, String email, String mobile) {
    setState(() {
      loggedIn = true;
      customerName = name;
      customerEmail = email;
      phone = mobile;
    });
  }

  void signOut() {
    setState(() {
      loggedIn = false;
      customerName = '';
      customerEmail = '';
      phone = '';
    });
  }

  Future<bool> requestLogin() async {
    if (loggedIn) return true;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AuthPage(onSuccess: signIn),
      ),
    );

    return result == true && loggedIn;
  }

  void placeOrder({
    required List<CartItem> items,
    required String address,
    required double total,
  }) {
    setState(() {
      orders.insert(
        0,
        ShopOrder(
          id: 'YC${DateTime.now().millisecondsSinceEpoch}',
          date: DateTime.now().toString().substring(0, 16),
          address: address,
          status: 'Pending',
          total: total,
          items: items.map((e) =>
            '${e.product.name} (${e.variation}) × ${e.quantity}'
          ).toList(),
        ),
      );
    });
  }

  Future<void> buyNow(
    Product product,
    String variation,
    int qty,
  ) async {
    if (qty < 1 || qty > product.stock) return;

    await openCheckout(
      [CartItem(product, variation, qty)],
      fromCart: false,
    );
  }

  Future<void> openCheckout(
    List<CartItem> items, {
    bool fromCart = false,
  }) async {
    if (items.isEmpty) return;

    if (!loggedIn) {
      final ok = await requestLogin();
      if (!ok || !mounted) return;
    }

    if (!mounted) return;

    final checkoutItems = items
        .map((e) => CartItem(e.product, e.variation, e.quantity))
        .toList();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          items: checkoutItems,
          addresses: addresses,
          initialAddress: defaultAddress,
          onSaveAddress: (value) {
            setState(() {
              if (!addresses.contains(value)) {
                addresses.add(value);
              }
              defaultAddress = value;
            });
          },
          onPlaceOrder: (address, total) {
            placeOrder(
              items: checkoutItems,
              address: address,
              total: total,
            );

            if (fromCart) {
              setState(() => cart.clear());
            }
          },
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Your Choices',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: black,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: lightGold,
          surface: panel,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: gold,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: StorePage(
        loggedIn: loggedIn,
        customerName: customerName,
        cart: cart,
        cartCount: cartCount,
        wishlist: wishlist,
        orders: orders,
        onAdd: addToCart,
        onQty: changeQty,
        onWishlist: toggleWishlist,
        onLogin: requestLogin,
        onLogout: signOut,
        onBuyNow: buyNow,
        onCartCheckout: () {
          if (cart.isNotEmpty) {
            openCheckout(cart, fromCart: true);
          }
        },
      ),
    );
  }
}

// ================= LOGIN PAGE =================

class AuthPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;

  const AuthPage({super.key, required this.onSuccess});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> openRegistration() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterPage(onSuccess: widget.onSuccess),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  void login() {
    final e = email.text.trim().toLowerCase();
    final p = password.text;

    if (e.isEmpty || p.isEmpty) {
      message('Email এবং Password লিখুন।');
      return;
    }

    final account = DemoAccounts.login(e, p);

    if (account == null) {
      message('Account পাওয়া যায়নি অথবা Password ভুল।');
      return;
    }

    widget.onSuccess(
      account.name,
      account.email,
      account.mobile,
    );

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LOGIN')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: goldCard(
            child: Column(
              children: [
                const Icon(
                  Icons.workspace_premium,
                  color: gold,
                  size: 65,
                ),
                const SizedBox(height: 12),
                const Text(
                  'YOUR CHOICES',
                  style: TextStyle(
                    color: gold,
                    fontSize: 23,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                appInput(email, 'Email Address', Icons.email),
                appInput(
                  password,
                  'Password',
                  Icons.lock,
                  obscure: obscure,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => obscure = !obscure),
                    icon: Icon(
                      obscure ? Icons.visibility : Icons.visibility_off,
                      color: gold,
                    ),
                  ),
                ),
                goldButton('LOGIN', login),
                const SizedBox(height: 10),
                const Text("Don't have an account?"),
                TextButton(
                  onPressed: openRegistration,
                  child: const Text(
                    'CREATE A NEW ACCOUNT',
                    style: TextStyle(
                      color: lightGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Text(
                  'Demo mode: account data is temporary.',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= REGISTRATION PAGE =================

class RegisterPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;

  const RegisterPage({super.key, required this.onSuccess});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final mobile = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final otp = TextEditingController();

  bool otpStep = false;
  bool obscure = true;

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  void continueRegistration() {
    final fullName = name.text.trim();
    final userEmail = email.text.trim().toLowerCase();
    final userMobile = mobile.text.trim();

    if (fullName.isEmpty ||
        userEmail.isEmpty ||
        userMobile.isEmpty ||
        password.text.isEmpty ||
        confirmPassword.text.isEmpty) {
      message('সব তথ্য পূরণ করুন।');
      return;
    }

    if (!userEmail.contains('@') || !userEmail.contains('.')) {
      message('সঠিক Email লিখুন।');
      return;
    }

    if (userMobile.length < 7) {
      message('সঠিক Phone Number লিখুন।');
      return;
    }

    if (password.text.length < 6) {
      message('Password কমপক্ষে ৬ অক্ষরের হতে হবে।');
      return;
    }

    if (password.text != confirmPassword.text) {
      message('দুটি Password মিলছে না।');
      return;
    }

    if (DemoAccounts.exists(userEmail)) {
      message('এই Email দিয়ে আগে Account খোলা হয়েছে।');
      return;
    }

    setState(() => otpStep = true);
    message('Demo OTP: 123456');
  }

  void verifyOtp() {
    if (otp.text.trim() != '123456') {
      message('OTP ভুল। Demo OTP হলো 123456।');
      return;
    }

    final account = DemoAccount(
      name: name.text.trim(),
      email: email.text.trim().toLowerCase(),
      mobile: mobile.text.trim(),
      password: password.text,
    );

    if (DemoAccounts.exists(account.email)) {
      message('এই Email ইতিমধ্যে নিবন্ধিত।');
      return;
    }

    DemoAccounts.register(account);

    widget.onSuccess(
      account.name,
      account.email,
      account.mobile,
    );

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    mobile.dispose();
    password.dispose();
    confirmPassword.dispose();
    otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(otpStep ? 'OTP VERIFICATION' : 'CREATE ACCOUNT'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: goldCard(
            child: Column(
              children: [
                const Icon(
                  Icons.workspace_premium,
                  color: gold,
                  size: 60,
                ),
                const SizedBox(height: 12),
                const Text(
                  'YOUR CHOICES',
                  style: TextStyle(
                    color: gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                if (!otpStep) ...[
                  appInput(name, 'Full Name', Icons.person),
                  appInput(email, 'Email Address', Icons.email),
                  appInput(mobile, 'Phone Number', Icons.phone),
                  appInput(
                    password,
                    'Password',
                    Icons.lock,
                    obscure: obscure,
                  ),
                  appInput(
                    confirmPassword,
                    'Confirm Password',
                    Icons.lock_reset,
                    obscure: true,
                  ),
                  goldButton(
                    'CONTINUE TO OTP',
                    continueRegistration,
                  ),
                ] else ...[
                  const Text(
                    'Demo verification code: 123456',
                    style: TextStyle(color: lightGold),
                  ),
                  const SizedBox(height: 15),
                  appInput(otp, '6 Digit OTP', Icons.verified_user),
                  goldButton(
                    'VERIFY OTP & CREATE ACCOUNT',
                    verifyOtp,
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      otpStep = false;
                      otp.clear();
                    }),
                    child: const Text(
                      'GO BACK',
                      style: TextStyle(color: lightGold),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= STORE PAGE =================

class StorePage extends StatefulWidget {
  final bool loggedIn;
  final String customerName;
  final List<CartItem> cart;
  final int cartCount;
  final Set<int> wishlist;
  final List<ShopOrder> orders;

  final Function(Product, String, int) onAdd;
  final Function(int, int) onQty;
  final Function(Product) onWishlist;
  final Future<bool> Function() onLogin;
  final VoidCallback onLogout;
  final Function(Product, String, int) onBuyNow;
  final VoidCallback onCartCheckout;

  const StorePage({
    super.key,
    required this.loggedIn,
    required this.customerName,
    required this.cart,
    required this.cartCount,
    required this.wishlist,
    required this.orders,
    required this.onAdd,
    required this.onQty,
    required this.onWishlist,
    required this.onLogin,
    required this.onLogout,
    required this.onBuyNow,
    required this.onCartCheckout,
  });

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int selectedTab = 0;
  String selectedCategory = 'All';
  String search = '';

  final searchController = TextEditingController();

  final categories = [
    'All',
    'Electronics',
    'Fashion',
    'Watches',
    'Beauty',
  ];

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesCategory = selectedCategory == 'All' ||
          p.category == selectedCategory;
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase()) ||
          p.category.toLowerCase().contains(search.toLowerCase());
      return matchesCategory && matchesSearch;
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
      buildHome(),
      CartPage(
        cart: widget.cart,
        onQty: widget.onQty,
        onCheckout: widget.onCartCheckout,
      ),
      WishlistPage(
        wishlist: widget.wishlist,
        onWishlist: widget.onWishlist,
        onAdd: widget.onAdd,
        onBuyNow: widget.onBuyNow,
      ),
      ProfilePage(
        loggedIn: widget.loggedIn,
        customerName: widget.customerName,
        orders: widget.orders,
        onLogin: widget.onLogin,
        onLogout: widget.onLogout,
      ),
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
            onPressed: () => setState(() => selectedTab = 1),
            icon: Badge(
              label: Text('${widget.cartCount}'),
              isLabelVisible: widget.cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withOpacity(.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: gold),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart, color: gold),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: gold),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: gold),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Slider
          SizedBox(
            height: 160,
            child: PageView(
              children: [
                banner(
                  'DISCOVER LUXURY',
                  'Premium products for your lifestyle',
                  '✨',
                ),
                banner(
                  'NEW COLLECTION',
                  'Explore fashion and accessories',
                  '👜',
                ),
                banner(
                  'SMART TECHNOLOGY',
                  'Upgrade your everyday life',
                  '⌚',
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          TextField(
            controller: searchController,
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search, color: gold),
              suffixIcon: IconButton(
                onPressed: () {
                  searchController.clear();
                  setState(() => search = '');
                },
                icon: const Icon(Icons.close, color: gold),
              ),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          sectionTitle('Shop by Category'),

          SizedBox(
            height: 43,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  selectedColor: gold,
                  backgroundColor: panel,
                  labelStyle: TextStyle(
                    color: selected ? black : cream,
                  ),
                  onSelected: (_) {
                    setState(() => selectedCategory = category);
                  },
                );
              },
            ),
          ),

          sectionTitle('Featured Products'),

          if (filteredProducts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text('No products found.'),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredProducts.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .70,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = filteredProducts[index];

                return ProductCard(
                  product: product,
                  wished: widget.wishlist.contains(product.id),
                  onWishlist: () => widget.onWishlist(product),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsPage(
                        product: product,
                        wished: widget.wishlist.contains(product.id),
                        onWishlist: () => widget.onWishlist(product),
                        onAdd: widget.onAdd,
                        onBuyNow: widget.onBuyNow,
                        related: products
                            .where((p) =>
                                p.category == product.category &&
                                p.id != product.id)
                            .toList(),
                        wishlist: widget.wishlist,
                      ),
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),
          goldCard(
            child: const Column(
              children: [
                Text(
                  'YOUR CHOICES',
                  style: TextStyle(
                    color: gold,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Discover Quality Products at Affordable Price',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cream),
                ),
                SizedBox(height: 8),
                Text(
                  'Easy Ordering • Reliable Home Delivery',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: lightGold, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              '© Your Choices',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget banner(String title, String subtitle, String emoji) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF30240D), Color(0xFF090909)],
        ),
        border: Border.all(color: gold),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: gold,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(color: cream, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(emoji, style: const TextStyle(fontSize: 55)),
        ],
      ),
    );
  }
}

// ================= PRODUCT CARD =================

class ProductCard extends StatelessWidget {
  final Product product;
  final bool wished;
  final VoidCallback onWishlist;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.wished,
    required this.onWishlist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: gold.withOpacity(.4)),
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
                    top: 4,
                    right: 4,
                    child: IconButton(
                      onPressed: onWishlist,
                      icon: Icon(
                        wished ? Icons.favorite : Icons.favorite_border,
                        color: wished ? Colors.red : gold,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${(((product.oldPrice - product.price) / product.oldPrice) * 100).round()}% OFF',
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: cream,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.star, color: gold, size: 15),
                      Text(
                        ' ${product.rating}',
                        style: const TextStyle(color: cream, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= PRODUCT DETAILS =================

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final bool wished;
  final VoidCallback onWishlist;
  final Function(Product, String, int) onAdd;
  final Function(Product, String, int) onBuyNow;
  final List<Product> related;
  final Set<int> wishlist;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.wished,
    required this.onWishlist,
    required this.onAdd,
    required this.onBuyNow,
    required this.related,
    required this.wishlist,
  });

  @override
  State<ProductDetailsPage> createState() =>
      _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late String variation;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    variation = widget.product.variations.first;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PRODUCT DETAILS'),
        actions: [
          IconButton(
            onPressed: widget.onWishlist,
            icon: Icon(
              widget.wishlist.contains(p.id)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: widget.wishlist.contains(p.id)
                  ? Colors.red
                  : gold,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            goldCard(
              child: SizedBox(
                height: 230,
                width: double.infinity,
                child: Center(
                  child: Text(
                    p.image,
                    style: const TextStyle(fontSize: 120),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Text(
              p.name,
              style: const TextStyle(
                color: cream,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.star, color: gold),
                Text(
                  ' ${p.rating}  |  ${p.category}',
                  style: const TextStyle(color: cream),
                ),
              ],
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
                Text(
                  '৳${p.oldPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              'Select Variation',
              style: TextStyle(color: gold, fontWeight: FontWeight.bold),
            ),

            Wrap(
              spacing: 8,
              children: p.variations.map((v) {
                return ChoiceChip(
                  label: Text(v),
                  selected: variation == v,
                  selectedColor: gold,
                  backgroundColor: panel,
                  labelStyle: TextStyle(
                    color: variation == v ? black : cream,
                  ),
                  onSelected: (_) => setState(() => variation = v),
                );
              }).toList(),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                const Text(
                  'Quantity',
                  style: TextStyle(color: gold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: quantity > 1
                      ? () => setState(() => quantity--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline, color: gold),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    color: cream,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: quantity < p.stock
                      ? () => setState(() => quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline, color: gold),
                ),
              ],
            ),

            Text(
              'In Stock: ${p.stock}',
              style: const TextStyle(color: Colors.greenAccent),
            ),

            const SizedBox(height: 18),

            // Add to Cart and Buy Now side by side.
            Row(
              children: [
                Expanded(
                  child: goldButton(
                    'ADD TO CART',
                    () => widget.onAdd(p, variation, quantity),
                    icon: Icons.shopping_cart,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: goldButton(
                    'BUY NOW',
                    () => widget.onBuyNow(p, variation, quantity),
                    icon: Icons.flash_on,
                  ),
                ),
              ],
            ),

            // Description immediately below the buttons.
            sectionTitle('Product Description'),
            Text(
              p.description,
              style: const TextStyle(
                color: cream,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 12),

            sectionTitle('Product Reviews & Ratings'),
            goldCard(
              child: const Row(
                children: [
                  Icon(Icons.star, color: gold, size: 30),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Customer rating: 4.8 / 5\nDemo review section',
                      style: TextStyle(color: cream),
                    ),
                  ),
                ],
              ),
            ),

            sectionTitle('Related Products'),

            if (widget.related.isEmpty)
              const Text(
                'No related products available.',
                style: TextStyle(color: Colors.grey),
              )
            else
              SizedBox(
                height: 215,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.related.length,
                  itemBuilder: (context, index) {
                    final item = widget.related[index];

                    return Container(
                      width: 145,
                      margin: const EdgeInsets.only(right: 10),
                      child: ProductCard(
                        product: item,
                        wished: widget.wishlist.contains(item.id),
                        onWishlist: () {},
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsPage(
                                product: item,
                                wished: widget.wishlist.contains(item.id),
                                onWishlist: widget.onWishlist,
                                onAdd: widget.onAdd,
                                onBuyNow: widget.onBuyNow,
                                related: products
                                    .where((x) =>
                                        x.category == item.category &&
                                        x.id != item.id)
                                    .toList(),
                                wishlist: widget.wishlist,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ================= CART PAGE =================

class CartPage extends StatelessWidget {
  final List<CartItem> cart;
  final Function(int, int) onQty;
  final VoidCallback onCheckout;

  const CartPage({
    super.key,
    required this.cart,
    required this.onQty,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final total = cart.fold<double>(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          sectionTitle('My Shopping Cart'),
          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Text(
                      'Your Cart is Empty',
                      style: TextStyle(color: cream, fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      return CartTile(
                        item: cart[index],
                        onMinus: () => onQty(index, -1),
                        onPlus: () => onQty(index, 1),
                      );
                    },
                  ),
          ),
          if (cart.isNotEmpty) ...[
            goldCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal',
                      style: TextStyle(color: cream)),
                  Text(
                    '৳${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            goldButton('PROCEED TO CHECKOUT', onCheckout),
          ],
        ],
      ),
    );
  }
}

class CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const CartTile({
    super.key,
    required this.item,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: gold.withOpacity(.4)),
      ),
      child: Row(
        children: [
          Text(item.product.image, style: const TextStyle(fontSize: 35)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    color: cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${item.variation} • ৳${item.product.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: gold, fontSize: 12),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: onMinus,
                      icon: const Icon(Icons.remove_circle_outline,
                          color: gold),
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(color: cream),
                    ),
                    IconButton(
                      onPressed: onPlus,
                      icon: const Icon(Icons.add_circle_outline,
                          color: gold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '৳${(item.product.price * item.quantity).toStringAsFixed(0)}',
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ================= WISHLIST PAGE =================

class WishlistPage extends StatelessWidget {
  final Set<int> wishlist;
  final Function(Product) onWishlist;
  final Function(Product, String, int) onAdd;
  final Function(Product, String, int) onBuyNow;

  const WishlistPage({
    super.key,
    required this.wishlist,
    required this.onWishlist,
    required this.onAdd,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    final saved = products
        .where((p) => wishlist.contains(p.id))
        .toList();

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('My Wishlist'),
          Expanded(
            child: saved.isEmpty
                ? const Center(
                    child: Text(
                      'No Saved Products',
                      style: TextStyle(color: cream),
                    ),
                  )
                : GridView.builder(
                    itemCount: saved.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: .70,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final p = saved[index];

                      return ProductCard(
                        product: p,
                        wished: true,
                        onWishlist: () => onWishlist(p),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsPage(
                                product: p,
                                wished: true,
                                onWishlist: () => onWishlist(p),
                                onAdd: onAdd,
                                onBuyNow: onBuyNow,
                                related: products
                                    .where((x) =>
                                        x.category == p.category &&
                                        x.id != p.id)
                                    .toList(),
                                wishlist: wishlist,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ================= CHECKOUT PAGE =================

class CheckoutPage extends StatefulWidget {
  final List<CartItem> items;
  final List<String> addresses;
  final String initialAddress;
  final Function(String) onSaveAddress;
  final Function(String, double) onPlaceOrder;

  const CheckoutPage({
    super.key,
    required this.items,
    required this.addresses,
    required this.initialAddress,
    required this.onSaveAddress,
    required this.onPlaceOrder,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late List<String> savedAddresses;
  late String selectedAddress;

  final newAddress = TextEditingController();
  final couponController = TextEditingController();

  String paymentMethod = 'Cash on Delivery';
  bool couponApplied = false;

  @override
  void initState() {
    super.initState();
    savedAddresses = List.from(widget.addresses);
    selectedAddress = widget.initialAddress;
  }

  double get subtotal => widget.items.fold<double>(
        0,
        (sum, item) => sum + item.product.price * item.quantity,
      );

  double get discount =>
      couponApplied ? subtotal * .10 : 0;

  double get total => subtotal - discount;

  void applyCoupon() {
    if (couponController.text.trim().toUpperCase() == 'WELCOME10') {
      setState(() => couponApplied = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('10% discount applied!')),
      );
    } else {
      setState(() => couponApplied = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid coupon code')),
      );
    }
  }

  void saveAddress() {
    final value = newAddress.text.trim();

    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address লিখুন।')),
      );
      return;
    }

    widget.onSaveAddress(value);

    setState(() {
      if (!savedAddresses.contains(value)) {
        savedAddresses.add(value);
      }
      selectedAddress = value;
      newAddress.clear();
    });
  }

  void confirmOrder() {
    if (selectedAddress.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery Address নির্বাচন করুন।')),
      );
      return;
    }

    widget.onPlaceOrder(selectedAddress, total);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: panel,
        title: const Text(
          'Order Successful!',
          style: TextStyle(color: gold),
        ),
        content: const Text(
          'Your order has been placed successfully.',
          style: TextStyle(color: cream),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text(
              'DONE',
              style: TextStyle(color: gold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    newAddress.dispose();
    couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle('Order Summary'),

            ...widget.items.map((item) {
              return goldCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Text(
                        item.product.image,
                        style: const TextStyle(fontSize: 30),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.name,
                              style: const TextStyle(color: cream),
                            ),
                            Text(
                              '${item.variation} × ${item.quantity}',
                              style: const TextStyle(color: gold),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '৳${(item.product.price * item.quantity).toStringAsFixed(0)}',
                        style: const TextStyle(color: gold),
                      ),
                    ],
                  ),
                ),
              );
            }),

            sectionTitle('Delivery Address'),

            if (savedAddresses.isEmpty)
              const Text(
                'No saved address. Add your address below.',
                style: TextStyle(color: Colors.grey),
              ),

            ...savedAddresses.map((address) {
              return RadioListTile<String>(
                value: address,
                groupValue: selectedAddress,
                activeColor: gold,
                title: Text(
                  address,
                  style: const TextStyle(color: cream),
                ),
                onChanged: (value) {
                  setState(() => selectedAddress = value ?? '');
                },
              );
            }),

            appInput(
              newAddress,
              'Enter New Delivery Address',
              Icons.location_on,
            ),
            goldButton('SAVE ADDRESS', saveAddress),

            sectionTitle('Coupon Code'),

            Row(
              children: [
                Expanded(
                  child: appInput(
                    couponController,
                    'WELCOME10',
                    Icons.discount,
                  ),
                ),
                const SizedBox(width: 8),
                goldButton(
                  'APPLY',
                  applyCoupon,
                  expanded: false,
                ),
              ],
            ),

            sectionTitle('Payment Method'),

            ...[
              'Cash on Delivery',
              'Online Payment (Demo)',
            ].map((method) {
              return RadioListTile<String>(
                value: method,
                groupValue: paymentMethod,
                activeColor: gold,
                title: Text(
                  method,
                  style: const TextStyle(color: cream),
                ),
                onChanged: (value) {
                  setState(() => paymentMethod = value ?? method);
                },
              );
            }),

            sectionTitle('Payment Summary'),

            goldCard(
              child: Column(
                children: [
                  summaryRow('Subtotal', subtotal),
                  summaryRow('Discount', -discount),
                  const Divider(color: gold),
                  summaryRow('Total', total, bold: true),
                ],
              ),
            ),

            const SizedBox(height: 18),

            goldButton(
              'CONFIRM ORDER',
              confirmOrder,
              icon: Icons.check_circle,
            ),

            const SizedBox(height: 20),
            const Text(
              'Demo checkout: connect a real payment gateway and backend before accepting live payments.',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget summaryRow(String label, double amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? gold : cream,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '৳${amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: gold,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 20 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ================= PROFILE PAGE =================

class ProfilePage extends StatelessWidget {
  final bool loggedIn;
  final String customerName;
  final List<ShopOrder> orders;
  final Future<bool> Function() onLogin;
  final VoidCallback onLogout;

  const ProfilePage({
    super.key,
    required this.loggedIn,
    required this.customerName,
    required this.orders,
    required this.onLogin,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        goldCard(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: gold,
                child: Icon(Icons.person, color: black, size: 45),
              ),
              const SizedBox(height: 12),
              Text(
                loggedIn ? customerName : 'Welcome Guest',
                style: const TextStyle(
                  color: gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (!loggedIn)
                goldButton(
                  'LOGIN / REGISTER',
                  () => onLogin(),
                )
              else
                goldButton('LOGOUT', onLogout),
            ],
          ),
        ),

        sectionTitle('My Account'),

        ListTile(
          leading: const Icon(Icons.shopping_bag, color: gold),
          title: const Text('My Orders'),
          trailing: Text(
            '${orders.length}',
            style: const TextStyle(color: gold),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrdersPage(orders: orders),
              ),
            );
          },
        ),

        const ListTile(
          leading: Icon(Icons.location_on, color: gold),
          title: Text('Delivery Address'),
          subtitle: Text('Manage your address during checkout'),
        ),

        const ListTile(
          leading: Icon(Icons.notifications, color: gold),
          title: Text('Notifications'),
          subtitle: Text('Demo notification section'),
        ),

        const ListTile(
          leading: Icon(Icons.support_agent, color: gold),
          title: Text('Customer Support'),
          subtitle: Text('Support contact integration pending'),
        ),

        const Divider(color: gold),

        const Center(
          child: Text(
            'YOUR CHOICES',
            style: TextStyle(
              color: gold,
              letterSpacing: 3,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// ================= ORDERS PAGE =================

class OrdersPage extends StatelessWidget {
  final List<ShopOrder> orders;

  const OrdersPage({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MY ORDERS')),
      body: orders.isEmpty
          ? const Center(
              child: Text(
                'No Orders Yet',
                style: TextStyle(color: cream, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: goldCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.id,
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          order.date,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const Divider(color: gold),
                        ...order.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Text(
                              item,
                              style: const TextStyle(color: cream),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Address: ${order.address}',
                          style: const TextStyle(color: cream),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Status: ${order.status}',
                          style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total: ৳${order.total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Order Tracking',
                          style: TextStyle(color: gold),
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TrackingStep(
                              icon: Icons.receipt_long,
                              label: 'Placed',
                            ),
                            TrackingStep(
                              icon: Icons.inventory,
                              label: 'Processing',
                            ),
                            TrackingStep(
                              icon: Icons.local_shipping,
                              label: 'Shipping',
                            ),
                            TrackingStep(
                              icon: Icons.check_circle,
                              label: 'Delivered',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class TrackingStep extends StatelessWidget {
  final IconData icon;
  final String label;

  const TrackingStep({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: gold, size: 21),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: cream, fontSize: 9),
        ),
      ],
    );
  }
}
