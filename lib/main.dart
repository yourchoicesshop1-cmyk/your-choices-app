import 'package:flutter/material.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

void main() {
  runApp(const YourChoicesApp());
}

// ==================== PRODUCT MODEL ====================

class Product {
  final int id;
  final String name;
  final String category;
  final String description;
  final String image;
  final double price;
  final double oldPrice;
  final double rating;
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
    price: 1850,
    oldPrice: 2400,
    image: '⌚',
    description: 'Premium smart watch with stylish design and useful features.',
    variations: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    id: 2,
    name: 'Wireless Bluetooth Earbuds',
    category: 'Electronics',
    price: 1250,
    oldPrice: 1650,
    image: '🎧',
    description: 'Comfortable wireless earbuds with clear sound.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 3,
    name: 'Luxury Handbag',
    category: 'Fashion',
    price: 2200,
    oldPrice: 2800,
    image: '👜',
    description: 'Elegant handbag for everyday and special occasions.',
    variations: ['Black', 'Brown', 'Cream'],
  ),
  Product(
    id: 4,
    name: 'Skin Care Beauty Set',
    category: 'Beauty',
    price: 1550,
    oldPrice: 1900,
    image: '🧴',
    description: 'A beautiful skincare set for your daily routine.',
    variations: ['Set A', 'Set B'],
  ),
  Product(
    id: 5,
    name: 'Fast Charging Adapter',
    category: 'Electronics',
    price: 650,
    oldPrice: 850,
    image: '🔌',
    description: 'Compact fast charging adapter.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 6,
    name: 'Classic Sunglasses',
    category: 'Fashion',
    price: 950,
    oldPrice: 1250,
    image: '🕶️',
    description: 'Classic sunglasses with a modern look.',
    variations: ['Black', 'Brown'],
  ),
  Product(
    id: 7,
    name: 'Wireless Headphones',
    category: 'Electronics',
    price: 1750,
    oldPrice: 2200,
    image: '🎧',
    description: 'Wireless headphones for music and calls.',
    variations: ['Black', 'Blue'],
  ),
  Product(
    id: 8,
    name: 'Elegant Ladies Watch',
    category: 'Watches',
    price: 1450,
    oldPrice: 1850,
    image: '⌚',
    description: 'Elegant watch with a premium appearance.',
    variations: ['Gold', 'Silver'],
  ),
];

// ==================== DEMO ACCOUNT ====================

class DemoAccount {
  final String name;
  final String email;
  final String mobile;
  final String password;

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

// ==================== APP ROOT ====================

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

  void addToCart(Product p, String variation, int qty) {
    if (qty < 1 || qty > p.stock) return;

    setState(() {
      final index = cart.indexWhere(
        (e) => e.product.id == p.id && e.variation == variation,
      );

      if (index >= 0) {
        cart[index].quantity += qty;
      } else {
        cart.add(CartItem(p, variation, qty));
      }
    });
  }

  void changeQty(int index, int amount) {
    setState(() {
      cart[index].quantity += amount;
      if (cart[index].quantity <= 0) {
        cart.removeAt(index);
      }
    });
  }

  void toggleWishlist(Product p) {
    setState(() {
      if (wishlist.contains(p.id)) {
        wishlist.remove(p.id);
      } else {
        wishlist.add(p.id);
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

  // Buy Now: শুধু নির্বাচিত পণ্য Checkout-এ যাবে।
  Future<void> buyNow(Product p, String variation, int qty) async {
    if (qty < 1 || qty > p.stock) return;

    await openCheckout(
      [CartItem(p, variation, qty)],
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
        const SnackBar(
          content: Text('Order placed successfully!'),
        ),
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

// ==================== LOGIN PAGE ====================

class AuthPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;

  const AuthPage({
    super.key,
    required this.onSuccess,
  });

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
      message('অ্যাকাউন্ট পাওয়া যায়নি অথবা Password ভুল।');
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
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold),
            ),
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
                    fontSize: 22,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                appInput(email, 'Email Address', Icons.email),
                appInput(
                  password,
                  'Password',
                  Icons.lock,
                  obscure: obscure,
                  suffix: IconButton(
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(
                      obscure ? Icons.visibility : Icons.visibility_off,
                      color: gold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                goldButton('LOGIN', login),
                const SizedBox(height: 12),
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

// ==================== REGISTRATION PAGE ====================

class RegisterPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;

  const RegisterPage({
    super.key,
    required this.onSuccess,
  });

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
        title: Text(otpStep ? 'OTP Verification' : 'Create Account'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold),
            ),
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
