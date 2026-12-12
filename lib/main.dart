
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const white = Colors.white;

const shopEmail = 'yourchoices.shop1@gmail.com';
const shopPhone = '+966542433967';
const shopWhatsApp = '01906359783';
const shopAddress = 'Mohipal, Feni-3900, Bangladesh';

final ValueNotifier<bool> isBangla = ValueNotifier<bool>(true);

String tr(String bn, String en) => isBangla.value ? bn : en;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  isBangla.value = prefs.getBool('isBangla') ?? true;
  runApp(const YourChoicesApp());
}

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

const products = <Product>[
  Product(
    id: 1,
    name: 'Premium Smart Watch',
    category: 'Watches',
    price: 1850,
    oldPrice: 2400,
    image: '⌚',
    description: 'প্রিমিয়াম ডিজাইনের স্মার্ট ওয়াচ।',
    variations: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    id: 2,
    name: 'Wireless Bluetooth Earbuds',
    category: 'Electronics',
    price: 1250,
    oldPrice: 1650,
    image: '🎧',
    description: 'পরিষ্কার সাউন্ড ও আরামদায়ক ওয়্যারলেস ইয়ারবাডস।',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 3,
    name: 'Luxury Handbag',
    category: 'Fashion',
    price: 2200,
    oldPrice: 2800,
    image: '👜',
    description: 'প্রতিদিনের ব্যবহার ও বিশেষ অনুষ্ঠানের জন্য সুন্দর ব্যাগ।',
    variations: ['Black', 'Brown', 'Cream'],
  ),
  Product(
    id: 4,
    name: 'Skin Care Beauty Set',
    category: 'Beauty',
    price: 1550,
    oldPrice: 1900,
    image: '🧴',
    description: 'আপনার প্রতিদিনের স্কিন কেয়ারের জন্য বিউটি সেট।',
    variations: ['Set A', 'Set B'],
  ),
  Product(
    id: 5,
    name: 'Fast Charging Adapter',
    category: 'Electronics',
    price: 650,
    oldPrice: 850,
    image: '🔌',
    description: 'কমপ্যাক্ট ফাস্ট চার্জিং অ্যাডাপ্টার।',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 6,
    name: 'Classic Sunglasses',
    category: 'Fashion',
    price: 950,
    oldPrice: 1250,
    image: '🕶️',
    description: 'ক্লাসিক ও আধুনিক ডিজাইনের সানগ্লাস।',
    variations: ['Black', 'Brown'],
  ),
  Product(
    id: 7,
    name: 'Wireless Headphones',
    category: 'Electronics',
    price: 1750,
    oldPrice: 2200,
    image: '🎧',
    description: 'মিউজিক ও কলের জন্য ওয়্যারলেস হেডফোন।',
    variations: ['Black', 'Blue'],
  ),
  Product(
    id: 8,
    name: 'Elegant Ladies Watch',
    category: 'Watches',
    price: 1450,
    oldPrice: 1850,
    image: '⌚',
    description: 'এলিগেন্ট ও প্রিমিয়াম লেডিস ওয়াচ।',
    variations: ['Gold', 'Silver'],
  ),
];

class CartItem {
  final Product product;
  final String variation;
  int quantity;

  CartItem(this.product, this.variation, this.quantity);

  CartItem copy() => CartItem(product, variation, quantity);
}

class ShopOrder {
  final String id, date, address, status, payment, note;
  final double total, delivery;
  final List<String> items;

  ShopOrder({
    required this.id,
    required this.date,
    required this.address,
    required this.status,
    required this.payment,
    required this.total,
    required this.delivery,
    required this.note,
    required this.items,
  });
}

class DemoAccount {
  final String name, email, mobile, password;

  DemoAccount(this.name, this.email, this.mobile, this.password);
}

class DemoAccounts {
  static final Map<String, DemoAccount> accounts = {};

  static DemoAccount? login(String email, String password) {
    final account = accounts[email.trim().toLowerCase()];
    if (account != null && account.password == password) {
      return account;
    }
    return null;
  }
}

class YourChoicesApp extends StatelessWidget {
  const YourChoicesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isBangla,
      builder: (context, bangla, child) {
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
              backgroundColor: white,
              foregroundColor: black,
              elevation: 0,
            ),
            useMaterial3: true,
          ),
          home: const StorePage(),
        );
      },
    );
  }
}

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  bool loggedIn = false;
  String customerName = '';
  String customerEmail = '';
  String customerPhone = '';

  final List<CartItem> cart = [];
  final Set<int> wishlist = {};
  final List<ShopOrder> orders = [];
  final List<String> addresses = [];

  String defaultAddress = '';
  int tab = 0;

  int get cartCount =>
      cart.fold(0, (sum, item) => sum + item.quantity);

  void addToCart(Product product, String variation, int quantity) {
    final index = cart.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.variation == variation,
    );

    setState(() {
      if (index >= 0) {
        cart[index].quantity += quantity;
      } else {
        cart.add(CartItem(product, variation, quantity));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('কার্টে যোগ হয়েছে', 'Added to cart'))),
    );
  }

  void changeQty(int index, int amount) {
    setState(() {
      cart[index].quantity += amount;
      if (cart[index].quantity <= 0) {
        cart.removeAt(index);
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

  void signIn(String name, String email, String phone) {
    setState(() {
      loggedIn = true;
      customerName = name;
      customerEmail = email;
      customerPhone = phone;
    });
  }

  void signOut() {
    setState(() {
      loggedIn = false;
      customerName = '';
      customerEmail = '';
      customerPhone = '';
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

  Future<void> openCheckout(
    List<CartItem> source, {
    bool fromCart = false,
  }) async {
    if (source.isEmpty) return;

    if (!loggedIn) {
      final ok = await requestLogin();
      if (!ok || !mounted) return;
    }

    final checkoutItems = source.map((e) => e.copy()).toList();

    if (!mounted) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          items: checkoutItems,
          onContinue: (items) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ShippingPaymentPage(
                  items: items,
                  addresses: addresses,
                  initialAddress: defaultAddress,
                  onSaveAddress: (address) {
                    setState(() {
                      if (!addresses.contains(address)) {
                        addresses.add(address);
                      }
                      defaultAddress = address;
                    });
                  },
                  onPlaceOrder: (address, total, delivery, payment, note) {
                    setState(() {
                      orders.insert(
                        0,
                        ShopOrder(
                          id: 'YC${DateTime.now().millisecondsSinceEpoch}',
                          date: DateTime.now()
                              .toString()
                              .substring(0, 16),
                          address: address,
                          status: 'Pending',
                          payment: payment,
                          total: total,
                          delivery: delivery,
                          note: note,
                          items: items
                              .map(
                                (e) =>
                                    '${e.product.name} (${e.variation}) × ${e.quantity}',
                              )
                              .toList(),
                        ),
                      );

                      if (fromCart) {
                        cart.clear();
                      }
                    });

                    Navigator.pop(context);
                    Navigator.pop(context, true);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('অর্ডার সফলভাবে সম্পন্ন হয়েছে!', 'Order placed successfully!')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          homePage(),
          cartPage(),
          wishlistPage(),
          accountPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withOpacity(.18),
        selectedIndex: tab,
        onDestinationSelected: (index) {
          setState(() => tab = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            label: tr('হোম', 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_cart_outlined),
            label: tr('কার্ট', 'Cart'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            label: tr('উইশলিস্ট', 'Wishlist'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: tr('প্রোফাইল', 'Profile'),
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return HomeContent(
      cartCount: cartCount,
      loggedIn: loggedIn,
      onCart: () => setState(() => tab = 1),
      onProfile: () => setState(() => tab = 3),
      wishlist: wishlist,
      onWishlist: toggleWishlist,
      onAdd: addToCart,
      onBuyNow: (p, v, q) {
        openCheckout([CartItem(p, v, q)]);
      },
    );
  }

  Widget cartPage() {
    if (cart.isEmpty) {
      return EmptyPage(
        icon: Icons.shopping_cart_outlined,
        title: tr('আপনার কার্ট খালি', 'Your cart is empty'),
        subtitle: tr('পণ্য যোগ করলে এখানে দেখতে পাবেন।', 'Add products to see them here.'),
      );
    }

    final total = cart.fold<double>(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('শপিং কার্ট', 'Shopping Cart')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          ...List.generate(
            cart.length,
            (i) => CartTile(
              item: cart[i],
              onMinus: () => changeQty(i, -1),
              onPlus: () => changeQty(i, 1),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            'Subtotal: ৳${total.toStringAsFixed(0)}',
            style: const TextStyle(color: gold, fontSize: 20),
          ),
          goldButton(
            tr('Checkout করুন', 'Proceed to Checkout'),
            () => openCheckout(cart, fromCart: true),
          ),
        ],
      ),
    );
  }

  Widget wishlistPage() {
    final saved = products
        .where((p) => wishlist.contains(p.id))
        .toList();

    if (saved.isEmpty) {
      return EmptyPage(
        icon: Icons.favorite_border,
        title: tr('উইশলিস্ট খালি', 'Your wishlist is empty'),
        subtitle: tr('পছন্দের পণ্য এখানে সংরক্ষণ করুন।', 'Save products you like here.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(tr('উইশলিস্ট', 'Wishlist'))),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: saved.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: .70,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (_, i) => ProductCard(
          product: saved[i],
          isFavorite: true,
          onFavorite: () => toggleWishlist(saved[i]),
          onTap: () => openDetails(saved[i]),
          onAdd: () => addToCart(
            saved[i],
            saved[i].variations.first,
            1,
          ),
        ),
      ),
    );
  }

  void openDetails(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          isFavorite: wishlist.contains(product.id),
          onWishlist: () => toggleWishlist(product),
          onAdd: addToCart,
          onBuyNow: (p, v, q) {
            openCheckout([CartItem(p, v, q)]);
          },
          onOpenProduct: openDetails,
        ),
      ),
    );
  }

  Widget accountPage() {
    return Scaffold(
      appBar: AppBar(title: Text(tr('আমার প্রোফাইল', 'My Profile'))),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Icon(Icons.account_circle, color: gold, size: 75),
          Center(
            child: Text(
              loggedIn ? customerName : tr('Welcome Guest', 'Welcome Guest'),
              style: const TextStyle(color: gold, fontSize: 22),
            ),
          ),
          if (loggedIn) ...[
            ListTile(
              leading: const Icon(Icons.email, color: gold),
              title: Text(customerEmail),
              subtitle: Text(customerPhone),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: gold),
              title: Text(tr('আমার অর্ডার', 'My Orders')),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrdersPage(orders: orders),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: gold),
              title: Text(tr('ঠিকানা', 'Manage Addresses')),
              subtitle: Text(
                addresses.isEmpty
                    ? tr('এখনো ঠিকানা যোগ করা হয়নি', 'No saved address')
                    : '${addresses.length} saved',
              ),
            ),
            goldButton(
              tr('লগ আউট', 'Logout'),
              signOut,
            ),
          ] else ...[
            goldButton(
              tr('Login / Register', 'Login / Register'),
              () => requestLogin(),
            ),
          ],
          const Divider(color: gold),
          ListTile(
            leading: const Icon(Icons.language, color: gold),
            title: Text(tr('ভাষা পরিবর্তন', 'Change Language')),
            subtitle: Text(isBangla.value ? 'বাংলা' : 'English'),
            onTap: changeLanguage,
          ),
          ListTile(
            leading: const Icon(Icons.support_agent, color: gold),
            title: Text(tr('কাস্টমার সাপোর্ট', 'Customer Support')),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SupportPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: gold),
            title: Text(tr('আমাদের সম্পর্কে', 'About Us')),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutPage()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> changeLanguage() async {
    final choice = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: panel,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language, color: gold),
              title: const Text('বাংলা'),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              leading: const Icon(Icons.language, color: gold),
              title: const Text('English'),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );

    if (choice != null) {
      isBangla.value = choice;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isBangla', choice);
    }
  }
}

class HomeContent extends StatefulWidget {
  final int cartCount;
  final bool loggedIn;
  final VoidCallback onCart, onProfile;
  final Set<int> wishlist;
  final Function(Product) onWishlist;
  final Function(Product, String, int) onAdd;
  final Function(Product, String, int) onBuyNow;

  const HomeContent({
    super.key,
    required this.cartCount,
    required this.loggedIn,
    required this.onCart,
    required this.onProfile,
    required this.wishlist,
    required this.onWishlist,
    required this.onAdd,
    required this.onBuyNow,
  });

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String category = 'All';
  String search = '';
  double maxPrice = 5000;

  @override
  Widget build(BuildContext context) {
    final shown = products.where((p) {
      return (category == 'All' || p.category == category) &&
          p.name.toLowerCase().contains(search.toLowerCase()) &&
          p.price <= maxPrice;
    }).toList();

    return Scaffold(
      backgroundColor: black,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: white,
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR CHOICES',
                                style: TextStyle(
                                  color: black,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                              Text(
                                'Quality • Style • Value',
                                style: TextStyle(
                                  color: Color(0xFF8B6D19),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onCart,
                          icon: Badge(
                            label: Text('${widget.cartCount}'),
                            isLabelVisible: widget.cartCount > 0,
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: black,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onProfile,
                          icon: const Icon(
                            Icons.person_outline,
                            color: black,
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      onChanged: (v) => setState(() => search = v),
                      style: const TextStyle(color: black),
                      decoration: InputDecoration(
                        hintText: tr('পণ্য খুঁজুন...', 'Search products...'),
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.search, color: gold),
                        filled: true,
                        fillColor: const Color(0xFFF4F4F4),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        menuButton(tr('ক্যাটাগরি', 'Categories'), () {
                          setState(() => category = 'All');
                        }),
                        menuButton(tr('হোম', 'Home'), () {
                          setState(() => category = 'All');
                        }),
                        menuButton(tr('শপ', 'Shop'), () {
                          setState(() => category = 'All');
                        }),
                        menuButton(tr('অফার', 'Offers'), () {
                          setState(() => maxPrice = 1500);
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(14),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF30250D),
                          Color(0xFF100F0B),
                        ],
                      ),
                      border: Border.all(color: gold.withOpacity(.7)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DISCOVER YOUR STYLE',
                          style: TextStyle(
                            color: lightGold,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Luxury Shopping',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: gold,
                          ),
                        ),
                        Text(
                          'Quality Products • Easy Ordering • Reliable Delivery',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionTitle(tr('ক্যাটাগরি অনুযায়ী শপ করুন', 'Shop by Category')),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 43,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        'All',
                        'Electronics',
                        'Fashion',
                        'Watches',
                        'Beauty',
                      ].map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: category == c,
                            selectedColor: gold,
                            labelStyle: TextStyle(
                              color: category == c ? black : white,
                            ),
                            onSelected: (_) => setState(() => category = c),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionTitle(tr('সর্বোচ্চ মূল্য ফিল্টার', 'Maximum Price Filter')),
                  Slider(
                    value: maxPrice,
                    min: 500,
                    max: 5000,
                    divisions: 9,
                    activeColor: gold,
                    label: '৳${maxPrice.round()}',
                    onChanged: (v) => setState(() => maxPrice = v),
                  ),
                  SectionTitle(tr('জনপ্রিয় পণ্য', 'Featured Products')),
                  const SizedBox(height: 12),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final p = shown[i];
                    return ProductCard(
                      product: p,
                      isFavorite: widget.wishlist.contains(p.id),
                      onFavorite: () => widget.onWishlist(p),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsPage(
                            product: p,
                            isFavorite: widget.wishlist.contains(p.id),
                            onWishlist: () => widget.onWishlist(p),
                            onAdd: widget.onAdd,
                            onBuyNow: widget.onBuyNow,
                            onOpenProduct: (x) {},
                          ),
                        ),
                      ),
                      onAdd: () => widget.onAdd(
                        p,
                        p.variations.first,
                        1,
                      ),
                    );
                  },
                  childCount: shown.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .69,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 22),
                child: YourChoicesFooter(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuButton(String title, VoidCallback action) {
    return TextButton(
      onPressed: action,
      child: Text(
        title,
        style: const TextStyle(
          color: black,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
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
  Widget build(BuildContext context) {
    final discount =
        ((product.oldPrice - product.price) / product.oldPrice * 100).round();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold.withOpacity(.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    top: 2,
                    right: 2,
                    child: IconButton(
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: gold,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '$discount% OFF',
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
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: Row(
                children: [
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '৳${product.oldPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: OutlinedButton(
                onPressed: product.stock > 0 ? onAdd : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: gold,
                  side: const BorderSide(color: gold),
                ),
                child: Text(tr('কার্টে যোগ করুন', 'ADD TO CART')),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
  int quantity = 1;
  late bool favorite;
  int galleryIndex = 0;

  @override
  void initState() {
    super.initState();
    variation = widget.product.variations.first;
    favorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final related = products
        .where((x) => x.category == p.category && x.id != p.id)
        .toList();

    final discount =
        ((p.oldPrice - p.price) / p.oldPrice * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('প্রোডাক্ট ডিটেইলস', 'Product Details')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Container(
            height: 245,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold.withOpacity(.5)),
            ),
            child: Center(
              child: Text(
                p.image,
                style: TextStyle(fontSize: 110 + galleryIndex.toDouble()),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 65,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: List.generate(
                p.variations.length.clamp(1, 5),
                (i) => GestureDetector(
                  onTap: () => setState(() => galleryIndex = i),
                  child: Container(
                    width: 65,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: panel,
                      border: Border.all(
                        color: galleryIndex == i ? gold : Colors.grey,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        p.image,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            p.name,
            style: const TextStyle(
              color: gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '৳${p.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 24,
                  color: gold,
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(5),
                color: Colors.red.shade900,
                child: Text('$discount% OFF'),
              ),
            ],
          ),
          Text(
            '⭐ ${p.rating}  •  ${tr('স্টকে আছে', 'In Stock')} - ${p.stock} ${tr('পিস', 'Pieces')}',
            style: const TextStyle(color: lightGold),
          ),
          const SizedBox(height: 5),
          Text(
            tr(
              'আনুমানিক ডেলিভারি: ২–৫ দিন',
              'Estimated Delivery: 2–5 Days',
            ),
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          SectionTitle(tr('কালার / মডেল নির্বাচন', 'Choose Variation')),
          Wrap(
            spacing: 8,
            children: p.variations.map((v) {
              return ChoiceChip(
                label: Text(v),
                selected: variation == v,
                selectedColor: gold,
                labelStyle: TextStyle(
                  color: variation == v ? black : white,
                ),
                onSelected: (_) => setState(() {
                  variation = v;
                  galleryIndex = 0;
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SectionTitle(tr('পরিমাণ', 'Quantity')),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() {
                  if (quantity > 1) quantity--;
                }),
                icon: const Icon(Icons.remove_circle_outline, color: gold),
              ),
              Text('$quantity', style: const TextStyle(fontSize: 19)),
              IconButton(
                onPressed: () => setState(() {
                  if (quantity < p.stock) quantity++;
                }),
                icon: const Icon(Icons.add_circle_outline, color: gold),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: goldButton(
                  tr('কার্টে যোগ করুন', 'Add to Cart'),
                  p.stock > 0
                      ? () => widget.onAdd(p, variation, quantity)
                      : null,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: goldButton(
                  'BUY NOW',
                  p.stock > 0
                      ? () => widget.onBuyNow(p, variation, quantity)
                      : null,
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() => favorite = !favorite);
                widget.onWishlist();
              },
              icon: Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                color: gold,
              ),
              label: Text(
                tr('উইশলিস্টে রাখুন', 'Add to Wishlist'),
                style: const TextStyle(color: lightGold),
              ),
            ),
          ),
          const Divider(color: gold),
          LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionTitle(tr('বিবরণ', 'Description')),
                        const SizedBox(height: 8),
                        Text(p.description),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionTitle(tr('কাস্টমার রিভিউ', 'Customer Reviews')),
                        const SizedBox(height: 8),
                        const Text('⭐ ⭐ ⭐ ⭐ ⭐'),
                        Text(
                          tr(
                            'কাস্টমার রিভিউ ডেমো প্রিভিউ।',
                            'Customer review demo preview.',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          SectionTitle(tr('রিলেটেড প্রোডাক্টস', 'Related Products')),
          ...related.map(
            (x) => ListTile(
              tileColor: panel,
              leading: Text(x.image, style: const TextStyle(fontSize: 30)),
              title: Text(x.name),
              subtitle: Text('৳${x.price.toStringAsFixed(0)}'),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 16,
              ),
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
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void login() {
    final e = email.text.trim().toLowerCase();
    final p = password.text;

    final account = DemoAccounts.login(e, p);

    if (account == null) {
      message(
        tr(
          'অ্যাকাউন্ট পাওয়া যায়নি অথবা পাসওয়ার্ড ভুল।',
          'Account not found or password is incorrect.',
        ),
      );
      return;
    }

    widget.onSuccess(account.name, account.email, account.mobile);
    Navigator.pop(context, true);
  }

  Future<void> register() async {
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

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('লগইন', 'Login'))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withOpacity(.5)),
            ),
            child: Column(
              children: [
                const Icon(Icons.workspace_premium, color: gold, size: 65),
                const SizedBox(height: 10),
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
                appInput(email, 'Email Address', Icons.email_outlined),
                appInput(
                  password,
                  'Password',
                  Icons.lock_outline,
                  obscure: obscure,
                  suffix: IconButton(
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(
                      obscure ? Icons.visibility : Icons.visibility_off,
                      color: gold,
                    ),
                  ),
                ),
                goldButton('LOGIN', login),
                const SizedBox(height: 10),
                Text(tr('নতুন অ্যাকাউন্ট?', 'New account?')),
                TextButton(
                  onPressed: register,
                  child: Text(
                    tr('নতুন অ্যাকাউন্ট খুলুন', 'CREATE ACCOUNT'),
                    style: const TextStyle(color: lightGold),
                  ),
                ),
                const Text(
                  'Demo OTP: 123456. Real OTP requires Laravel API.',
                  textAlign: TextAlign.center,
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
  final confirm = TextEditingController();
  final otp = TextEditingController();

  bool otpStep = false;

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void continueRegistration() {
    final n = name.text.trim();
    final e = email.text.trim().toLowerCase();
    final m = mobile.text.trim();

    if (n.isEmpty ||
        e.isEmpty ||
        m.isEmpty ||
        password.text.isEmpty ||
        confirm.text.isEmpty) {
      message('সব ঘর পূরণ করুন।');
      return;
    }

    if (!e.contains('@') || !e.contains('.')) {
      message('সঠিক ইমেইল লিখুন।');
      return;
    }

    if (password.text.length < 6) {
      message('পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।');
      return;
    }

    if (password.text != confirm.text) {
      message('দুটি পাসওয়ার্ড মিলছে না।');
      return;
    }

    if (DemoAccounts.accounts.containsKey(e)) {
      message('এই ইমেইল আগে নিবন্ধিত হয়েছে।');
      return;
    }

    setState(() => otpStep = true);
    message('Demo OTP: 123456');
  }

  void verifyOtp() {
    if (otp.text.trim() != '123456') {
      message('ভুল OTP। Demo OTP হলো 123456।');
      return;
    }

    final e = email.text.trim().toLowerCase();

    final account = DemoAccount(
      name.text.trim(),
      e,
      mobile.text.trim(),
      password.text,
    );

    DemoAccounts.accounts[e] = account;
    widget.onSuccess(account.name, account.email, account.mobile);
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    mobile.dispose();
    password.dispose();
    confirm.dispose();
    otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(otpStep ? 'OTP Verification' : 'Registration'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(Icons.workspace_premium, color: gold, size: 65),
          const Center(
            child: Text(
              'YOUR CHOICES',
              style: TextStyle(color: gold, fontSize: 22),
            ),
          ),
          const SizedBox(height: 20),
          if (!otpStep) ...[
            appInput(name, 'Full Name', Icons.person_outline),
            appInput(email, 'Email Address', Icons.email_outlined),
            appInput(mobile, 'Phone Number', Icons.phone_outlined),
            appInput(password, 'Password', Icons.lock_outline, obscure: true),
            appInput(confirm, 'Confirm Password', Icons.lock_reset, obscure: true),
            goldButton('CONTINUE TO OTP', continueRegistration),
          ] else ...[
            const Text(
              'Demo verification code: 123456',
              style: TextStyle(color: lightGold),
            ),
            appInput(otp, '6 Digit OTP Code', Icons.verified_user),
            goldButton('VERIFY OTP & CREATE ACCOUNT', verifyOtp),
            TextButton(
              onPressed: () => setState(() {
                otpStep = false;
                otp.clear();
              }),
              child: const Text('GO BACK'),
            ),
          ],
          const SizedBox(height: 10),
          const Text(
            'Demo only: real OTP delivery requires Laravel API integration.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class CheckoutPage extends StatelessWidget {
  final List<CartItem> items;
  final Function(List<CartItem>) onContinue;

  const CheckoutPage({
    super.key,
    required this.items,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );

    return Scaffold(
      appBar: AppBar(title: Text(tr('Checkout', 'Checkout'))),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          SectionTitle(tr('আপনার নির্বাচিত পণ্য', 'Your Selected Products')),
          const SizedBox(height: 10),
          ...items.map(
            (item) => ListTile(
              tileColor: panel,
              leading: Text(
                item.product.image,
                style: const TextStyle(fontSize: 30),
              ),
              title: Text(item.product.name),
              subtitle: Text(
                '${item.variation} • Qty: ${item.quantity}',
              ),
              trailing: Text(
                '৳${(item.product.price * item.quantity).round()}',
                style: const TextStyle(color: gold),
              ),
            ),
          ),
          const SizedBox(height: 15),
          summaryRow('Subtotal', subtotal),
          const SizedBox(height: 15),
          goldButton(
            tr('Shipping & Payment-এ যান', 'Continue to Shipping & Payment'),
            () => onContinue(items),
          ),
          const SizedBox(height: 12),
          const Text(
            'Demo Checkout. Buy Now contains only the selected product.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class ShippingPaymentPage extends StatefulWidget {
  final List<CartItem> items;
  final List<String> addresses;
  final String initialAddress;
  final Function(String) onSaveAddress;
  final Function(String, double, double, String, String) onPlaceOrder;

  const ShippingPaymentPage({
    super.key,
    required this.items,
    required this.addresses,
    required this.initialAddress,
    required this.onSaveAddress,
    required this.onPlaceOrder,
  });

  @override
  State<ShippingPaymentPage> createState() => _ShippingPaymentPageState();
}

class _ShippingPaymentPageState extends State<ShippingPaymentPage> {
  late List<String> saved;
  late String selected;
  final address = TextEditingController();
  final coupon = TextEditingController();
  final note = TextEditingController();

  String payment = 'Cash on Delivery';
  String shipping = 'Standard Delivery';
  bool applied = false;

  double get subtotal => widget.items.fold<double>(
        0,
        (sum, item) => sum + item.product.price * item.quantity,
      );

  double get delivery => shipping == 'Express Delivery' ? 150 : 80;

  double get discount => applied ? subtotal * .10 : 0;

  double get total => subtotal - discount + delivery;

  @override
  void initState() {
    super.initState();
    saved = List.from(widget.addresses);
    selected = widget.initialAddress;
  }

  void saveAddress() {
    final value = address.text.trim();

    if (value.isEmpty) return;

    setState(() {
      if (!saved.contains(value)) saved.add(value);
      selected = value;
    });

    widget.onSaveAddress(value);
    address.clear();
  }

  void applyCoupon() {
    setState(() {
      applied = coupon.text.trim().toUpperCase() == 'WELCOME10';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          applied ? '10% discount applied!' : 'Invalid coupon code.',
        ),
      ),
    );
  }

  void confirm() {
    if (selected.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a delivery address.')),
      );
      return;
    }

    widget.onPlaceOrder(
      selected,
      total,
      delivery,
      payment,
      note.text.trim(),
    );
  }

  @override
  void dispose() {
    address.dispose();
    coupon.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Shipping & Payment', 'Shipping & Payment')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          SectionTitle(tr('ডেলিভারি ঠিকানা', 'Delivery Address')),
          if (saved.isEmpty)
            const Text('Add your delivery address below.'),
          ...saved.map(
            (a) => RadioListTile<String>(
              value: a,
              groupValue: selected,
              activeColor: gold,
              title: Text(a),
              onChanged: (v) => setState(() => selected = v ?? ''),
            ),
          ),
          TextField(
            controller: address,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Add delivery address',
              hintText: 'House, road, area, district, Bangladesh',
            ),
          ),
          OutlinedButton(
            onPressed: saveAddress,
            child: const Text(
              'SAVE ADDRESS',
              style: TextStyle(color: gold),
            ),
          ),
          const SizedBox(height: 18),
          SectionTitle(tr('ডেলিভারি পদ্ধতি', 'Shipping Method')),
          RadioListTile<String>(
            value: 'Standard Delivery',
            groupValue: shipping,
            activeColor: gold,
            title: const Text('Standard Delivery - ৳80'),
            onChanged: (v) => setState(() => shipping = v!),
          ),
          RadioListTile<String>(
            value: 'Express Delivery',
            groupValue: shipping,
            activeColor: gold,
            title: const Text('Express Delivery - ৳150'),
            onChanged: (v) => setState(() => shipping = v!),
          ),
          const SizedBox(height: 15),
          SectionTitle(tr('কুপন কোড', 'Coupon Code')),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: coupon,
                  decoration: const InputDecoration(
                    hintText: 'Try WELCOME10',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: applyCoupon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: black,
                ),
                child: const Text('APPLY'),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SectionTitle(tr('পেমেন্ট পদ্ধতি', 'Payment Method')),
          RadioListTile<String>(
            value: 'Cash on Delivery',
            groupValue: payment,
            activeColor: gold,
            title: const Text('Cash on Delivery'),
            onChanged: (v) => setState(() => payment = v!),
          ),
          RadioListTile<String>(
            value: 'Online Payment (Demo)',
            groupValue: payment,
            activeColor: gold,
            title: const Text('Online Payment (Demo)'),
            onChanged: (v) => setState(() => payment = v!),
          ),
          const SizedBox(height: 15),
          SectionTitle(tr('অর্ডারের বিবরণ', 'Order Summary')),
          ...widget.items.map(
            (e) => ListTile(
              dense: true,
              title: Text('${e.product.name} × ${e.quantity}'),
              trailing: Text(
                '৳${(e.product.price * e.quantity).round()}',
              ),
            ),
          ),
          const Divider(color: gold),
          summaryRow('Subtotal', subtotal),
          summaryRow('Discount', -discount),
          summaryRow('Delivery', delivery),
          const Divider(color: gold),
          summaryRow('Total', total, bold: true),
          const SizedBox(height: 18),
          SectionTitle(tr('কাস্টমার নোট (ঐচ্ছিক)', 'Customer Note (Optional)')),
          TextField(
            controller: note,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: tr(
                'অর্ডার সম্পর্কে কোনো বিশেষ নির্দেশনা থাকলে লিখুন...',
                'Write any special instructions for your order...',
              ),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 18),
          goldButton(
            tr('অর্ডার নিশ্চিত করুন', 'CONFIRM ORDER'),
            confirm,
          ),
          const SizedBox(height: 12),
          const Text(
            'Demo order only. Real order processing and payment require Laravel API integration.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class OrdersPage extends StatelessWidget {
  final List<ShopOrder> orders;

  const OrdersPage({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('আমার অর্ডার', 'My Orders'))),
      body: orders.isEmpty
          ? EmptyPage(
              icon: Icons.receipt_long,
              title: tr('কোনো অর্ডার নেই', 'No orders yet'),
              subtitle: tr(
                'আপনার অর্ডার এখানে দেখা যাবে।',
                'Your orders will appear here.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final order = orders[i];

                return Card(
                  color: panel,
                  child: ExpansionTile(
                    iconColor: gold,
                    collapsedIconColor: gold,
                    title: Text(
                      order.id,
                      style: const TextStyle(color: gold),
                    ),
                    subtitle: Text(
                      '${order.date} • ${order.status} • ৳${order.total.toStringAsFixed(0)}',
                    ),
                    children: [
                      ...order.items.map(
                        (e) => ListTile(title: Text(e)),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: gold,
                        ),
                        title: Text(order.address),
                      ),
                      ListTile(
                        leading: const Icon(Icons.payment, color: gold),
                        title: Text(order.payment),
                      ),
                      ListTile(
                        leading: const Icon(Icons.local_shipping, color: gold),
                        title: Text('Delivery: ৳${order.delivery.toStringAsFixed(0)}'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.note_alt, color: gold),
                        title: Text(
                          order.note.isEmpty
                              ? 'No customer note'
                              : order.note,
                        ),
                      ),
                      const ListTile(
                        title: Text('Tracking status: Pending'),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onMinus, onPlus;

  const CartTile({
    super.key,
    required this.item,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      child: ListTile(
        leading: Text(
          item.product.image,
          style: const TextStyle(fontSize: 32),
        ),
        title: Text(item.product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.variation} • ৳${item.product.price.toStringAsFixed(0)}'),
            Row(
              children: [
                IconButton(
                  onPressed: onMinus,
                  icon: const Icon(Icons.remove_circle_outline, color: gold),
                ),
                Text('${item.quantity}'),
                IconButton(
                  onPressed: onPlus,
                  icon: const Icon(Icons.add_circle_outline, color: gold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class YourChoicesFooter extends StatelessWidget {
  const YourChoicesFooter({super.key});

  Widget contactRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget footerSection(String title, List<String> items) {
    return ExpansionTile(
      title: Text(
        title,
        style: const TextStyle(
          color: gold,
          fontWeight: FontWeight.bold,
        ),
      ),
      iconColor: gold,
      collapsedIconColor: gold,
      children: items
          .map(
            (item) => ListTile(
              dense: true,
              title: Text(
                item,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: black,
        border: Border(top: BorderSide(color: gold)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR CHOICES',
            style: TextStyle(
              color: gold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover Quality Products at Affordable Prices with Easy Ordering and Reliable Home Delivery Across Bangladesh.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 22),
          Text(
            tr('যোগাযোগের তথ্য', 'CONTACT INFORMATION'),
            style: const TextStyle(
              color: gold,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),
          contactRow(Icons.email_outlined, shopEmail),
          contactRow(Icons.phone_outlined, shopPhone),
          contactRow(Icons.chat_outlined, shopWhatsApp),
          contactRow(Icons.location_on_outlined, shopAddress),
          const Divider(color: gold, height: 30),
          footerSection(
            tr('কাস্টমার সার্ভিস', 'Customer Service'),
            [
              'FAQ',
              'Order Tracking',
              'Delivery Information',
              'Return & Refund Policy',
              'Contact Support',
            ],
          ),
          footerSection(
            tr('কোম্পানি তথ্য', 'Company Information'),
            [
              'About Us',
              'Privacy Policy',
              'Terms & Conditions',
            ],
          ),
          footerSection(
            tr('পেমেন্ট তথ্য', 'Payment Information'),
            [
              'Cash on Delivery',
              'Online Payment - Coming Soon',
            ],
          ),
          const Divider(color: gold, height: 30),
          const Center(
            child: Text(
              'Facebook  •  Instagram  •  YouTube',
              style: TextStyle(color: lightGold),
            ),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              '© 2026 Your Choices. All Rights Reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: lightGold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('কাস্টমার সাপোর্ট', 'Customer Support'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const YourChoicesFooter(),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('আমাদের সম্পর্কে', 'About Us'))),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Discover quality products at affordable prices with easy ordering and reliable home delivery across Bangladesh.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;

  const EmptyPage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: gold, size: 65),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                color: gold,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: gold,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

Widget appInput(
  TextEditingController controller,
  String label,
  IconData icon, {
  bool obscure = false,
  Widget? suffix,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: gold),
        suffixIcon: suffix,
        filled: true,
        fillColor: black,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gold.withOpacity(.35)),
        ),
      ),
    ),
  );
}

Widget goldButton(String label, VoidCallback? onPressed) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: black,
        disabledBackgroundColor: Colors.grey,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );
}

Widget summaryRow(
  String label,
  double value, {
  bool bold = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          '৳${value.toStringAsFixed(0)}',
          style: TextStyle(
            color: gold,
            fontSize: bold ? 20 : 15,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    ),
  );
}
