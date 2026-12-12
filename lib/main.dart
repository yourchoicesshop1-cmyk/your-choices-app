import 'package:flutter/material.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

void main() => runApp(const YourChoicesApp());

// -------------------- PRODUCT MODEL --------------------

class Product {
  final int id;
  final String name, category, description, image;
  final double price, oldPrice, rating;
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
  });
}

class CartItem {
  final Product product;
  final String variation;
  int quantity;

  CartItem(this.product, this.variation, this.quantity);
}

class ShopOrder {
  final String id, date, address, status;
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

// -------------------- DEMO ACCOUNT STORAGE --------------------

// Demo only: অ্যাপ বন্ধ করলে এই অ্যাকাউন্টগুলো মুছে যাবে।
// বাস্তব অ্যাকাউন্টের জন্য Laravel API এবং Database লাগবে।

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

  static bool exists(String email) {
    return accounts.containsKey(email.trim().toLowerCase());
  }

  static void register(DemoAccount account) {
    accounts[account.email.trim().toLowerCase()] = account;
  }

  static DemoAccount? login(String email, String password) {
    final account = accounts[email.trim().toLowerCase()];

    if (account == null || account.password != password) {
      return null;
    }

    return account;
  }
}

// -------------------- APP ROOT --------------------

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
    final index = cart.indexWhere(
      (e) => e.product.id == p.id && e.variation == variation,
    );

    setState(() {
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
          items: items
              .map((e) =>
                  '${e.product.name} (${e.variation}) × ${e.quantity}')
              .toList(),
        ),
      );
    });
  }

  Future<void> openCheckout(
    List<CartItem> items, {
    bool fromCart = false,
  }) async {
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
        onBuyNow: (p, variation, qty) {
          openCheckout([CartItem(p, variation, qty)]);
        },
        onCartCheckout: () {
          if (cart.isNotEmpty) {
            openCheckout(cart, fromCart: true);
          }
        },
      ),
    );
  }
}

// -------------------- STORE PAGE --------------------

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
  int tab = 0;
  String category = 'All';
  String search = '';
  bool popupShown = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 6), () {
      if (!mounted || widget.loggedIn || popupShown) return;

      popupShown = true;

      showDialog(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: panel,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: gold),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, color: gold, size: 45),
                const SizedBox(height: 12),
                const Text(
                  'WELCOME TO YOUR CHOICES',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Login or create an account for a better shopping experience.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                goldButton(
                  'Login / Register',
                  () async {
                    Navigator.pop(dialogContext);
                    await widget.onLogin();
                  },
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Maybe Later',
                    style: TextStyle(color: lightGold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      cartPage(),
      wishlistPage(),
      accountPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'YOUR CHOICES',
          style: TextStyle(
            color: gold,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => tab = 2),
            icon: const Icon(Icons.favorite_border, color: gold),
          ),
          IconButton(
            onPressed: () => setState(() => tab = 1),
            icon: Badge(
              label: Text('${widget.cartCount}'),
              isLabelVisible: widget.cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined, color: gold),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => tab = 3),
            icon: const Icon(Icons.person_outline, color: gold),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withOpacity(.18),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    final shown = products.where((p) {
      final matchesCategory =
          category == 'All' || p.category == category;
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF29200D), Color(0xFF100F0B)],
            ),
            border: Border.all(color: gold.withOpacity(.65)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DISCOVER YOUR STYLE',
                style: TextStyle(color: lightGold, letterSpacing: 2),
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
              SizedBox(height: 5),
              Text('Quality products. Easy ordering. Reliable delivery.'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          onChanged: (v) => setState(() => search = v),
          decoration: InputDecoration(
            hintText: 'Search products...',
            prefixIcon: const Icon(Icons.search, color: gold),
            filled: true,
            fillColor: panel,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Shop by Category'),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              'All', 'Electronics', 'Fashion', 'Watches', 'Beauty',
            ].map((c) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  selectedColor: gold,
                  labelStyle: TextStyle(
                    color: category == c ? black : cream,
                  ),
                  onSelected: (_) => setState(() => category = c),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Featured Products'),
        const SizedBox(height: 10),
        if (shown.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Text('No products found.'),
            ),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: shown.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: .68,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (_, i) => ProductCard(
            product: shown[i],
            isFavorite: widget.wishlist.contains(shown[i].id),
            onFavorite: () => widget.onWishlist(shown[i]),
            onTap: () => openDetails(shown[i]),
            onAdd: () => widget.onAdd(
              shown[i],
              shown[i].variations.first,
              1,
            ),
          ),
        ),
      ],
    );
  }

  void openDetails(Product p) {
    Navigator.push(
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
  }

  Widget cartPage() {
    if (widget.cart.isEmpty) {
      return const EmptyPage(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        subtitle: 'Add products to your cart to see them here.',
      );
    }

    final total = widget.cart.fold<double>(
      0,
      (s, e) => s + e.product.price * e.quantity,
    );

    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const SectionTitle('Shopping Cart'),
        ...List.generate(widget.cart.length, (i) {
          final item = widget.cart[i];
          return CartTile(
            item: item,
            onMinus: () => widget.onQty(i, -1),
            onPlus: () => widget.onQty(i, 1),
          );
        }),
        const SizedBox(height: 14),
        Text(
          'Subtotal: ৳${total.toStringAsFixed(0)}',
          style: const TextStyle(color: gold, fontSize: 20),
        ),
        const SizedBox(height: 14),
        goldButton('Proceed to Checkout', widget.onCartCheckout),
      ],
    );
  }

  Widget wishlistPage() {
    final saved = products
        .where((p) => widget.wishlist.contains(p.id))
        .toList();

    if (saved.isEmpty) {
      return const EmptyPage(
        icon: Icons.favorite_border,
        title: 'Your wishlist is empty',
        subtitle: 'Save products you like.',
      );
    }

    return GridView.builder(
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
        onFavorite: () => widget.onWishlist(saved[i]),
        onTap: () => openDetails(saved[i]),
        onAdd: () => widget.onAdd(
          saved[i],
          saved[i].variations.first,
          1,
        ),
      ),
    );
  }

  Widget accountPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Icon(Icons.account_circle, color: gold, size: 75),
        const SizedBox(height: 10),
        Center(
          child: Text(
            widget.loggedIn ? widget.customerName : 'Welcome Guest',
            style: const TextStyle(color: gold, fontSize: 22),
          ),
        ),
        const SizedBox(height: 20),
        if (!widget.loggedIn)
          goldButton('Login / Register', () => widget.onLogin()),
        if (widget.loggedIn) ...[
          ListTile(
            leading: const Icon(Icons.email_outlined, color: gold),
            title: Text(widget.customerName),
            subtitle: const Text('Your account'),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long, color: gold),
            title: const Text('My Orders'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrdersPage(orders: widget.orders),
                ),
              );
            },
          ),
          goldButton('Logout', widget.onLogout),
        ],
        if (!widget.loggedIn)
          ListTile(
            leading: const Icon(Icons.receipt_long, color: gold),
            title: const Text('My Orders'),
            subtitle: const Text('Login to view your orders'),
            onTap: () => widget.onLogin(),
          ),
      ],
    );
  }
}

// -------------------- PRODUCT CARD --------------------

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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold.withOpacity(.3)),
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
                    right: 4,
                    top: 4,
                    child: IconButton(
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              child: Row(
                children: [
                  Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(color: gold, fontSize: 16),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '৳${product.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: OutlinedButton(
                onPressed: onAdd,
                style: OutlinedButton.styleFrom(
                  foregroundColor: gold,
                  side: const BorderSide(color: gold),
                ),
                child: const Text('ADD TO CART'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------- PRODUCT DETAILS --------------------

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onWishlist;
  final Function(Product, String, int) onAdd;
  final Function(Product, String, int) onBuyNow;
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
        .where((e) => e.category == p.category && e.id != p.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withOpacity(.5)),
            ),
            child: Center(
              child: Text(p.image, style: const TextStyle(fontSize: 110)),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            p.name,
            style: const TextStyle(
              fontSize: 23,
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '৳${p.price.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 22, color: gold),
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
          const SizedBox(height: 8),
          Text('⭐ ${p.rating}  •  In Stock',
              style: const TextStyle(color: lightGold)),
          const SizedBox(height: 20),
          const SectionTitle('Choose Variation'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: p.variations.map((v) {
              return ChoiceChip(
                label: Text(v),
                selected: variation == v,
                selectedColor: gold,
                labelStyle: TextStyle(
                  color: variation == v ? black : cream,
                ),
                onSelected: (_) => setState(() => variation = v),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const SectionTitle('Quantity'),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    if (quantity > 1) quantity--;
                  });
                },
                icon: const Icon(Icons.remove_circle_outline, color: gold),
              ),
              Text('$quantity', style: const TextStyle(fontSize: 18)),
              IconButton(
                onPressed: () => setState(() => quantity++),
                icon: const Icon(Icons.add_circle_outline, color: gold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle('Description'),
          Text(p.description),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    widget.onWishlist();
                    setState(() => favorite = !favorite);
                  },
                  icon: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                    color: gold,
                  ),
                  label: const Text('Wishlist'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gold,
                    side: const BorderSide(color: gold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: goldButton('Add to Cart', () {
                  widget.onAdd(p, variation, quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to cart')),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          goldButton(
            'BUY NOW',
            () => widget.onBuyNow(p, variation, quantity),
          ),
          const SizedBox(height: 25),
          const SectionTitle('Related Products'),
          const SizedBox(height: 10),
          if (related.isEmpty)
            const Text('No related products available.'),
          ...related.map(
            (item) => ListTile(
              tileColor: panel,
              leading: Text(item.image, style: const TextStyle(fontSize: 30)),
              title: Text(item.name),
              subtitle: Text('৳${item.price.toStringAsFixed(0)}'),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 16,
              ),
              onTap: () => widget.onOpenProduct(item),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- LOGIN PAGE --------------------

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

  bool obscurePassword = true;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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
    final enteredEmail = email.text.trim().toLowerCase();
    final enteredPassword = password.text;

    if (enteredEmail.isEmpty || enteredPassword.isEmpty) {
      showMessage('Please enter email and password.');
      return;
    }

    final account = DemoAccounts.login(
      enteredEmail,
      enteredPassword,
    );

    if (account == null) {
      showMessage('Account not found or incorrect password. Please register first.');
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
              border: Border.all(color: gold.withOpacity(.5)),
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
                const SizedBox(height: 8),
                const Text(
                  'Welcome back! Login to your account.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                appInput(email, 'Email Address', Icons.email_outlined),
                appInput(
                  password,
                  'Password',
                  Icons.lock_outline,
                  obscure: obscurePassword,
                  suffix: IconButton(
                    onPressed: () {
                      setState(() => obscurePassword = !obscurePassword);
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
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
                const SizedBox(height: 10),
                const Text(
                  'Demo mode: Your registered account is stored temporarily in app memory.',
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

// -------------------- REGISTRATION PAGE --------------------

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
  bool obscurePassword = true;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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
      showMessage('Please complete all fields.');
      return;
    }

    if (!userEmail.contains('@') || !userEmail.contains('.')) {
      showMessage('Please enter a valid email address.');
      return;
    }

    if (userMobile.length < 7) {
      showMessage('Please enter a valid phone number.');
      return;
    }

    if (password.text.length < 6) {
      showMessage('Password must be at least 6 characters.');
      return;
    }

    if (password.text != confirmPassword.text) {
      showMessage('Passwords do not match.');
      return;
    }

    if (DemoAccounts.exists(userEmail)) {
      showMessage('This email is already registered. Please login.');
      return;
    }

    setState(() => otpStep = true);
    showMessage('Demo OTP: 123456');
  }

  void verifyOtp() {
    if (otp.text.trim() != '123456') {
      showMessage('Incorrect OTP. Demo OTP is 123456.');
      return;
    }

    final account = DemoAccount(
      name: name.text.trim(),
      email: email.text.trim().toLowerCase(),
      mobile: mobile.text.trim(),
      password: password.text,
    );

    if (DemoAccounts.exists(account.email)) {
      showMessage('This email is already registered.');
      return;
    }

    // OTP verification সফল হওয়ার পরেই অ্যাকাউন্ট তৈরি হচ্ছে।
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
              border: Border.all(color: gold.withOpacity(.5)),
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
                if (!otpStep) ...[
                  appInput(name, 'Full Name', Icons.person_outline),
                  appInput(email, 'Email Address', Icons.email_outlined),
                  appInput(mobile, 'Phone Number', Icons.phone_outlined),
                  appInput(
                    password,
                    'Password (Minimum 6 characters)',
                    Icons.lock_outline,
                    obscure: obscurePassword,
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: gold,
                      ),
                    ),
                  ),
                  appInput(
                    confirmPassword,
                    'Confirm Password',
                    Icons.lock_reset,
                    obscure: true,
                  ),
                  const SizedBox(height: 12),
                  goldButton('CONTINUE TO OTP', continueRegistration),
                ] else ...[
                  const Text(
                    'Your demo verification code is 123456.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: lightGold),
                  ),
                  const SizedBox(height: 15),
                  appInput(otp, '6 Digit OTP Code', Icons.verified_user),
                  const SizedBox(height: 12),
                  goldButton('VERIFY OTP & CREATE ACCOUNT', verifyOtp),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        otpStep = false;
                        otp.clear();
                      });
                    },
                    child: const Text(
                      'GO BACK',
                      style: TextStyle(color: lightGold),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Demo mode only. Real SMS/Email OTP requires Laravel API integration.',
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

// -------------------- CHECKOUT --------------------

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

  String payment = 'Cash on Delivery';
  String couponMessage = '';
  bool couponApplied = false;

  double get subtotal => widget.items.fold(
        0,
        (s, e) => s + e.product.price * e.quantity,
      );

  double get discount => couponApplied ? subtotal * .10 : 0;
  double get total => subtotal - discount;

  @override
  void initState() {
    super.initState();
    savedAddresses = List<String>.from(widget.addresses);
    selectedAddress = widget.initialAddress;
  }

  void addAddress() {
    final value = newAddress.text.trim();
    if (value.isEmpty) return;

    setState(() {
      if (!savedAddresses.contains(value)) {
        savedAddresses.add(value);
      }
      selectedAddress = value;
    });

    widget.onSaveAddress(value);
    newAddress.clear();
  }

  void applyCoupon() {
    setState(() {
      if (couponController.text.trim().toUpperCase() == 'WELCOME10') {
        couponApplied = true;
        couponMessage = '10% discount applied!';
      } else {
        couponApplied = false;
        couponMessage = 'Invalid coupon code.';
      }
    });
  }

  void confirmOrder() {
    if (selectedAddress.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a delivery address.'),
        ),
      );
      return;
    }

    widget.onPlaceOrder(selectedAddress, total);
    Navigator.pop(context, true);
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
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle('Order Summary'),
          const SizedBox(height: 10),
          ...widget.items.map(
            (item) => ListTile(
              tileColor: panel,
              leading: Text(
                item.product.image,
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(item.product.name),
              subtitle: Text(
                '${item.variation} • Qty: ${item.quantity}',
              ),
              trailing: Text(
                '৳${(item.product.price * item.quantity).toStringAsFixed(0)}',
                style: const TextStyle(color: gold),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Delivery Address'),
          const SizedBox(height: 8),
          if (savedAddresses.isEmpty)
            const Text('No saved address yet. Add your delivery address.'),
          ...savedAddresses.map(
            (address) => RadioListTile<String>(
              value: address,
              groupValue: selectedAddress,
              activeColor: gold,
              title: Text(address),
              onChanged: (v) {
                setState(() => selectedAddress = v ?? '');
              },
            ),
          ),
          TextField(
            controller: newAddress,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Add delivery address',
              hintText: 'House, road, area, district, Bangladesh',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: addAddress,
            child: const Text('SAVE ADDRESS', style: TextStyle(color: gold)),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Coupon Code'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: couponController,
                  decoration: const InputDecoration(hintText: 'Try WELCOME10'),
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
          if (couponMessage.isNotEmpty)
            Text(
              couponMessage,
              style: TextStyle(
                color: couponApplied ? Colors.green : Colors.redAccent,
              ),
            ),
          const SizedBox(height: 20),
          const SectionTitle('Payment Method'),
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
          const Divider(color: gold),
          summaryRow('Subtotal', subtotal),
          summaryRow('Discount', -discount),
          summaryRow('Delivery', 0),
          const Divider(color: gold),
          summaryRow('Total', total, bold: true),
          const SizedBox(height: 18),
          goldButton('CONFIRM ORDER', confirmOrder),
          const SizedBox(height: 12),
          const Text(
            'Demo checkout: payment and order data are not yet sent to your Laravel website.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget summaryRow(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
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
}

// -------------------- ORDERS --------------------

class OrdersPage extends StatelessWidget {
  final List<ShopOrder> orders;

  const OrdersPage({
    super.key,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const EmptyPage(
              icon: Icons.receipt_long,
              title: 'No orders yet',
              subtitle: 'Your orders will appear here.',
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
                      ...order.items.map((e) => ListTile(title: Text(e))),
                      ListTile(
                        leading: const Icon(Icons.location_on, color: gold),
                        title: Text(order.address),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// -------------------- CART TILE --------------------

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
        leading: Text(item.product.image, style: const TextStyle(fontSize: 32)),
        title: Text(item.product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.variation} • ৳${item.product.price.toStringAsFixed(0)}',
            ),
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

// -------------------- EMPTY PAGE --------------------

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

// -------------------- SHARED UI HELPERS --------------------

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: gold,
        fontSize: 19,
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

Widget goldButton(String label, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: black,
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
