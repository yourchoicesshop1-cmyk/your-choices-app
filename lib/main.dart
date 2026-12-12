import 'dart:async';
import 'package:flutter/material.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

void main() => runApp(const YourChoicesApp());

class Product {
  final int id;
  final String name, category, description, image;
  final double price, oldPrice;
  final List<String> variations;
  final double rating;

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
    id: 1, name: 'Premium Smart Watch',
    category: 'Watches', price: 1850, oldPrice: 2400,
    image: '⌚',
    description: 'Premium smart watch with stylish design and useful features.',
    variations: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    id: 2, name: 'Wireless Bluetooth Earbuds',
    category: 'Electronics', price: 1250, oldPrice: 1650,
    image: '🎧',
    description: 'Comfortable wireless earbuds with clear sound.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 3, name: 'Luxury Handbag',
    category: 'Fashion', price: 2200, oldPrice: 2800,
    image: '👜',
    description: 'Elegant handbag for everyday and special occasions.',
    variations: ['Black', 'Brown', 'Cream'],
  ),
  Product(
    id: 4, name: 'Skin Care Beauty Set',
    category: 'Beauty', price: 1550, oldPrice: 1900,
    image: '🧴',
    description: 'A beautiful skincare set for your daily routine.',
    variations: ['Set A', 'Set B'],
  ),
  Product(
    id: 5, name: 'Fast Charging Adapter',
    category: 'Electronics', price: 650, oldPrice: 850,
    image: '🔌',
    description: 'Compact fast charging adapter.',
    variations: ['White', 'Black'],
  ),
  Product(
    id: 6, name: 'Classic Sunglasses',
    category: 'Fashion', price: 950, oldPrice: 1250,
    image: '🕶️',
    description: 'Classic sunglasses with a modern look.',
    variations: ['Black', 'Brown'],
  ),
  Product(
    id: 7, name: 'Wireless Headphones',
    category: 'Electronics', price: 1750, oldPrice: 2200,
    image: '🎧',
    description: 'Wireless headphones for music and calls.',
    variations: ['Black', 'Blue'],
  ),
  Product(
    id: 8, name: 'Elegant Ladies Watch',
    category: 'Watches', price: 1450, oldPrice: 1850,
    image: '⌚',
    description: 'Elegant watch with a premium appearance.',
    variations: ['Gold', 'Silver'],
  ),
];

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
  String coupon = '';

  double get subtotal => cart.fold(
    0, (sum, item) => sum + item.product.price * item.quantity,
  );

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
      if (cart[index].quantity <= 0) cart.removeAt(index);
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

  void placeOrder({
    required List<CartItem> items,
    required String address,
    required double total,
  }) {
    setState(() {
      orders.insert(0, ShopOrder(
        id: 'YC${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now().toString().substring(0, 16),
        address: address,
        status: 'Pending',
        total: total,
        items: items.map((e) =>
          '${e.product.name} (${e.variation}) × ${e.quantity}'
        ).toList(),
      ));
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

  void openCheckout(List<CartItem> items, {bool fromCart = false}) async {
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
              if (!addresses.contains(value)) addresses.add(value);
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
        barrierDismissible: true,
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
                    color: gold, fontWeight: FontWeight.bold, fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Login or create an account for a better shopping experience.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                goldButton('Login / Register', () async {
                  Navigator.pop(dialogContext);
                  await widget.onLogin();
                }),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Maybe Later',
                      style: TextStyle(color: lightGold)),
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
            color: gold, letterSpacing: 2, fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () => setState(() => tab = 2),
            icon: const Icon(Icons.favorite_border, color: gold),
          ),
          IconButton(
            tooltip: 'Cart',
            onPressed: () => setState(() => tab = 1),
            icon: Badge(
              label: Text('${widget.cartCount}'),
              isLabelVisible: widget.cartCount > 0,
              child: const Icon(Icons.shopping_bag_outlined, color: gold),
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => setState(() => tab = 3),
            icon: const Icon(Icons.person_outline, color: gold),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withValues(alpha: .18),
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined), label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined), label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border), label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline), label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    final shown = products.where((p) {
      final matchesCategory = category == 'All' || p.category == category;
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
            border: Border.all(color: gold.withValues(alpha: .65)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DISCOVER YOUR STYLE',
                  style: TextStyle(color: lightGold, letterSpacing: 2)),
              SizedBox(height: 10),
              Text('Luxury Shopping',
                  style: TextStyle(
                    fontSize: 27, fontWeight: FontWeight.bold, color: gold,
                  )),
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
            ].map((c) => Padding(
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
            )).toList(),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Featured Products'),
        const SizedBox(height: 10),
        if (shown.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(25),
            child: Text('No products found.'),
          )),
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
            onAdd: () => widget.onAdd(shown[i], shown[i].variations.first, 1),
          ),
        ),
      ],
    );
  }

  void openDetails(Product p) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => ProductDetailsPage(
        product: p,
        isFavorite: widget.wishlist.contains(p.id),
        onWishlist: () => widget.onWishlist(p),
        onAdd: widget.onAdd,
        onBuyNow: widget.onBuyNow,
        onOpenProduct: openDetails,
      ),
    ));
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
      0, (s, e) => s + e.product.price * e.quantity,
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
        Text('Subtotal: ৳${total.toStringAsFixed(0)}',
            style: const TextStyle(color: gold, fontSize: 20)),
        const SizedBox(height: 14),
        goldButton('Proceed to Checkout', widget.onCartCheckout),
      ],
    );
  }

  Widget wishlistPage() {
    final saved = products.where((p) => widget.wishlist.contains(p.id)).toList();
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
        onAdd: () => widget.onAdd(saved[i], saved[i].variations.first, 1),
      ),
    );
  }

  Widget accountPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Icon(Icons.account_circle, color: gold, size: 75),
        const SizedBox(height: 10),
        Center(child: Text(
          widget.loggedIn ? widget.customerName : 'Welcome Guest',
          style: const TextStyle(color: gold, fontSize: 22),
        )),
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
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => OrdersPage(orders: widget.orders),
            )),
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

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: gold, fontSize: 19, fontWeight: FontWeight.bold,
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
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold.withValues(alpha: .3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(child: Text(
                    product.image,
                    style: const TextStyle(fontSize: 65),
                  )),
                  Positioned(
                    right: 4, top: 4,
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
              child: Text(product.name, maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(children: [
                Text('৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(color: gold, fontSize: 16)),
                const SizedBox(width: 7),
                Text('৳${product.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    )),
              ]),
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
  bool favorite = false;

  @override
  void initState() {
    super.initState();
    variation = widget.product.variations.first;
    favorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final related = products.where(
      (e) => e.category == p.category && e.id != p.id,
    ).toList();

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
              border: Border.all(color: gold.withValues(alpha: .5)),
            ),
            child: Center(child: Text(
              p.image, style: const TextStyle(fontSize: 110),
            )),
          ),
          const SizedBox(height: 15),
          Text(p.name, style: const TextStyle(
            fontSize: 23, color: gold, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          Row(children: [
            Text('৳${p.price.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 22, color: gold)),
            const SizedBox(width: 10),
            Text('৳${p.oldPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                )),
          ]),
          const SizedBox(height: 8),
          Text('⭐ ${p.rating}  •  In Stock',
              style: const TextStyle(color: lightGold)),
          const SizedBox(height: 20),
          const SectionTitle('Choose Variation'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: p.variations.map((v) =>
            ChoiceChip(
              label: Text(v),
              selected: variation == v,
              selectedColor: gold,
              labelStyle: TextStyle(
                color: variation == v ? black : cream,
              ),
              onSelected: (_) => setState(() => variation = v),
            ),
          ).toList()),
          const SizedBox(height: 16),
          const SectionTitle('Quantity'),
          Row(children: [
            IconButton(
              onPressed: () => setState(() {
                if (quantity > 1) quantity--;
              }),
              icon: const Icon(Icons.remove_circle_outline, color: gold),
            ),
            Text('$quantity', style: const TextStyle(fontSize: 18)),
            IconButton(
              onPressed: () => setState(() => quantity++),
              icon: const Icon(Icons.add_circle_outline, color: gold),
            ),
          ]),
          const SizedBox(height: 16),
          const SectionTitle('Description'),
          Text(p.description),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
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
            )),
            const SizedBox(width: 8),
            Expanded(child: goldButton(
              'Add to Cart',
              () {
                widget.onAdd(p, variation, quantity);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to cart')),
                );
              },
            )),
          ]),
          const SizedBox(height: 10),
          goldButton(
            'BUY NOW',
            () => widget.onBuyNow(p, variation, quantity),
          ),
          const SizedBox(height: 25),
          const SectionTitle('Related Products'),
          const SizedBox(height: 10),
          if (related.isEmpty) const Text('No related products available.'),
          ...related.map((item) => ListTile(
            tileColor: panel,
            leading: Text(item.image, style: const TextStyle(fontSize: 30)),
            title: Text(item.name),
            subtitle: Text('৳${item.price.toStringAsFixed(0)}'),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: gold, size: 16),
            onTap: () => widget.onOpenProduct(item),
          )),
        ],
      ),
    );
  }
}
