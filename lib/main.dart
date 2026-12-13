import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

final ValueNotifier<bool> isBangla = ValueNotifier<bool>(true);
String tr(String bn, String en) => isBangla.value ? bn : en;

const Map<String, List<String>> shopCategories = {
  'Fashion': ["Men's Fashion", "Women's Fashion", 'Shoes', 'Bags'],
  'Electronics': ['Smart Watch', 'Earbuds', 'Chargers', 'Gadgets'],
  'Mobile Accessories': ['Phone Covers', 'Power Banks', 'Cables'],
  'Beauty & Cosmetics': ['Skincare', 'Makeup', 'Hair Care'],
  'Automobile & Motorcycle': ['Bike Accessories', 'Car Accessories'],
  'Pet Products': ['Pet Toys', 'Collars', 'Feeding Accessories'],
};

void main() => runApp(const YourChoicesApp());

// NOTE: This is a single-file DEMO app. Real SMS/email OTP, persistent accounts,
// Laravel sync, push notifications, online payment and WhatsApp/email alerts
// require backend/API credentials and server-side implementation.

class Product {
  final int id;
  final String name, category, description, image;
  final double price, oldPrice, rating;
  final int stock;
  final String subcategory;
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
    this.subcategory = '',
  });
}

class CartItem {
  final Product product;
  final String variation;
  int quantity;
  CartItem(this.product, this.variation, this.quantity);
  CartItem copy() => CartItem(product, variation, quantity);
}

class ShopOrder {
  final String id, date, address, status, payment, delivery, note;
  final double total;
  final List<String> items;
  ShopOrder({
    required this.id,
    required this.date,
    required this.address,
    required this.status,
    required this.payment,
    required this.delivery,
    required this.note,
    required this.total,
    required this.items,
  });
}

const products = <Product>[
  Product(id: 1, name: "Men's Casual Shirt", category: 'Fashion', price: 850, oldPrice: 1200, image: '👔', description: 'Comfortable casual shirt for everyday style.', variations: ['Black', 'White', 'Blue'], stock: 25, subcategory: "Men's Fashion"),
  Product(id: 2, name: "Women's Luxury Handbag", category: 'Fashion', price: 1450, oldPrice: 1800, image: '👜', description: 'Elegant handbag for daily use and special occasions.', variations: ['Black', 'Brown', 'Cream'], stock: 15, subcategory: 'Bags'),
  Product(id: 3, name: 'Fashion Sneakers', category: 'Fashion', price: 1250, oldPrice: 1600, image: '👟', description: 'Stylish everyday sneakers.', variations: ['Black', 'White'], stock: 20, subcategory: 'Shoes'),
  Product(id: 4, name: 'Wireless Bluetooth Earbuds', category: 'Electronics', price: 750, oldPrice: 1000, image: '🎧', description: 'Compact wireless earbuds for music and calls.', variations: ['White', 'Black'], stock: 30, subcategory: 'Earbuds'),
  Product(id: 5, name: 'Smart Watch', category: 'Electronics', price: 1350, oldPrice: 1700, image: '⌚', description: 'Smart watch with a modern design.', variations: ['Black', 'Gold', 'Silver'], stock: 18, subcategory: 'Smart Watch'),
  Product(id: 6, name: 'Fast Charging Adapter', category: 'Electronics', price: 450, oldPrice: 600, image: '🔌', description: 'Compact fast charging adapter.', variations: ['White', 'Black'], stock: 40, subcategory: 'Chargers'),
  Product(id: 7, name: 'Premium Phone Cover', category: 'Mobile Accessories', price: 250, oldPrice: 350, image: '📱', description: 'Protective phone cover with a premium look.', variations: ['Black', 'Clear', 'Blue'], stock: 50, subcategory: 'Phone Covers'),
  Product(id: 8, name: '10,000mAh Power Bank', category: 'Mobile Accessories', price: 1100, oldPrice: 1400, image: '🔋', description: 'Portable power bank for everyday charging.', variations: ['Black', 'White'], stock: 12, subcategory: 'Power Banks'),
  Product(id: 9, name: 'Hydrating Face Serum', category: 'Beauty & Cosmetics', price: 550, oldPrice: 750, image: '🧴', description: 'Hydrating serum for a daily skincare routine.', variations: ['30ml', '50ml'], stock: 22, subcategory: 'Skincare'),
  Product(id: 10, name: 'Luxury Matte Lipstick', category: 'Beauty & Cosmetics', price: 350, oldPrice: 450, image: '💄', description: 'Matte lipstick in elegant shades.', variations: ['Rose', 'Nude', 'Red'], stock: 35, subcategory: 'Makeup'),
  Product(id: 11, name: 'Motorcycle LED Light', category: 'Automobile & Motorcycle', price: 650, oldPrice: 850, image: '🏍️', description: 'LED lighting accessory for motorcycles.', variations: ['Single', 'Pair'], stock: 16, subcategory: 'Bike Accessories'),
  Product(id: 12, name: 'Pet Collar & Leash Set', category: 'Pet Products', price: 400, oldPrice: 550, image: '🐾', description: 'Comfortable collar and leash set for pets.', variations: ['Small', 'Medium', 'Large'], stock: 20, subcategory: 'Collars'),
];

class DemoAccount {
  final String name, email, mobile;
  String password;
  bool verified;
  DemoAccount(this.name, this.email, this.mobile, this.password, {this.verified = true});
}

class DemoAccounts {
  static final Map<String, DemoAccount> accounts = {};
  static String key(String e) => e.trim().toLowerCase();
  static DemoAccount? byMobile(String value) {
    for (final account in accounts.values) {
      if (account.mobile.trim() == value.trim()) return account;
    }
    return null;
  }

  static DemoAccount? login(String e, String p) {
    final a = accounts[key(e)] ?? byMobile(e);
    return a != null && a.password == p && a.verified ? a : null;
  }

  static DemoAccount? find(String value) => accounts[key(value)] ?? byMobile(value);
}

class YourChoicesApp extends StatefulWidget {
  const YourChoicesApp({super.key});
  @override
  State<YourChoicesApp> createState() => _YourChoicesAppState();
}

class _YourChoicesAppState extends State<YourChoicesApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool loggedIn = false;
  String customerName = '', customerEmail = '', phone = '';
  final List<CartItem> cart = [];
  final Set<int> wishlist = {};
  final List<ShopOrder> orders = [];
  final List<String> addresses = [];
  String defaultAddress = '';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    isBangla.value = prefs.getBool('yc_bangla') ?? true;
    if (mounted) setState(() {});
  }

  Future<void> _setLanguage(bool bn) async {
    isBangla.value = bn;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('yc_bangla', bn);
    if (mounted) setState(() {});
  }

  int get cartCount => cart.fold(0, (s, e) => s + e.quantity);

  void addToCart(Product p, String v, int q) {
    final i = cart.indexWhere((e) => e.product.id == p.id && e.variation == v);
    setState(() {
      if (i >= 0) {
        cart[i].quantity += q;
      } else {
        cart.add(CartItem(p, v, q));
      }
    });
  }

  void changeQty(int i, int amount) => setState(() {
    cart[i].quantity += amount;
    if (cart[i].quantity <= 0) cart.removeAt(i);
  });

  void toggleWishlist(Product p) => setState(() {
    wishlist.contains(p.id) ? wishlist.remove(p.id) : wishlist.add(p.id);
  });


  Future<void> syncProductsToWebsite() async {
    final url = Uri.parse('https://yourchoices.shop/api/sync-products');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'products': products.map((p) => {
            'name': p.name,
            'price': p.price,
            'category': p.category,
            'description': p.description,
          }).toList()
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('Products synced successfully!');
      } else {
        debugPrint('Failed to sync. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error syncing products: $e');
    }
  }

  void signIn(String n, String e, String m) => setState(() {
    loggedIn = true;
    customerName = n;
    customerEmail = e;
    phone = m;
  });

  void signOut() => setState(() {
    loggedIn = false;
    customerName = '';
    customerEmail = '';
    phone = '';
  });

  Future<bool> requestLogin() async {
    if (loggedIn) return true;
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return false;
    final ok = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => AuthPage(onSuccess: signIn)),
    );
    return ok == true && loggedIn;
  }

  Future<void> openCheckout(List<CartItem> source, {bool fromCart = false}) async {
    if (source.isEmpty) return;
    if (!loggedIn) {
      final ok = await requestLogin();
      if (!ok || !mounted) return;
    }
    if (!mounted) return;
    final checkoutItems = source.map((e) => e.copy()).toList();
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    final result = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          items: checkoutItems,
          customerName: customerName,
          customerPhone: phone,
          addresses: addresses,
          initialAddress: defaultAddress,
          onSaveAddress: (a) => setState(() {
            if (!addresses.contains(a)) addresses.add(a);
            defaultAddress = a;
          }),
          onPlaceOrder: (address, note, total, payment, delivery) => setState(() {
            orders.insert(
              0,
              ShopOrder(
                id: 'YC${DateTime.now().millisecondsSinceEpoch}',
                date: DateTime.now().toString().substring(0, 16),
                address: address,
                status: 'Pending',
                payment: payment,
                delivery: delivery,
                note: note,
                total: total,
                items: checkoutItems.map((e) => '${e.product.name} (${e.variation}) × ${e.quantity}').toList(),
              ),
            );
            if (fromCart) cart.clear();
          }),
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
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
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
      customerEmail: customerEmail,
      phone: phone,
      cart: cart,
      cartCount: cartCount,
      wishlist: wishlist,
      orders: orders,
      onAdd: addToCart,
      onQty: changeQty,
      onWishlist: toggleWishlist,
      onLogin: requestLogin,
      onLogout: signOut,
      onBuyNow: (p, v, q) => openCheckout([CartItem(p, v, q)]),
      onCartCheckout: () => openCheckout(cart, fromCart: true),
      onSetLanguage: _setLanguage,
    ),
  );
}

class StorePage extends StatefulWidget {
  final bool loggedIn;
  final String customerName, customerEmail, phone;
  final List<CartItem> cart;
  final int cartCount;
  final Set<int> wishlist;
  final List<ShopOrder> orders;
  final Function(Product, String, int) onAdd, onBuyNow;
  final Function(int, int) onQty;
  final Function(Product) onWishlist;
  final Future<bool> Function() onLogin;
  final VoidCallback onLogout, onCartCheckout;
  final Future<void> Function(bool) onSetLanguage;

  const StorePage({
    super.key,
    required this.loggedIn,
    required this.customerName,
    required this.customerEmail,
    required this.phone,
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
    required this.onSetLanguage,
  });

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int tab = 0;
  String category = 'All', search = '', subcategory = '';
  double maxPrice = 5000;

  void goTab(int value) => setState(() => tab = value);

  void openSearch() {
    showDialog(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController(text: search);
        return AlertDialog(
          backgroundColor: panel,
          title: Text(tr('পণ্য খুঁজুন', 'Search products'), style: const TextStyle(color: gold)),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: tr('পণ্যের নাম লিখুন', 'Enter product name'),
              prefixIcon: const Icon(Icons.search, color: gold),
            ),
            onSubmitted: (v) {
              setState(() => search = v.trim());
              Navigator.pop(ctx);
              goTab(0);
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('বন্ধ', 'CANCEL'))),
            ElevatedButton(
              onPressed: () {
                setState(() => search = controller.text.trim());
                Navigator.pop(ctx);
                goTab(0);
              },
              child: Text(tr('খুঁজুন', 'SEARCH')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [homePage(), categoriesPage(), offersPage(), cartPage(), ordersPage()];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        leadingWidth: 48,
        leading: Builder(
          builder: (drawerContext) => IconButton(
            tooltip: tr('মেনু', 'Menu'),
            onPressed: () => Scaffold.of(drawerContext).openDrawer(),
            icon: const Icon(Icons.menu, color: gold, size: 27),
          ),
        ),
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Your Choices', style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: .5)),
            Text('Shop Smart- Live Better', style: TextStyle(color: lightGold, fontSize: 10, letterSpacing: .2)),
          ],
        ),
        actions: [
          IconButton(tooltip: tr('সার্চ', 'Search'), onPressed: openSearch, icon: const Icon(Icons.search, color: gold)),
          IconButton(
            tooltip: tr('কার্ট', 'Cart'),
            onPressed: () => goTab(3),
            icon: Badge(
              label: Text('${widget.cartCount}'),
              isLabelVisible: widget.cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined, color: gold),
            ),
          ),
          IconButton(tooltip: tr('প্রোফাইল', 'Profile'), onPressed: openProfile, icon: const Icon(Icons.person_outline, color: gold)),
        ],
      ),
      drawer: shopDrawer(),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withOpacity(.18),
        selectedIndex: tab,
        onDestinationSelected: goTab,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: tr('হোম', 'Home')),
          NavigationDestination(icon: const Icon(Icons.grid_view_outlined), label: tr('ক্যাটাগরি', 'Categories')),
          NavigationDestination(icon: const Icon(Icons.local_offer_outlined), label: tr('অফার', 'Offers')),
          NavigationDestination(icon: const Icon(Icons.shopping_cart_outlined), label: tr('কার্ট', 'Cart')),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), label: tr('আমার অর্ডার', 'My Orders')),
        ],
      ),
    );
  }

  Widget shopDrawer() => Drawer(
    backgroundColor: panel,
    child: SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [black, Color(0xFF30250D)])),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Choices', style: TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.bold)),
                Text('Shop Smart- Live Better', style: TextStyle(color: lightGold, fontSize: 11)),
              ],
            ),
          ),
          _drawerItem(Icons.home_outlined, tr('হোম', 'Home'), () => goTab(0)),
          _drawerItem(Icons.grid_view_outlined, tr('ক্যাটাগরি', 'Categories'), () => goTab(1)),
          _drawerItem(Icons.storefront_outlined, tr('শপ', 'Shop'), () => goTab(0)),
          _drawerItem(Icons.local_offer_outlined, tr('অফার', 'Offers'), () => goTab(2)),
          _drawerItem(Icons.favorite_border, tr('উইশলিস্ট', 'Wishlist'), openWishlist),
          _drawerItem(Icons.receipt_long_outlined, tr('আমার অর্ডার', 'My Orders'), () => goTab(4)),
          _drawerItem(Icons.local_shipping_outlined, tr('অর্ডার ট্র্যাক', 'Track Order'), () => goTab(4)),
          _drawerItem(Icons.support_agent, tr('কাস্টমার সাপোর্ট', 'Customer Support'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportPage()))),
          _drawerItem(Icons.info_outline, tr('আমাদের সম্পর্কে', 'About Us'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage()))),
          _drawerItem(Icons.settings_outlined, tr('সেটিংস / ভাষা', 'Settings / Language'), openLanguage),
          _drawerItem(Icons.person_outline, tr('প্রোফাইল', 'Profile'), openProfile),
        ],
      ),
    ),
  );

  Widget _drawerItem(IconData icon, String label, VoidCallback action) => ListTile(
    leading: Icon(icon, color: gold),
    title: Text(label),
    onTap: () {
      Navigator.pop(context);
      action();
    },
  );

  void openProfile() {
    if (!widget.loggedIn) {
      widget.onLogin();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          loggedIn: widget.loggedIn,
          name: widget.customerName,
          email: widget.customerEmail,
          phone: widget.phone,
          orders: widget.orders,
          onLogin: widget.onLogin,
          onLogout: widget.onLogout,
          onSetLanguage: widget.onSetLanguage,
        ),
      ),
    );
  }

  void openWishlist() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => WishlistPage(
        products: products,
        wishlist: widget.wishlist,
        onWishlist: widget.onWishlist,
        onOpen: openDetails,
        onAdd: (p) => widget.onAdd(p, p.variations.first, 1),
      ),
    ),
  );

  void openLanguage() => showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: panel,
      title: Text(tr('ভাষা নির্বাচন', 'Choose Language'), style: const TextStyle(color: gold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('বাংলা'),
            onTap: () {
              widget.onSetLanguage(true);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            title: const Text('English'),
            onTap: () {
              widget.onSetLanguage(false);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    ),
  );

  static const List<String> _homeSlides = [
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=1200&q=90',
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=1200&q=90',
    'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=1200&q=90',
  ];

  String _homeCategoryImage(String name) {
    switch (name) {
      case 'Fashion':
        return 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=500&q=85';
      case 'Home & Living':
        return 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=500&q=85';
      case 'Electronics':
        return 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500&q=85';
      case 'Beauty & Care':
        return 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=500&q=85';
      default:
        return 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500&q=85';
    }
  }

  String _homeProductImage(Product p) {
    switch (p.id) {
      case 1:
        return 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=700&q=90';
      case 2:
        return 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=700&q=90';
      case 3:
        return 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700&q=90';
      case 4:
        return 'https://images.unsplash.com/photo-1606220945770-b5b6c2c55bf1?w=700&q=90';
      case 5:
        return 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700&q=90';
      case 6:
        return 'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=700&q=90';
      case 7:
        return 'https://images.unsplash.com/photo-1601593346740-925612772716?w=700&q=90';
      case 8:
        return 'https://images.unsplash.com/photo-1609592424845-ec6b8e3f4b8d?w=700&q=90';
      case 9:
        return 'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=700&q=90';
      case 10:
        return 'https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=700&q=90';
      default:
        return 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?w=700&q=90';
    }
  }

  Widget _homeImage(String url, {double? height, BoxFit fit = BoxFit.cover}) => Image.network(
    url,
    height: height,
    width: double.infinity,
    fit: fit,
    loadingBuilder: (context, child, progress) => progress == null
        ? child
        : Container(
            height: height,
            color: const Color(0xFFF2F2F2),
            child: const Center(child: CircularProgressIndicator(color: gold, strokeWidth: 2)),
          ),
    errorBuilder: (_, __, ___) => Container(
      height: height,
      color: const Color(0xFFF1F1F1),
      child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 34),
    ),
  );

  Widget _homeHeading(String title, IconData icon, VoidCallback onSeeAll) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 25),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Color(0xFF111111), fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: const Text('See All  →', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );

  Widget homePage() {
    final shown = products
        .where((p) =>
            (category == 'All' || p.category == category) &&
            (subcategory.isEmpty || p.subcategory == subcategory) &&
            (search.isEmpty ||
                p.name.toLowerCase().contains(search.toLowerCase()) ||
                p.category.toLowerCase().contains(search.toLowerCase()) ||
                p.subcategory.toLowerCase().contains(search.toLowerCase()) ||
                p.variations.any((v) => v.toLowerCase().contains(search.toLowerCase()))) &&
            p.price <= maxPrice)
        .toList();
    final topProducts = shown.take(6).toList();

    return Container(
      color: Colors.white,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 18),
        children: [
          SizedBox(
            height: 225,
            child: Stack(
              children: [
                PageView.builder(
                  itemCount: _homeSlides.length,
                  itemBuilder: (context, index) => Stack(
                    fit: StackFit.expand,
                    children: [
                      _homeImage(_homeSlides[index]),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0x99000000), Colors.transparent],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        top: 30,
                        bottom: 24,
                        width: 220,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'FASHION & BEAUTY',
                              style: TextStyle(color: Color(0xFFFFD84D), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Look Beautiful\nFeel Confident',
                              style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, height: 1.05),
                            ),
                            const SizedBox(height: 13),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD329),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [BoxShadow(color: gold.withOpacity(.45), blurRadius: 12)],
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                              child: const Text('Shop Now  →', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _homeSlides.length,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: i == 0 ? gold : Colors.white70, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              boxShadow: [BoxShadow(color: gold.withOpacity(.18), blurRadius: 10)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _quickCategory(Icons.phone_android, 'Phones', 'Mobile Accessories'),
                _quickCategory(Icons.desktop_windows, 'Electronics', 'Electronics'),
                _quickCategory(Icons.checkroom, 'Fashion', 'Fashion'),
                _quickCategory(Icons.face_retouching_natural, 'Cosmetics', 'Beauty & Cosmetics'),
                _quickCategory(Icons.more_horiz, 'More', 'All'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Container(
              height: 94,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold, width: 1.3),
                boxShadow: [BoxShadow(color: gold.withOpacity(.2), blurRadius: 8)],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _homeImage('https://images.unsplash.com/photo-1607082349566-187342175e2f?w=1200&q=90'),
                  Container(color: Colors.black.withOpacity(.55)),
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Free Delivery',
                          style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic),
                        ),
                        Text(
                          'On First Order',
                          style: TextStyle(color: Color(0xFFFFD329), fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _homeHeading('Top Categories', Icons.workspace_premium, () => goTab(1)),
          SizedBox(
            height: 145,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final item in ['Fashion', 'Home & Living', 'Electronics', 'Beauty & Care'])
                  GestureDetector(
                    onTap: () => goTab(1),
                    child: Container(
                      width: 145,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: gold.withOpacity(.22)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.07), blurRadius: 5)],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(child: _homeImage(_homeCategoryImage(item))),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            color: const Color(0xFFF3F3F3),
                            child: Text(
                              item,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _homeHeading('Trending Products', Icons.local_fire_department, () => goTab(1)),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No products found', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .70,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, i) {
                  final p = topProducts[i];
                  final discount = ((p.oldPrice - p.price) / p.oldPrice * 100).round();
                  return GestureDetector(
                    onTap: () => openDetails(p),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: gold.withOpacity(.35)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.10), blurRadius: 7, offset: const Offset(0, 3))],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _homeImage(_homeProductImage(p)),
                                Positioned(
                                  left: 8,
                                  top: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(14)),
                                    child: Text('-$discount%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                  ),
                                ),
                                Positioned(
                                  right: 2,
                                  top: 2,
                                  child: IconButton(
                                    onPressed: () => widget.onWishlist(p),
                                    icon: Icon(
                                      widget.wishlist.contains(p.id) ? Icons.favorite : Icons.favorite_border,
                                      color: Colors.black,
                                      size: 25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(9, 7, 9, 2),
                            child: Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w800),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: Row(
                              children: [
                                const Icon(Icons.star, color: Color(0xFFFFC400), size: 14),
                                Text(' ${p.rating}  (Reviews)', style: const TextStyle(color: Colors.black87, fontSize: 10)),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(9, 4, 8, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900)),
                                      Text(
                                        '৳${p.oldPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(color: Colors.grey, fontSize: 11, decoration: TextDecoration.lineThrough),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => widget.onAdd(p, p.variations.first, 1),
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFD329),
                                    foregroundColor: Colors.black,
                                  ),
                                  icon: const Icon(Icons.shopping_cart, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 12),
          const ShopFooter(),
        ],
      ),
    );
  }

  Widget _quickCategory(IconData icon, String label, String filter) => GestureDetector(
    onTap: () {
      setState(() {
        category = filter == 'All' ? 'All' : filter;
        subcategory = '';
      });
      goTab(0);
    },
    child: SizedBox(
      width: 68,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: black,
              shape: BoxShape.circle,
              border: Border.all(color: gold, width: 2),
              boxShadow: [BoxShadow(color: gold.withOpacity(.25), blurRadius: 6)],
            ),
            child: Icon(icon, color: gold, size: 27),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ],
      ),
    ),
  );

  IconData _categoryIcon(String c) {
    switch (c) {
      case 'Fashion':
        return Icons.checkroom;
      case 'Electronics':
        return Icons.devices;
      case 'Mobile Accessories':
        return Icons.phone_android;
      case 'Beauty & Cosmetics':
        return Icons.face_retouching_natural;
      case 'Automobile & Motorcycle':
        return Icons.two_wheeler;
      default:
        return Icons.pets;
    }
  }

  String _categoryLabel(String c) {
    const bn = {
      'Fashion': 'ফ্যাশন',
      'Electronics': 'ইলেকট্রনিক্স',
      'Mobile Accessories': 'মোবাইল এক্সেসরিজ',
      'Beauty & Cosmetics': 'বিউটি ও কসমেটিকস',
      'Automobile & Motorcycle': 'অটোমোবাইল ও মোটরসাইকেল',
      'Pet Products': 'পেট প্রোডাক্টস',
    };
    return isBangla.value ? (bn[c] ?? c) : c;
  }

  String _subLabel(String s) {
    const bn = {
      "Men's Fashion": 'পুরুষদের ফ্যাশন',
      "Women's Fashion": 'নারীদের ফ্যাশন',
      'Shoes': 'জুতা',
      'Bags': 'ব্যাগ',
      'Smart Watch': 'স্মার্ট ওয়াচ',
      'Earbuds': 'ইয়ারবাডস',
      'Chargers': 'চার্জার',
      'Gadgets': 'গ্যাজেট',
      'Phone Covers': 'ফোন কভার',
      'Power Banks': 'পাওয়ার ব্যাংক',
      'Cables': 'কেবল',
      'Skincare': 'ত্বকের যত্ন',
      'Makeup': 'মেকআপ',
      'Hair Care': 'চুলের যত্ন',
      'Bike Accessories': 'বাইকের এক্সেসরিজ',
      'Car Accessories': 'গাড়ির এক্সেসরিজ',
      'Pet Toys': 'পোষা প্রাণীর খেলনা',
      'Collars': 'কলার',
      'Feeding Accessories': 'খাবারের সরঞ্জাম',
    };
    return isBangla.value ? (bn[s] ?? s) : s;
  }

  Widget categoriesPage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      SectionTitle(tr('সকল ক্যাটাগরি', 'All Categories')),
      const SizedBox(height: 10),
      ...shopCategories.entries.map(
        (entry) => Card(
          color: panel,
          child: ExpansionTile(
            iconColor: gold,
            collapsedIconColor: gold,
            leading: Icon(_categoryIcon(entry.key), color: gold),
            title: Text(_categoryLabel(entry.key), style: const TextStyle(fontWeight: FontWeight.bold)),
            children: entry.value
                .map(
                  (sub) => ListTile(
                    dense: true,
                    title: Text('•  ${_subLabel(sub)}'),
                    trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 14),
                    onTap: () {
                      setState(() {
                        category = entry.key;
                        subcategory = sub;
                      });
                      goTab(0);
                    },
                  ),
                )
                .toList(),
          ),
        ),
      ),
      const SizedBox(height: 20),
      const ShopFooter(),
    ],
  );

  Widget offersPage() {
    final deals = products.where((p) => p.oldPrice > p.price).toList();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        SectionTitle(tr('বিশেষ অফার', 'Special Offers')),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold)),
          child: Text(
            tr('নির্বাচিত পণ্যে আকর্ষণীয় ছাড়। নমুনা ক্যাটালগের দাম—বাস্তব অফার নয়।', 'Special prices shown in this sample catalog; not live offers.'),
            style: const TextStyle(color: lightGold),
          ),
        ),
        const SizedBox(height: 12),
        ...deals.map(
          (p) => ListTile(
            tileColor: panel,
            leading: Text(p.image, style: const TextStyle(fontSize: 30)),
            title: Text(p.name),
            subtitle: Text('৳${p.price.toStringAsFixed(0)}  •  ৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: gold)),
            trailing: Text('${((p.oldPrice - p.price) / p.oldPrice * 100).round()}% OFF', style: const TextStyle(color: lightGold)),
            onTap: () => openDetails(p),
          ),
        ),
        const ShopFooter(),
      ],
    );
  }

  void openDetails(Product p) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProductDetailsPage(
        product: p,
        isFavorite: widget.wishlist.contains(p.id),
        onWishlist: () => widget.onWishlist(p),
        onAdd: widget.onAdd,
        onBuyNow: widget.onBuyNow,
        onOpenProduct: openDetails,
      ),
    ),
  );

  Widget cartPage() {
    if (widget.cart.isEmpty) {
      return EmptyPage(
        icon: Icons.shopping_cart_outlined,
        title: tr('আপনার কার্ট খালি', 'Your cart is empty'),
        subtitle: tr('কার্টে পণ্য যোগ করলে এখানে দেখতে পাবেন।', 'Add products to your cart to see them here.'),
      );
    }
    final total = widget.cart.fold<double>(0, (s, e) => s + e.product.price * e.quantity);
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        SectionTitle(tr('শপিং কার্ট', 'Shopping Cart')),
        ...List.generate(
          widget.cart.length,
          (i) => CartTile(
            item: widget.cart[i],
            onMinus: () => widget.onQty(i, -1),
            onPlus: () => widget.onQty(i, 1),
          ),
        ),
        const SizedBox(height: 12),
        Text('${tr('সাবটোটাল', 'Subtotal')}: ৳${total.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 20)),
        goldButton(tr('চেকআউট করুন', 'Proceed to Checkout'), widget.onCartCheckout),
      ],
    );
  }

  Widget ordersPage() => OrdersPage(orders: widget.orders, showAppBar: false);
}

class WishlistPage extends StatelessWidget {
  final List<Product> products;
  final Set<int> wishlist;
  final Function(Product) onWishlist, onAdd;
  final Function(Product) onOpen;

  const WishlistPage({
    super.key,
    required this.products,
    required this.wishlist,
    required this.onWishlist,
    required this.onOpen,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final saved = products.where((p) => wishlist.contains(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('উইশলিস্ট', 'Wishlist'))),
      body: saved.isEmpty
          ? EmptyPage(
              icon: Icons.favorite_border,
              title: tr('উইশলিস্ট খালি', 'Your wishlist is empty'),
              subtitle: tr('পছন্দের পণ্য এখানে সংরক্ষণ করুন।', 'Save products you like here.'),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: saved.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) => ProductCard(
                product: saved[i],
                isFavorite: true,
                onFavorite: () => onWishlist(saved[i]),
                onTap: () => onOpen(saved[i]),
                onAdd: () => onAdd(saved[i]),
              ),
            ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final bool loggedIn;
  final String name, email, phone;
  final List<ShopOrder> orders;
  final Future<bool> Function() onLogin;
  final VoidCallback onLogout;
  final Future<void> Function(bool) onSetLanguage;

  const ProfilePage({
    super.key,
    required this.loggedIn,
    required this.name,
    required this.email,
    required this.phone,
    required this.orders,
    required this.onLogin,
    required this.onLogout,
    required this.onSetLanguage,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('প্রোফাইল', 'Profile'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.account_circle, color: gold, size: 75),
        Center(child: Text(loggedIn ? name : tr('অতিথি', 'Welcome Guest'), style: const TextStyle(color: gold, fontSize: 22))),
        if (loggedIn) ...[
          ListTile(leading: const Icon(Icons.email_outlined, color: gold), title: Text(email), subtitle: Text(phone)),
          ListTile(
            leading: const Icon(Icons.receipt_long, color: gold),
            title: Text(tr('আমার অর্ডার', 'My Orders')),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersPage(orders: orders))),
          ),
          goldButton(tr('লগআউট', 'Logout'), onLogout),
        ] else
          goldButton(tr('লগইন / রেজিস্ট্রেশন', 'Login / Register'), () => onLogin()),
        ListTile(
          leading: const Icon(Icons.language, color: gold),
          title: Text(tr('ভাষা পরিবর্তন', 'Change Language')),
          subtitle: const Text('বাংলা / English'),
          onTap: () => showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: panel,
              title: Text(tr('ভাষা নির্বাচন', 'Choose Language')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('বাংলা'),
                    onTap: () {
                      onSetLanguage(true);
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    title: const Text('English'),
                    onTap: () {
                      onSetLanguage(false);
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.support_agent, color: gold),
          title: Text(tr('কাস্টমার সাপোর্ট', 'Customer Support')),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportPage())),
        ),
        const ShopFooter(),
      ],
    ),
  );
}

class ShopFooter extends StatelessWidget {
  const ShopFooter({super.key});

  Widget section(String bn, String en, List<String> items) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    collapsedIconColor: gold,
    iconColor: gold,
    title: Text(tr(bn, en), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
    children: items
        .map(
          (v) => ListTile(
            dense: true,
            contentPadding: const EdgeInsets.only(left: 12),
            title: Text(v.split('|')[isBangla.value ? 0 : 1], style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ),
        )
        .toList(),
  );

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 18),
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(color: black, border: Border(top: BorderSide(color: gold, width: 1))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your Choices', style: TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(tr('Shop Smart- Live Better', 'Shop Smart- Live Better'), style: const TextStyle(color: lightGold, fontSize: 11)),
        const SizedBox(height: 8),
        Text(
          tr('সাশ্রয়ী দামে মানসম্মত পণ্য, সহজ অর্ডার এবং নির্ভরযোগ্য হোম ডেলিভারি।', 'Discover quality products at affordable prices with easy ordering and reliable home delivery.'),
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 10),
        section('কাস্টমার সার্ভিস', 'Customer Service', [
          'যোগাযোগ করুন|Contact Us',
          'সাধারণ জিজ্ঞাসা|Frequently Asked Questions',
          'অর্ডার ট্র্যাক করুন|Track Your Order',
          'রিটার্ন ও রিফান্ড|Returns & Refunds',
          'শিপিং ও ডেলিভারি|Shipping & Delivery',
          'কাস্টমার সাপোর্ট|Customer Support',
        ]),
        section('কোম্পানি সম্পর্কিত', 'Company Information', [
          'আমাদের সম্পর্কে|About Us',
          'গোপনীয়তা নীতি|Privacy Policy',
          'শর্তাবলি|Terms & Conditions',
          'আমাদের নীতিমালা|Our Policies',
          'কোম্পানির তথ্য|Company Details',
        ]),
        section('পেমেন্ট তথ্য', 'Payment Information', [
          'পেমেন্ট পদ্ধতি|Payment Methods',
          'ক্যাশ অন ডেলিভারি|Cash on Delivery',
          'নিরাপদ পেমেন্টের তথ্য|Secure Payment Information',
          'অনলাইন পেমেন্ট গেটওয়ে এখনো সংযুক্ত নয়|Online payment gateway is not connected yet',
          'পেমেন্ট ও রিফান্ড নীতি|Payment & Refund Policy',
        ]),
        section('যোগাযোগের তথ্য', 'Contact Information', [
          'ইমেইল: yourchoices.shop1@gmail.com|Email: yourchoices.shop1@gmail.com',
          'ফোন: +966542433967|Phone: +966542433967',
          'WhatsApp: 01906359783|WhatsApp: 01906359783',
          'ঠিকানা: মোহিপাল, ফেনী-৩৯০০, বাংলাদেশ|Address: Mohipal, Feni-3900, Bangladesh',
        ]),
        const Divider(color: gold),
        Center(
          child: Text(
            '© ${DateTime.now().year} Your Choices. ${tr('সর্বস্বত্ব সংরক্ষিত।', 'All rights reserved.')}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: lightGold, fontSize: 10),
          ),
        ),
      ],
    ),
  );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite, onTap, onAdd;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withOpacity(.3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Center(child: Text(product.image, style: const TextStyle(fontSize: 65))),
                Positioned(right: 3, top: 3, child: IconButton(onPressed: onFavorite, icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: gold))),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(6)),
                    child: Text(product.stock > 0 ? 'In Stock' : 'Sold Out', style: const TextStyle(fontSize: 10, color: lightGold)),
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Text('৳${product.price.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 16)),
                const SizedBox(width: 7),
                Text('৳${product.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: OutlinedButton(
              onPressed: product.stock > 0 ? onAdd : null,
              style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold)),
              child: const Text('ADD TO CART'),
            ),
          ),
        ],
      ),
    ),
  );
}

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onWishlist;
  final Function(Product, String, int) onAdd, onBuyNow;
  final Function(Product) onOpenProduct;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onWishlist,
    required this.onAdd,
    required this.onBuyNow,
    required this.onOpenProduct,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late String variation;
  String selectedSize = 'M';
  int quantity = 1;
  late bool favorite;

  @override
  void initState() {
    super.initState();
    variation = widget.product.variations.first;
    favorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final related = products.where((x) => x.category == p.category && x.id != p.id).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(.5))),
            child: Center(child: Text(p.image, style: const TextStyle(fontSize: 110))),
          ),
          const SizedBox(height: 15),
          Text(p.name, style: const TextStyle(fontSize: 23, color: gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 22, color: gold)),
              const SizedBox(width: 10),
              Text('৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(p.stock > 0 ? Icons.check_circle : Icons.cancel, color: p.stock > 0 ? Colors.green : Colors.red, size: 14),
                  const SizedBox(width: 4),
                  Text(p.stock > 0 ? 'In Stock' : 'Out of Stock', style: const TextStyle(color: lightGold, fontSize: 12)),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.star, color: gold, size: 14),
                  const SizedBox(width: 3),
                  Text('${p.rating} (Reviews)', style: const TextStyle(color: lightGold, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Row(
            children: [
              Icon(Icons.local_shipping_outlined, color: gold, size: 14),
              SizedBox(width: 5),
              Text('Estimated Delivery: 3–5 Business Days', style: TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 18),
          const SectionTitle('Choose Variation'),
          Wrap(
            spacing: 8,
            children: p.variations
                .map(
                  (v) => ChoiceChip(
                    label: Text(v),
                    selected: variation == v,
                    selectedColor: gold,
                    labelStyle: TextStyle(color: variation == v ? black : cream),
                    onSelected: (_) => setState(() => variation = v),
                  ),
                )
                .toList(),
          ),
          if (p.category == 'Fashion') ...[
            const SizedBox(height: 14),
            const SectionTitle('Choose Size'),
            Wrap(
              spacing: 8,
              children: ['S', 'M', 'L', 'XL', 'XXL', '3XL']
                  .map(
                    (size) => ChoiceChip(
                      label: Text(size),
                      selected: selectedSize == size,
                      selectedColor: gold,
                      labelStyle: TextStyle(color: selectedSize == size ? black : cream),
                      onSelected: (_) => setState(() => selectedSize = size),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          const SectionTitle('Quantity'),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => quantity = quantity > 1 ? quantity - 1 : 1),
                icon: const Icon(Icons.remove_circle_outline, color: gold),
              ),
              Text('$quantity', style: const TextStyle(fontSize: 18)),
              IconButton(
                onPressed: () => setState(() => quantity = quantity < p.stock ? quantity + 1 : quantity),
                icon: const Icon(Icons.add_circle_outline, color: gold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: goldButton(
                  'Add to Cart',
                  p.stock > 0 ? () => widget.onAdd(p, p.category == 'Fashion' ? '$variation / Size: $selectedSize' : variation, quantity) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: goldButton(
                  'BUY NOW',
                  p.stock > 0 ? () => widget.onBuyNow(p, p.category == 'Fashion' ? '$variation / Size: $selectedSize' : variation, quantity) : null,
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() {
                favorite = !favorite;
                widget.onWishlist();
              }),
              icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: gold),
              label: const Text('Add to Wishlist', style: TextStyle(color: lightGold)),
            ),
          ),
          const SizedBox(height: 4),
          const SectionTitle('Description'),
          Text(p.description),
          const SizedBox(height: 20),
          const SectionTitle('Customer Reviews & Ratings'),
          const Text('⭐ ⭐ ⭐ ⭐ ⭐  Customer rating preview (connect reviews API to store real reviews).'),
          const SizedBox(height: 20),
          const SectionTitle('Related Products'),
          if (related.isEmpty) const Text('No related products available.'),
          ...related.map(
            (x) => ListTile(
              tileColor: panel,
              leading: Text(x.image, style: const TextStyle(fontSize: 30)),
              title: Text(x.name),
              subtitle: Text('৳${x.price.toStringAsFixed(0)}'),
              trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 16),
              onTap: () => widget.onOpenProduct(x),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;
  const AuthPage({super.key, required this.onSuccess});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final identifier = TextEditingController(), password = TextEditingController();
  final name = TextEditingController(), email = TextEditingController(), mobile = TextEditingController(), confirm = TextEditingController(), otp = TextEditingController(), newPassword = TextEditingController();
  String mode = 'options';
  bool obscure = true, obscureConfirm = true;

  void message(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Widget field(TextEditingController c, String label, IconData icon, {bool secret = false, Widget? suffix}) => appInput(c, label, icon, obscure: secret, suffix: suffix);

  void login() {
    final value = identifier.text.trim(), pass = password.text;
    if (value.isEmpty || pass.isEmpty) {
      message('মোবাইল/ইমেইল ও পাসওয়ার্ড লিখুন।');
      return;
    }
    final a = DemoAccounts.login(value, pass);
    if (a == null) {
      message('অ্যাকাউন্ট পাওয়া যায়নি অথবা পাসওয়ার্ড ভুল।');
      return;
    }
    widget.onSuccess(a.name, a.email, a.mobile);
    Navigator.pop(context, true);
  }

  void startRegistration() {
    final n = name.text.trim(), e = email.text.trim().toLowerCase(), m = mobile.text.trim();
    if (n.isEmpty || e.isEmpty || m.isEmpty || password.text.isEmpty || confirm.text.isEmpty) {
      message('সব ঘর পূরণ করুন।');
      return;
    }
    if (!e.contains('@') || !e.contains('.')) {
      message('সঠিক ইমেইল লিখুন।');
      return;
    }
    if (m.length < 7) {
      message('সঠিক মোবাইল নম্বর লিখুন।');
      return;
    }
    if (password.text.length < 6) {
      message('পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।');
      return;
    }
    if (password.text != confirm.text) {
      message('দুটি পাসওয়ার্ড মিলছে না।');
      return;
    }
    if (DemoAccounts.accounts.containsKey(e)) {
      message('এই ইমেইল দিয়ে আগে অ্যাকাউন্ট খোলা হয়েছে।');
      return;
    }
    if (DemoAccounts.accounts.values.any((x) => x.mobile == m)) {
      message('এই মোবাইল নম্বর আগে ব্যবহার হয়েছে।');
      return;
    }
    otp.clear();
    setState(() => mode = 'registerOtp');
    message('Demo OTP: 123456');
  }

  void verifyRegistration() {
    if (otp.text.trim() != '123456') {
      message('ভুল OTP। Demo OTP হলো 123456।');
      return;
    }
    final a = DemoAccount(name.text.trim(), email.text.trim().toLowerCase(), mobile.text.trim(), password.text);
    DemoAccounts.accounts[a.email] = a;
    widget.onSuccess(a.name, a.email, a.mobile);
    Navigator.pop(context, true);
  }

  void sendResetOtp() {
    final a = DemoAccounts.find(identifier.text.trim());
    if (a == null) {
      message('এই মোবাইল/ইমেইলে কোনো Demo account পাওয়া যায়নি।');
      return;
    }
    otp.clear();
    setState(() => mode = 'resetOtp');
    message('Demo OTP: 123456');
  }

  void resetPassword() {
    if (otp.text.trim() != '123456') {
      message('ভুল OTP। Demo OTP হলো 123456।');
      return;
    }
    if (newPassword.text.length < 6) {
      message('নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।');
      return;
    }
    final a = DemoAccounts.find(identifier.text.trim());
    if (a == null) return;
    a.password = newPassword.text;
    message('Password updated. Please sign in.');
    setState(() => mode = 'login');
  }

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    name.dispose();
    email.dispose();
    mobile.dispose();
    confirm.dispose();
    otp.dispose();
    newPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = mode == 'register'
        ? 'Create Your Account'
        : mode == 'registerOtp' || mode == 'resetOtp'
            ? 'OTP Verification'
            : mode == 'forgot'
                ? 'Forgot Password'
                : mode == 'login'
                    ? 'Login to Your Account'
                    : 'Welcome to Your Choices';

    return Scaffold(
      backgroundColor: black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Container(
                key: ValueKey(mode),
                width: 520,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withOpacity(.55))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.workspace_premium, color: gold, size: 58),
                    const SizedBox(height: 10),
                    const Text('YOUR CHOICES', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 23, letterSpacing: 2, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 7),
                    Text(title, textAlign: TextAlign.center, style: const TextStyle(color: lightGold, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    if (mode == 'options') ...[
                      const Text('Sign in to your account or create a new account.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 20),
                      goldButton('SIGN IN / LOGIN', () => setState(() => mode = 'login')),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => setState(() => mode = 'register'),
                        style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold), padding: const EdgeInsets.symmetric(vertical: 15)),
                        child: const Text('CREATE ACCOUNT / SIGN UP'),
                      ),
                    ] else if (mode == 'login') ...[
                      field(identifier, 'Mobile Number or Email', Icons.person_outline),
                      field(
                        password,
                        'Password',
                        Icons.lock_outline,
                        secret: obscure,
                        suffix: IconButton(
                          onPressed: () => setState(() => obscure = !obscure),
                          icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: gold),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => setState(() => mode = 'forgot'),
                          child: const Text('Forgot Password?', style: TextStyle(color: lightGold)),
                        ),
                      ),
                      goldButton('SIGN IN', login),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => setState(() => mode = 'register'),
                        child: const Text('CREATE A NEW ACCOUNT', style: TextStyle(color: lightGold, fontWeight: FontWeight.bold)),
                      ),
                    ] else if (mode == 'register') ...[
                      field(name, 'Full Name', Icons.person_outline),
                      field(mobile, 'Mobile Number', Icons.phone_outlined),
                      field(email, 'Email Address', Icons.email_outlined),
                      field(password, 'Password', Icons.lock_outline, secret: obscure),
                      field(confirm, 'Confirm Password', Icons.lock_reset, secret: obscureConfirm),
                      const SizedBox(height: 8),
                      goldButton('CONTINUE TO OTP', startRegistration),
                      TextButton(
                        onPressed: () => setState(() => mode = 'login'),
                        child: const Text('ALREADY HAVE AN ACCOUNT? SIGN IN', style: TextStyle(color: lightGold)),
                      ),
                    ] else if (mode == 'registerOtp') ...[
                      const Text('Demo verification code: 123456', textAlign: TextAlign.center, style: TextStyle(color: lightGold)),
                      field(otp, '6 Digit OTP Code', Icons.verified_user),
                      goldButton('VERIFY OTP & CREATE ACCOUNT', verifyRegistration),
                      TextButton(onPressed: () => setState(() => mode = 'register'), child: const Text('GO BACK', style: TextStyle(color: lightGold))),
                    ] else if (mode == 'forgot') ...[
                      const Text('Enter your registered mobile number or email.', style: TextStyle(color: Colors.white70)),
                      field(identifier, 'Mobile Number or Email', Icons.person_outline),
                      goldButton('SEND OTP', sendResetOtp),
                      TextButton(onPressed: () => setState(() => mode = 'login'), child: const Text('BACK TO SIGN IN', style: TextStyle(color: lightGold))),
                    ] else if (mode == 'resetOtp') ...[
                      const Text('Demo verification code: 123456', textAlign: TextAlign.center, style: TextStyle(color: lightGold)),
                      field(otp, 'OTP Code', Icons.verified_user),
                      field(newPassword, 'New Password', Icons.lock_reset, secret: true),
                      goldButton('VERIFY & RESET PASSWORD', resetPassword),
                      TextButton(onPressed: () => setState(() => mode = 'forgot'), child: const Text('GO BACK', style: TextStyle(color: lightGold))),
                    ],
                    const SizedBox(height: 12),
                    const Text(
                      'Demo only: OTP code is 123456. Real SMS/email verification requires Laravel API integration.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                    if (mode != 'options')
                      TextButton(onPressed: () => setState(() => mode = 'options'), child: const Text('BACK', style: TextStyle(color: lightGold))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  final List<CartItem> items;
  final String customerName, customerPhone;
  final List<String> addresses;
  final String initialAddress;
  final Function(String) onSaveAddress;
  final Function(String, String, double, String, String) onPlaceOrder;

  const CheckoutPage({
    super.key,
    required this.items,
    required this.customerName,
    required this.customerPhone,
    required this.addresses,
    required this.initialAddress,
    required this.onSaveAddress,
    required this.onPlaceOrder,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late List<String> saved;
  late String selected;
  late TextEditingController address, name, phone;
  final note = TextEditingController();
  int step = 0;
  bool submitting = false;
  String delivery = 'Standard Delivery', payment = 'Cash on Delivery';

  double get subtotal => widget.items.fold(0, (s, e) => s + e.product.price * e.quantity);
  double get shipping => delivery == 'Standard Delivery' ? 80 : 150;
  double get total => subtotal + shipping;

  @override
  void initState() {
    super.initState();
    saved = List.from(widget.addresses);
    selected = widget.initialAddress;
    address = TextEditingController(text: selected);
    name = TextEditingController(text: widget.customerName);
    phone = TextEditingController(text: widget.customerPhone);
  }

  void saveAddress() {
    final a = address.text.trim();
    if (a.isEmpty) return;
    setState(() {
      if (!saved.contains(a)) saved.add(a);
      selected = a;
    });
    widget.onSaveAddress(a);
  }

  void nextToPayment() {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete name, mobile number and delivery address.')));
      return;
    }
    saveAddress();
    setState(() => step = 1);
  }

  void nextToReview() => setState(() => step = 2);

  void confirm() {
    if (submitting) return;
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) return;
    setState(() => submitting = true);
    widget.onPlaceOrder(address.text.trim(), note.text.trim(), total, payment, delivery);
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    address.dispose();
    name.dispose();
    phone.dispose();
    note.dispose();
    super.dispose();
  }

  Widget heading(String t) => Padding(padding: const EdgeInsets.only(bottom: 10, top: 8), child: SectionTitle(t));

  Widget summary() => Card(
    color: panel,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          ...widget.items.map(
            (e) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(e.product.image, style: const TextStyle(fontSize: 27)),
              title: Text(e.product.name),
              subtitle: Text('${e.variation} • Qty: ${e.quantity}'),
              trailing: Text('৳${(e.product.price * e.quantity).round()}', style: const TextStyle(color: gold)),
            ),
          ),
          const Divider(color: gold),
          summaryRow('Subtotal', subtotal),
          summaryRow('Delivery', shipping),
          const Divider(color: gold),
          summaryRow('Total', total, bold: true),
        ],
      ),
    ),
  );

  Widget summaryRow(String label, double value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text('৳${value.toStringAsFixed(0)}', style: TextStyle(color: gold, fontSize: bold ? 20 : 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(step == 0 ? 'Checkout' : step == 1 ? 'Payment Options' : 'Review Your Order'),
      leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => step == 0 ? Navigator.pop(context) : setState(() => step--)),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            for (int i = 0; i < 3; i++)
              Expanded(
                child: Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(color: i <= step ? gold : Colors.white24, borderRadius: BorderRadius.circular(5)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (step == 0) ...[
          heading('Customer Information'),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name *', prefixIcon: Icon(Icons.person_outline, color: gold))),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number *', prefixIcon: Icon(Icons.phone_outlined, color: gold))),
          const SizedBox(height: 14),
          heading('Delivery Address'),
          if (saved.isNotEmpty)
            ...saved.map(
              (a) => RadioListTile<String>(
                value: a,
                groupValue: selected,
                activeColor: gold,
                title: Text(a),
                onChanged: (v) {
                  setState(() {
                    selected = v ?? '';
                    address.text = selected;
                  });
                },
              ),
            ),
          TextField(
            controller: address,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Full Delivery Address *', hintText: 'House, road, area, thana, district', prefixIcon: Icon(Icons.location_on_outlined, color: gold)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: saveAddress, child: const Text('SAVE ADDRESS', style: TextStyle(color: lightGold))),
          ),
          heading('Customer Note (Optional)'),
          TextField(controller: note, maxLines: 3, decoration: const InputDecoration(hintText: 'Any special instructions for your order?')),
          heading('Shipping / Delivery Method'),
          RadioListTile<String>(
            value: 'Standard Delivery',
            groupValue: delivery,
            activeColor: gold,
            title: const Text('Standard Delivery'),
            subtitle: const Text('৳80'),
            onChanged: (v) => setState(() => delivery = v!),
          ),
          RadioListTile<String>(
            value: 'Express Delivery',
            groupValue: delivery,
            activeColor: gold,
            title: const Text('Express Delivery'),
            subtitle: const Text('৳150'),
            onChanged: (v) => setState(() => delivery = v!),
          ),
          heading('Order Summary'),
          summary(),
          const SizedBox(height: 16),
          goldButton('PROCEED TO PAYMENT', nextToPayment),
        ] else if (step == 1) ...[
          heading('Select Payment Method'),
          for (final method in ['Cash on Delivery', 'bKash', 'Nagad', 'Debit / Credit Card'])
            RadioListTile<String>(value: method, groupValue: payment, activeColor: gold, title: Text(method), onChanged: (v) => setState(() => payment = v!)),
          const SizedBox(height: 10),
          summary(),
          const SizedBox(height: 16),
          goldButton('CONFIRM YOUR PAYMENT', nextToReview),
        ] else ...[
          heading('Review Your Order'),
          summary(),
          Card(
            color: panel,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Customer Details'),
                  const SizedBox(height: 8),
                  Text('Name: ${name.text}'),
                  Text('Mobile: ${phone.text}'),
                  Text('Address: ${address.text}'),
                  Text('Note: ${note.text.isEmpty ? 'No note' : note.text}'),
                  const Divider(color: gold),
                  const SectionTitle('Delivery & Payment'),
                  Text('Delivery: $delivery'),
                  Text('Payment: $payment'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          goldButton(submitting ? 'PLEASE WAIT...' : 'CONFIRM YOUR ORDER', submitting ? null : confirm),
        ],
        const SizedBox(height: 14),
        const Text(
          'Demo checkout only. Real order processing and payment require backend/API integration.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 10),
        ),
      ],
    ),
  );
}

class OrdersPage extends StatelessWidget {
  final List<ShopOrder> orders;
  final bool showAppBar;
  const OrdersPage({super.key, required this.orders, this.showAppBar = true});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: showAppBar ? AppBar(title: const Text('My Orders')) : null,
    body: orders.isEmpty
        ? const EmptyPage(icon: Icons.receipt_long, title: 'No orders yet', subtitle: 'Your orders will appear here.')
        : ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: orders.length,
            itemBuilder: (_, i) {
              final o = orders[i];
              return Card(
                color: panel,
                child: ExpansionTile(
                  iconColor: gold,
                  collapsedIconColor: gold,
                  title: Text(o.id, style: const TextStyle(color: gold)),
                  subtitle: Text('${o.date} • ${o.status} • ৳${o.total.toStringAsFixed(0)}'),
                  children: [
                    ...o.items.map((e) => ListTile(title: Text(e))),
                    ListTile(leading: const Icon(Icons.location_on, color: gold), title: Text(o.address)),
                    ListTile(leading: const Icon(Icons.payment, color: gold), title: Text(o.payment)),
                    ListTile(leading: const Icon(Icons.local_shipping, color: gold), title: Text(o.delivery)),
                    if (o.note.isNotEmpty) ListTile(leading: const Icon(Icons.note_alt_outlined, color: gold), title: Text(o.note)),
                    const ListTile(title: Text('Tracking status: Pending')),
                  ],
                ),
              );
            },
          ),
  );
}

class CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onMinus, onPlus;
  const CartTile({super.key, required this.item, required this.onMinus, required this.onPlus});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      child: ListTile(
        leading: Text(item.product.image, style: const TextStyle(fontSize: 32)),
        title: Text(item.product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.variation} • ৳${item.product.price.toStringAsFixed(0)}'),
            Row(
              children: [
                IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline, color: gold)),
                Text('${item.quantity}'),
                IconButton(onPressed: onPlus, icon: const Icon(Icons.add_circle_outline, color: gold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Customer Support')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Your Choices Support\n\nConnect your WhatsApp Business number, email and support API here.', textAlign: TextAlign.center),
      ),
    ),
  );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About Your Choices')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Discover quality products at affordable prices with easy ordering and reliable home delivery across Bangladesh.', textAlign: TextAlign.center),
      ),
    ),
  );
}

class AddressInfoPage extends StatelessWidget {
  const AddressInfoPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manage Addresses')),
    body: const Center(child: Text('Saved addresses are managed during Checkout in this demo.')),
  );
}

class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const EmptyPage({super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: gold, size: 65),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold));
}

Widget appInput(TextEditingController c, String label, IconData icon, {bool obscure = false, Widget? suffix}) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: TextField(
    controller: c,
    obscureText: obscure,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: gold),
      suffixIcon: suffix,
      filled: true,
      fillColor: black,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: gold.withOpacity(.35))),
    ),
  ),
);

Widget goldButton(String label, VoidCallback? onPressed) => SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: gold,
      foregroundColor: black,
      disabledBackgroundColor: Colors.grey,
      padding: const EdgeInsets.symmetric(vertical: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
  ),
);
