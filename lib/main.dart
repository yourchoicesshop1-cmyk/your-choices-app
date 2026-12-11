
import 'package:flutter/material.dart';

void main() => runApp(const YourChoicesApp());

const gold = Color(0xFFD4AF37);
const black = Color(0xFF101010);
const cream = Color(0xFFFFFDF5);

class Product {
  final String name, category, description, imageUrl, deliveryTime;
  final double price, oldPrice, shippingFee;
  final IconData icon;
  final Map<String, List<String>> variations;
  final Map<String, String> variationImages;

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
  });

  int get discount => oldPrice > price
      ? ((oldPrice - price) / oldPrice * 100).round()
      : 0;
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

  double get total => (product.price + product.shippingFee) * quantity;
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

  final searchController = TextEditingController();
  final Map<String, CartItem> cart = {};

  final categories = const [
    'All',
    'Electronics',
    'Fashion',
    'Cosmetics',
    'Watches',
    'Accessories',
    'Home & Living',
  ];

  // আসল ছবির URL imageUrl-এ বসাতে হবে।
  // পরে ওয়েবসাইটের API থেকে ছবিগুলো স্বয়ংক্রিয়ভাবে আসবে।

  final List<Product> products = const [
    Product(
      name: 'Wireless Earbuds',
      category: 'Electronics',
      price: 1250,
      oldPrice: 1600,
      shippingFee: 60,
      deliveryTime: '৩–৫ দিন',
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
      price: 1850,
      oldPrice: 2500,
      shippingFee: 70,
      deliveryTime: '৩–৫ দিন',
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
      price: 950,
      oldPrice: 1200,
      shippingFee: 50,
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
      price: 12500,
      oldPrice: 14000,
      shippingFee: 100,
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
      price: 1450,
      oldPrice: 1800,
      shippingFee: 60,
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
      price: 650,
      oldPrice: 850,
      shippingFee: 50,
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
      price: 2200,
      oldPrice: 2800,
      shippingFee: 80,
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
      price: 1800,
      oldPrice: 2200,
      shippingFee: 80,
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
      final searchMatch = p.name.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
      return categoryMatch && searchMatch;
    }).toList();
  }

  void addToCart(
    Product product,
    Map<String, String> variants, {
    int quantity = 1,
  }) {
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
        duration: const Duration(seconds: 1),
        backgroundColor: black,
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  total: (product.price + product.shippingFee) * quantity,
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
                onPressed: openCart,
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
          shopPage(),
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
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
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
          productGrid(filteredProducts),
        ],
      ),
    );
  }

  Widget shopPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),
          const SizedBox(height: 18),
          sectionTitle('All Products'),
          const SizedBox(height: 14),
          productGrid(filteredProducts),
        ],
      ),
    );
  }

  Widget productGrid(List<Product> list) {
    if (list.isEmpty) {
      return const Center(child: Text('No products found'));
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 405,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (_, i) => productCard(list[i]),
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
          border: Border.all(
            color: active ? gold : Colors.transparent,
          ),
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => openProduct(p),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(product: p),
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 7, 9, 0),
            child: Text(
              p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 4, 9, 0),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              children: [
                Text(
                  '৳${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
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
            padding: const EdgeInsets.fromLTRB(9, 4, 9, 0),
            child: Text(
              '🚚 Delivery: ${p.deliveryTime}',
              style: const TextStyle(fontSize: 10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 2, 9, 0),
            child: Text(
              '📦 Shipping Fee: ৳${p.shippingFee.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 6, 7, 0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: black,
                        foregroundColor: gold,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () {
                        final variants = {
                          for (final entry in p.variations.entries)
                            entry.key: entry.value.first,
                        };
                        addToCart(p, variants);
                      },
                      child: const FittedBox(
                        child: Text('Add to Cart'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: black,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => openProduct(p),
                      child: const FittedBox(
                        child: Text('Buy Now'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 6, 9, 7),
            child: Text(
              p.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                color: Colors.black54,
              ),
            ),
          ),
        ],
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
                  selectedIndex = 2;
                });
              },
            ),
          ),
        ),
      ],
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

// PRODUCT IMAGE

class ProductImage extends StatelessWidget {
  final Product product;

  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(15),
      ),
      child: product.imageUrl.isNotEmpty
          ? Image.network(
              product.imageUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => fallback(),
            )
          : fallback(),
    );
  }

  Widget fallback() {
    return Container(
      color: Colors.white,
      alignment: Alignment.center,
      child: Icon(product.icon, size: 70, color: gold),
    );
  }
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
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final Map<String, String> selectedVariants = {};
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    for (final entry in widget.product.variations.entries) {
      if (entry.value.isNotEmpty) {
        selectedVariants[entry.key] = entry.value.first;
      }
    }
  }

  String get currentImage {
    final p = widget.product;
    for (final entry in selectedVariants.entries) {
      final key = '${entry.key}:${entry.value}';
      if (p.variationImages.containsKey(key)) {
        return p.variationImages[key]!;
      }
    }
    return p.imageUrl;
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 270,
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
                        errorBuilder: (_, __, ___) => Icon(
                          p.icon,
                          size: 110,
                          color: gold,
                        ),
                      )
                    : Icon(p.icon, size: 110, color: gold),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              p.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 9,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '৳${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (p.oldPrice > p.price)
                  Text(
                    '৳${p.oldPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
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
            const SizedBox(height: 10),
            Text('🚚 Delivery Time: ${p.deliveryTime}'),
            const SizedBox(height: 5),
            Text('📦 Shipping Fee: ৳${p.shippingFee.toStringAsFixed(0)}'),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(p.description),
            const SizedBox(height: 22),

            // সব পণ্যের ভ্যারিয়েশন এখানে দেখাবে।
            ...p.variations.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select ${entry.key}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 7,
                      children: entry.value.map((value) {
                        return ChoiceChip(
                          label: Text(value),
                          selected: selectedVariants[entry.key] == value,
                          selectedColor: gold,
                          onSelected: (_) {
                            setState(() {
                              selectedVariants[entry.key] = value;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            }),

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
                Text('$quantity', style: const TextStyle(fontSize: 18)),
                IconButton(
                  onPressed: () => setState(() => quantity++),
                  icon: const Icon(Icons.add_circle_outline, color: gold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: black,
                      foregroundColor: gold,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: () {
                      widget.onAdd(selectedVariants, quantity);
                      Navigator.pop(context);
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
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: () =>
                        widget.onBuy(selectedVariants, quantity),
                    child: const Text('BUY NOW'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// CART SCREEN

class CartScreen extends StatelessWidget {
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

  double get total =>
      cart.values.fold(0, (sum, item) => sum + item.total);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: gold,
        title: const Text('My Cart'),
      ),
      body: cart.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 19),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: cart.values.map((item) {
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
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    ...item.variants.entries.map(
                                      (e) => Text(
                                        '${e.key}: ${e.value}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    Text(
                                      '৳${item.total.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        color: gold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => onRemove(item),
                                      child: const Text(
                                        'Remove',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => onUpdate(item, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${item.quantity}'),
                              IconButton(
                                onPressed: () => onUpdate(item, 1),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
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
                          const Text(
                            'Total Amount',
                            style: TextStyle(color: gold),
                          ),
                          Text(
                            '৳${total.toStringAsFixed(0)}',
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
                        onPressed: onCheckout,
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
          'Your demo order has been submitted. Website connection is not active yet.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('OK', style: TextStyle(color: gold)),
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
        foregroundColor: gold,
        title: const Text('Checkout'),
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
