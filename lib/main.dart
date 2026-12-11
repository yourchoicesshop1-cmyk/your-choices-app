
import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const YourChoicesApp());

const gold = Color(0xFFD4AF37);
const black = Color(0xFF101010);
const cream = Color(0xFFFFFDF5);
const darkGold = Color(0xFF8D7025);

class Product {
  final String name, category, description, imageUrl, deliveryTime;
  final double price, oldPrice, shippingFee;
  final IconData icon;
  final Map<String, List<String>> variations;
  final Map<String, String> variationImages;
  final Map<String, double> variationPrices;

  const Product({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.icon,
    this.imageUrl = '',
    this.deliveryTime = '৩–৫ দিন',
    this.shippingFee = 60,
    this.variations = const {},
    this.variationImages = const {},
    this.variationPrices = const {},
  });

  int get discount =>
      oldPrice > price ? ((oldPrice - price) / oldPrice * 100).round() : 0;
}

class CartItem {
  final Product product;
  final Map<String, String> variants;
  int quantity;

  CartItem({
    required this.product,
    required this.variants,
    this.quantity = 1,
  });

  String get id =>
      '${product.name}_${variants.entries.map((e) => '${e.key}-${e.value}').join('_')}';

  double get unitPrice {
    double extra = 0;
    for (final value in variants.values) {
      extra += product.variationPrices[value] ?? 0;
    }
    return product.price + extra;
  }

  // Shipping fee একবারই যোগ হবে, quantity অনুযায়ী নয়।
  double get total => unitPrice * quantity + product.shippingFee;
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
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: gold,
          centerTitle: false,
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
  int selectedIndex = 0;
  String selectedCategory = 'All';
  String searchQuery = '';

  final searchController = TextEditingController();
  final Map<String, CartItem> cart = {};
  final Set<String> wishlist = {};

  final categories = const [
    'All', 'Electronics', 'Fashion', 'Cosmetics',
    'Watches', 'Accessories', 'Home & Living',
  ];

  final List<Product> products = const [
    Product(
      name: 'Wireless Earbuds',
      category: 'Electronics',
      price: 1250, oldPrice: 1600, shippingFee: 60,
      icon: Icons.headphones,
      description: 'Enjoy clear sound and comfortable listening with wireless earbuds.',
      variations: {
        'Color': ['Black', 'White', 'Blue'],
        'Model': ['Standard', 'Pro'],
      },
    ),
    Product(
      name: 'Smart Watch',
      category: 'Watches',
      price: 1850, oldPrice: 2500, shippingFee: 70,
      icon: Icons.watch,
      description: 'A stylish smart watch for your everyday lifestyle.',
      variations: {
        'Color': ['Black', 'Gold', 'Silver'],
        'Model': ['Standard', 'Pro'],
        'Strap Size': ['Regular', 'Large'],
      },
    ),
    Product(
      name: 'Premium Sunglasses',
      category: 'Fashion',
      price: 950, oldPrice: 1200, shippingFee: 50,
      icon: Icons.visibility,
      description: 'Complete your look with premium stylish sunglasses.',
      variations: {
        'Color': ['Black', 'Brown', 'Blue'],
        'Size': ['Standard'],
      },
    ),
    Product(
      name: 'Smart Phone',
      category: 'Electronics',
      price: 12500, oldPrice: 14000, shippingFee: 100,
      deliveryTime: '৫–৭ দিন',
      icon: Icons.smartphone,
      description: 'Explore modern technology with this smartphone.',
      variations: {
        'Color': ['Black', 'Blue', 'White'],
        'RAM': ['4GB', '6GB', '8GB'],
        'Storage': ['128GB', '256GB', '512GB'],
      },
    ),
    Product(
      name: 'Beauty Skin Care',
      category: 'Cosmetics',
      price: 1450, oldPrice: 1800, shippingFee: 60,
      icon: Icons.spa,
      description: 'A beauty and skincare collection for your daily care.',
      variations: {
        'Size': ['Small', 'Medium', 'Large'],
        'Type': ['Regular', 'Premium'],
      },
    ),
    Product(
      name: 'Mobile Accessories',
      category: 'Accessories',
      price: 650, oldPrice: 850, shippingFee: 50,
      icon: Icons.cable,
      description: 'Useful mobile accessories for everyday smartphone needs.',
      variations: {
        'Color': ['Black', 'White'],
        'Model': ['Type-C', 'Lightning'],
      },
    ),
    Product(
      name: 'Fashion Bag',
      category: 'Fashion',
      price: 2200, oldPrice: 2800, shippingFee: 80,
      icon: Icons.shopping_bag,
      description: 'A fashionable bag for everyday use.',
      variations: {
        'Size': ['Small', 'Medium', 'Large'],
        'Color': ['Black', 'Brown', 'Pink'],
      },
    ),
    Product(
      name: 'Home Decor',
      category: 'Home & Living',
      price: 1800, oldPrice: 2200, shippingFee: 80,
      icon: Icons.chair,
      description: 'Beautiful home decor for your living space.',
      variations: {
        'Color': ['White', 'Black', 'Brown'],
        'Size': ['Small', 'Large'],
      },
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
      final searchMatch = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      return categoryMatch && searchMatch;
    }).toList();
  }

  void addToCart(Product product, Map<String, String> variants, {int quantity = 1}) {
    final item = CartItem(
      product: product,
      variants: Map.from(variants),
      quantity: quantity,
    );

    setState(() {
      if (cart.containsKey(item.id)) {
        cart[item.id]!.quantity += quantity;
      } else {
        cart[item.id] = item;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        backgroundColor: black,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void updateQuantity(CartItem item, int amount) {
    setState(() {
      item.quantity += amount;
      if (item.quantity <= 0) cart.remove(item.id);
    });
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          product: product,
          onAdd: (variants, quantity) =>
              addToCart(product, variants, quantity: quantity),
          onBuy: (variants, quantity) {
            final item = CartItem(
              product: product,
              variants: variants,
              quantity: quantity,
            );
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  total: item.total,
                  onOrderPlaced: () {},
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(
          cart: cart,
          onUpdate: updateQuantity,
          onRemove: (item) => setState(() => cart.remove(item.id)),
          onCheckout: () {
            if (cart.isEmpty) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  total: cartTotal,
                  onOrderPlaced: () => setState(() => cart.clear()),
                ),
              ),
            );
          },
        ),
      ),
    ).then((_) => setState(() {}));
  }

  void toggleWishlist(Product p) {
    setState(() {
      if (wishlist.contains(p.name)) {
        wishlist.remove(p.name);
      } else {
        wishlist.add(p.name);
      }
    });
  }

  void selectCategory(String category) {
    setState(() {
      selectedCategory = category;
      searchQuery = '';
      searchController.clear();
      selectedIndex = 2;
    });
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
      categoriesPage(),
      shopPage(),
      offersPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            const Icon(Icons.shopping_bag_outlined, color: gold, size: 27),
            const SizedBox(width: 8),
            const Text(
              'Your Choices',
              style: TextStyle(
                color: gold,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: .4,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WishlistScreen(
                  products: products.where((p) => wishlist.contains(p.name)).toList(),
                  onOpen: openProduct,
                ),
              ),
            ),
            icon: const Icon(Icons.favorite_border),
          ),
          Stack(
            children: [
              IconButton(
                tooltip: 'Cart',
                onPressed: openCart,
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 3,
                  top: 3,
                  child: CircleAvatar(
                    radius: 9,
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
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            icon: const Icon(Icons.person_outline),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (i) => setState(() => selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: darkGold,
        unselectedItemColor: Colors.black54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer_outlined), label: 'Offers'),
        ],
      ),
    );
  }

  Widget homePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),
          const SizedBox(height: 18),
          const LuxurySlider(),
          const SizedBox(height: 24),
          sectionTitle('Explore Categories', 'Find your favourites'),
          const SizedBox(height: 13),
          SizedBox(
            height: 105,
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
          sectionTitle('New Arrivals', 'Fresh picks for you'),
          const SizedBox(height: 13),
          productGrid(products.reversed.take(4).toList()),
          const SizedBox(height: 25),
          sectionTitle('Featured Collection', 'Popular choices'),
          const SizedBox(height: 13),
          productGrid(filteredProducts),
          const SizedBox(height: 22),
          socialPanel(),
        ],
      ),
    );
  }

  Widget shopPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),
          const SizedBox(height: 20),
          sectionTitle('Shop All Products', 'Discover something special'),
          const SizedBox(height: 15),
          productGrid(filteredProducts),
        ],
      ),
    );
  }

  Widget searchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withOpacity(.6)),
        boxShadow: [
          BoxShadow(color: gold.withOpacity(.08), blurRadius: 12),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: (v) => setState(() {
          searchQuery = v;
          selectedCategory = 'All';
        }),
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: const Icon(Icons.search, color: darkGold),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, color: darkGold),
            onPressed: () {
              searchController.clear();
              setState(() => searchQuery = '');
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget productGrid(List<Product> list) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: Text('No products found')),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 340,
        crossAxisSpacing: 12,
        mainAxisSpacing: 13,
      ),
      itemBuilder: (_, i) => productCard(list[i]),
    );
  }

  Widget productCard(Product p) {
    final liked = wishlist.contains(p.name);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: gold.withOpacity(.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: InkWell(
                    onTap: () => openProduct(p),
                    child: ProductImage(product: p),
                  ),
                ),
                if (p.discount > 0)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: black,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '-${p.discount}%',
                        style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                Positioned(
                  right: 5,
                  top: 5,
                  child: IconButton(
                    onPressed: () => toggleWishlist(p),
                    icon: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      color: liked ? Colors.red : black,
                    ),
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(.9)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 2),
            child: Text(
              p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              children: [
                Text(
                  '৳${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: darkGold, fontWeight: FontWeight.bold, fontSize: 15),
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
            padding: const EdgeInsets.fromLTRB(9, 3, 9, 0),
            child: Text('🚚 ${p.deliveryTime}  •  Shipping ৳${p.shippingFee.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 9, color: Colors.black54)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 7, 7, 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: black,
                        foregroundColor: gold,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () {
                        final variants = {
                          for (final e in p.variations.entries)
                            if (e.value.isNotEmpty) e.key: e.value.first,
                        };
                        addToCart(p, variants);
                      },
                      child: const FittedBox(child: Text('Add to Cart')),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: black,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => openProduct(p),
                      child: const FittedBox(child: Text('Buy Now')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget categoryCard(String name, IconData icon) {
    final active = selectedCategory == name;
    return GestureDetector(
      onTap: () => selectCategory(active ? 'All' : name),
      child: Container(
        width: 96,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: active ? black : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: active ? gold : Colors.black12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: gold, size: 29),
            const SizedBox(height: 7),
            Text(name, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: active ? Colors.white : black)),
          ],
        ),
      ),
    );
  }

  Widget categoriesPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle('All Categories', 'Choose a collection'),
        const SizedBox(height: 12),
        ...categories.where((c) => c != 'All').map(
          (c) => Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.category_outlined, color: darkGold),
              title: Text(c),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => selectCategory(c),
            ),
          ),
        ),
      ],
    );
  }

  Widget offersPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(colors: [black, Color(0xFF463719)]),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.local_offer, color: gold, size: 35),
              SizedBox(height: 12),
              Text('SPECIAL COLLECTION',
                  style: TextStyle(color: gold, fontSize: 12, letterSpacing: 2)),
              SizedBox(height: 8),
              Text('Discover More.\nChoose Better.',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Explore selected products and available discounts.',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        sectionTitle('Available Discounts', 'Selected offers'),
        const SizedBox(height: 12),
        productGrid(products.where((p) => p.discount > 0).toList()),
      ],
    );
  }

  Widget socialPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Text('Stay Connected',
              style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold)),
          SizedBox(height: 7),
          Text('Follow Your Choices for updates and new collections.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.facebook, color: gold, size: 28),
              SizedBox(width: 24),
              Icon(Icons.chat, color: gold, size: 28),
              SizedBox(width: 24),
              Icon(Icons.email_outlined, color: gold, size: 28),
            ],
          ),
          SizedBox(height: 8),
          Text('Contact links will be activated after details are added.',
              style: TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: black)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }
}

// THREE AUTO SLIDING BANNERS

class LuxurySlider extends StatefulWidget {
  const LuxurySlider({super.key});

  @override
  State<LuxurySlider> createState() => _LuxurySliderState();
}

class _LuxurySliderState extends State<LuxurySlider> {
  final PageController controller = PageController();
  int current = 0;
  Timer? timer;

  final banners = const [
    _BannerData(
      title: 'STYLE THAT\nSPEAKS FOR YOU',
      subtitle: 'Fashion & Beauty Collection',
      icon: Icons.diamond_outlined,
      colors: [Color(0xFF17130E), Color(0xFF66502B)],
    ),
    _BannerData(
      title: 'TECH MADE\nELEGANT',
      subtitle: 'Electronics & Accessories',
      icon: Icons.devices_other,
      colors: [Color(0xFF101820), Color(0xFF334653)],
    ),
    _BannerData(
      title: 'A BETTER WAY\nTO CHOOSE',
      subtitle: 'Discover Quality Products',
      icon: Icons.shopping_bag_outlined,
      colors: [Color(0xFF211526), Color(0xFF654A57)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      current = (current + 1) % banners.length;
      controller.animateToPage(
        current,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 185,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: PageView.builder(
              controller: controller,
              itemCount: banners.length,
              onPageChanged: (i) => setState(() => current = i),
              itemBuilder: (_, i) {
                final b = banners[i];
                return Container(
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: b.colors,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('YOUR CHOICES',
                                style: TextStyle(color: gold, fontSize: 10, letterSpacing: 2)),
                            const SizedBox(height: 10),
                            Text(b.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                )),
                            const SizedBox(height: 8),
                            Text(b.subtitle,
                                style: const TextStyle(color: Colors.white70, fontSize: 11)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(b.icon, color: gold.withOpacity(.9), size: 75),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: current == i ? 23 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: current == i ? darkGold : Colors.black26,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerData {
  final String title, subtitle;
  final IconData icon;
  final List<Color> colors;
  const _BannerData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });
}

// PRODUCT IMAGE

class ProductImage extends StatelessWidget {
  final Product product;
  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: product.imageUrl.isNotEmpty
          ? Image.network(
              product.imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback(),
            )
          : fallback(),
    );
  }

  Widget fallback() => Container(
    color: const Color(0xFFF8F6F0),
    alignment: Alignment.center,
    child: Icon(product.icon, size: 65, color: gold),
  );
}

// PRODUCT DETAILS

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final Function(Map<String, String>, int) onAdd;
  final Function(Map<String, String>, int) onBuy;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onBuy,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final Map<String, String> selectedVariants = {};
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    for (final e in widget.product.variations.entries) {
      if (e.value.isNotEmpty) selectedVariants[e.key] = e.value.first;
    }
  }

  String get currentImage {
    for (final e in selectedVariants.entries) {
      final key = '${e.key}:${e.value}';
      if (widget.product.variationImages.containsKey(key)) {
        return widget.product.variationImages[key]!;
      }
    }
    return widget.product.imageUrl;
  }

  double get currentPrice {
    double extra = 0;
    for (final value in selectedVariants.values) {
      extra += widget.product.variationPrices[value] ?? 0;
    }
    return widget.product.price + extra;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 245,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: currentImage.isNotEmpty
                    ? Image.network(
                        currentImage,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(p.icon, size: 100, color: gold),
                      )
                    : Icon(p.icon, size: 100, color: gold),
              ),
            ),
            const SizedBox(height: 14),
            Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Wrap(
              spacing: 9,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('৳${currentPrice.toStringAsFixed(0)}',
                    style: const TextStyle(color: darkGold, fontSize: 22, fontWeight: FontWeight.bold)),
                if (p.oldPrice > p.price)
                  Text('৳${p.oldPrice.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
                if (p.discount > 0)
                  Text('${p.discount}% OFF',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 5),
            Text('🚚 Delivery: ${p.deliveryTime}', style: const TextStyle(fontSize: 12)),
            Text('📦 Shipping Fee: ৳${p.shippingFee.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 13),

            ...p.variations.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select ${entry.key}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: entry.value.map((value) => ChoiceChip(
                      label: Text(value, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      selected: selectedVariants[entry.key] == value,
                      selectedColor: gold.withOpacity(.8),
                      onSelected: (_) => setState(() => selectedVariants[entry.key] = value),
                    )).toList(),
                  ),
                ],
              ),
            )),

            Row(
              children: [
                const Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    if (quantity > 1) setState(() => quantity--);
                  },
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => quantity++),
                  icon: const Icon(Icons.add_circle_outline, color: darkGold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 43,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: black, foregroundColor: gold),
                      onPressed: () {
                        widget.onAdd(selectedVariants, quantity);
                        Navigator.pop(context);
                      },
                      child: const FittedBox(child: Text('Add to Cart')),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 43,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: black),
                      onPressed: () => widget.onBuy(selectedVariants, quantity),
                      child: const FittedBox(child: Text('Buy Now')),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(),
            const Text('Description',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            Text(p.description, style: const TextStyle(height: 1.5, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}

// CART

class CartScreen extends StatefulWidget {
  final Map<String, CartItem> cart;
  final Function(CartItem, int) onUpdate;
  final Function(CartItem) onRemove;
  final VoidCallback onCheckout;

  const CartScreen({
    super.key,
    required this.cart,
    required this.onUpdate,
    required this.onRemove,
    required this.onCheckout,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double get total => widget.cart.values.fold(0, (s, e) => s + e.total);

  @override
  Widget build(BuildContext context) {
    final items = widget.cart.values.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: items.isEmpty
          ? const Center(child: Text('Your cart is empty', style: TextStyle(fontSize: 18)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              Container(
                                width: 65, height: 70,
                                decoration: BoxDecoration(
                                  color: cream,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(item.product.icon, color: gold, size: 35),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    ...item.variants.entries.map((e) =>
                                      Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 11))),
                                    Text('৳${item.total.toStringAsFixed(0)}',
                                        style: const TextStyle(color: darkGold, fontWeight: FontWeight.bold)),
                                    TextButton(
                                      onPressed: () {
                                        widget.onRemove(item);
                                        setState(() {});
                                      },
                                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                      child: const Text('Remove item',
                                          style: TextStyle(color: Colors.red, fontSize: 11)),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      widget.onUpdate(item, 1);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.add_circle_outline, color: darkGold),
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      widget.onUpdate(item, -1);
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.remove_circle_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(17),
                  color: black,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('TOTAL AMOUNT', style: TextStyle(color: gold, fontSize: 11)),
                            Text('৳${total.toStringAsFixed(0)}',
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: black),
                        onPressed: widget.onCheckout,
                        child: const Text('Checkout'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// CHECKOUT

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
  final noteController = TextEditingController();

  String paymentMethod = 'Cash on Delivery';
  bool submitting = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void placeOrder() {
    if (!formKey.currentState!.validate()) return;

    setState(() => submitting = true);
    widget.onOrderPlaced();

    final orderNumber = 'YC${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 65, height: 65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: gold, width: 2),
                ),
                child: const Icon(Icons.check, color: gold, size: 38),
              ),
              const SizedBox(height: 17),
              const Text('ORDER CONFIRMED',
                  style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 9),
              const Text('Thank You for Shopping with Us!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Order Number: $orderNumber',
                  style: const TextStyle(color: gold, fontSize: 13)),
              const SizedBox(height: 13),
              const Text(
                'Your Choices-এর সঙ্গে থাকার জন্য আপনাকে আন্তরিক ধন্যবাদ। আপনার সন্তুষ্টিই আমাদের অগ্রাধিকার।',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 12),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: black),
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.pop(context);
                  },
                  child: const Text('CONTINUE SHOPPING'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget inputField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text, int lines = 1, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? 'Please enter $label' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(17),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Delivery Information',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              inputField('Full Name', nameController),
              inputField('Phone Number', phoneController, type: TextInputType.phone),
              inputField('Delivery Address', addressController, lines: 3),
              inputField('Order Note (Optional)', noteController, lines: 2, required: false),
              const SizedBox(height: 8),
              const Text('Payment Method',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              RadioListTile<String>(
                dense: true,
                value: 'Cash on Delivery',
                groupValue: paymentMethod,
                activeColor: darkGold,
                title: const Text('Cash on Delivery'),
                onChanged: (v) => setState(() => paymentMethod = v!),
              ),
              RadioListTile<String>(
                dense: true,
                value: 'Online Payment',
                groupValue: paymentMethod,
                activeColor: darkGold,
                title: const Text('Online Payment (Demo)'),
                onChanged: (v) => setState(() => paymentMethod = v!),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: black,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Order Total', style: TextStyle(color: gold, fontSize: 16)),
                    Text('৳${widget.total.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: black,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: submitting ? null : placeOrder,
                  child: const Text('CONFIRM ORDER',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'এটি বর্তমানে Demo Checkout। অর্ডার এখনো ওয়েবসাইটের Admin Panel-এ পাঠানো হচ্ছে না।',
                style: TextStyle(color: Colors.black54, fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// WISHLIST

class WishlistScreen extends StatelessWidget {
  final List<Product> products;
  final Function(Product) onOpen;

  const WishlistScreen({super.key, required this.products, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: products.isEmpty
          ? const Center(child: Text('Your wishlist is empty'))
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) {
                final p = products[i];
                return ListTile(
                  leading: Icon(p.icon, color: gold, size: 35),
                  title: Text(p.name),
                  subtitle: Text('৳${p.price.toStringAsFixed(0)}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 15),
                  onTap: () => onOpen(p),
                );
              },
            ),
    );
  }
}

// PROFILE

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(
            radius: 42,
            backgroundColor: gold,
            child: Icon(Icons.person, color: black, size: 45),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('Welcome to Your Choices',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 25),
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: darkGold),
              title: const Text('My Orders'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Order history will be available after website API connection.')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.message_outlined, color: darkGold),
              title: const Text('Messages'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Messages will be available after website API connection.')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.favorite_border, color: darkGold),
              title: const Text('Wishlist'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 15),
            ),
          ),
        ],
      ),
    );
  }
}
