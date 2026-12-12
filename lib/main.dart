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

class LookItem {
  final Product product;
  final String defaultVariation;

  LookItem(this.product, this.defaultVariation);
}

class LookBundle {
  final String id;
  final String name;
  final String title;
  final String subtitle;
  final String mainImage;
  final List<LookItem> items;

  LookBundle({
    required this.id,
    required this.name,
    required this.title,
    required this.subtitle,
    required this.mainImage,
    required this.items,
  });

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + item.product.price);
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
    name: 'Serrano Double-Breasted Coat',
    category: 'Outerwear',
    price: 690,
    oldPrice: 850,
    image: '🧥',
    description: 'Tailored wool coat with structured shoulders.',
    variations: ['S', 'M', 'L'],
  ),
  Product(
    id: 2,
    name: 'Chamber Roll Neck',
    category: 'Knitwear',
    price: 145,
    oldPrice: 190,
    image: '🧶',
    description: 'Fine merino wool roll neck sweater.',
    variations: ['S', 'M'],
  ),
  Product(
    id: 3,
    name: 'Prada Pleated Trouser',
    category: 'Pants',
    price: 720,
    oldPrice: 890,
    image: '👖',
    description: 'High-waisted pleated wool trousers.',
    variations: ['M', 'L', 'XL'],
  ),
  Product(
    id: 4,
    name: 'Wireless Bluetooth Earbuds',
    category: 'Electronics',
    price: 1250,
    oldPrice: 1650,
    image: '🎧',
    description: 'Comfortable wireless earbuds with clear sound.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 5,
    name: 'Leather Weekend Bag',
    category: 'Accessories',
    price: 2200,
    oldPrice: 2800,
    image: '👜',
    description: 'Full-grain leather carryall.',
    variations: ['Black', 'Brown'],
  ),
];

final sampleLook = LookBundle(
  id: 'man_01',
  name: 'MANTO AUTUMN LOOK',
  title: 'THREE PIECES, WORN BY HER',
  subtitle: 'Complete Editorial Ensemble',
  mainImage: '🧍',
  items: [
    LookItem(products[0], 'M'),
    LookItem(products[1], 'S'),
    LookItem(products[2], 'L'),
  ],
);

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

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);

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
          items: items
              .map((e) =>
                  '${e.product.name} (${e.variation}) × ${e.quantity}')
              .toList(),
        ),
      );
    });
  }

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
      home: EditorialLookPage(
        bundle: sampleLook,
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

// ==================== EDITORIAL LOOK PAGE ====================

class EditorialLookPage extends StatefulWidget {
  final LookBundle bundle;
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

  const EditorialLookPage({
    super.key,
    required this.bundle,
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
  State<EditorialLookPage> createState() => _EditorialLookPageState();
}

class _EditorialLookPageState extends State<EditorialLookPage> {
  late Map<int, String> selectedVariations;
  late Map<int, int> quantities;

  @override
  void initState() {
    super.initState();
    selectedVariations = {
      for (var item in widget.bundle.items)
        item.product.id: item.defaultVariation
    };
    quantities = {for (var item in widget.bundle.items) item.product.id: 1};
  }

  void addBundleToCart() {
    for (var item in widget.bundle.items) {
      final variation =
          selectedVariations[item.product.id] ?? item.defaultVariation;
      final qty = quantities[item.product.id] ?? 1;
      widget.onAdd(item.product, variation, qty);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Look added to cart!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.bundle.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: widget.loggedIn ? widget.onLogout : widget.onLogin,
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag),
                onPressed: widget.onCartCheckout,
              ),
              if (widget.cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    backgroundColor: gold,
                    radius: 8,
                    child: Text(
                      '${widget.cartCount}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
            ],
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.bundle.title,
              style: const TextStyle(
                color: gold,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.bundle.subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth > 800) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildMainImage(height: 450),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: widget.bundle.items.map((item) {
                          return _buildProductCard(item.product);
                        }).toList(),
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildMainImage(height: 300),
                    const SizedBox(height: 24),
                    ...widget.bundle.items.map((item) {
                      return _buildProductCard(item.product);
                    }),
                  ],
                );
              }
            }),
            const Divider(color: Colors.white24, height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gold),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'COMPLETE THE LOOK',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${widget.bundle.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: gold,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                    onPressed: addBundleToCart,
                    child: const Text(
                      'ADD ALL TO CART',
                      style: TextStyle(fontWeight: FontWeight.bold),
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

  Widget _buildMainImage({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Center(
        child: Text(
          widget.bundle.mainImage,
          style: const TextStyle(fontSize: 120),
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final selectedVar =
        selectedVariations[product.id] ?? product.variations.first;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: black,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(product.image, style: const TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: gold, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: product.variations.map((v) {
                    final isSelected = selectedVar == v;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedVariations[product.id] = v;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? gold : black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: gold),
                        ),
                        child: Text(
                          v,
                          style: TextStyle(
                            color: isSelected ? black : Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_shopping_cart, color: gold),
            onPressed: () {
              widget.onAdd(product, selectedVar, 1);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} added to cart!')),
              );
            },
          )
        ],
      ),
    );
  }
}

// Placeholder pages to maintain complete app functionality
Widget appInput(
  TextEditingController controller,
  String label,
  IconData icon, {
  bool obscure = false,
  Widget? suffix,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: gold),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white24),
        ),
      ),
    ),
  );
}

Widget goldButton(String text, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: const TextStyle(color: black, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

class AuthPage extends StatelessWidget {
  final Function(String, String, String) onSuccess;
  const AuthPage({super.key, required this.onSuccess});
  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Login')));
}

class CheckoutPage extends StatelessWidget {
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
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Checkout')));
}
