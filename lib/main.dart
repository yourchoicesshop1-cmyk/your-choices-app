
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const YourChoicesApp());
}

const Color gold = Color(0xFFD4AF37);
const Color black = Color(0xFF101010);
const Color cream = Color(0xFFFFFDF5);

class Product {
  final String name;
  final double price;
  final String category;
  final IconData icon;

  const Product({
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
  });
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
  int currentSlide = 0;

  final PageController pageController = PageController();
  Timer? sliderTimer;

  final Map<String, int> cart = {};

  final List<String> categories = [
    'All',
    'Electronics',
    'Fashion',
    'Cosmetics',
    'Watches',
    'Accessories',
    'Home & Living',
  ];

  final List<Product> products = const [
    Product(
      name: 'Wireless Earbuds',
      price: 1250,
      category: 'Electronics',
      icon: Icons.headphones,
    ),
    Product(
      name: 'Smart Watch',
      price: 1850,
      category: 'Watches',
      icon: Icons.watch,
    ),
    Product(
      name: 'Premium Sunglasses',
      price: 950,
      category: 'Fashion',
      icon: Icons.visibility,
    ),
    Product(
      name: 'Smart Phone',
      price: 12500,
      category: 'Electronics',
      icon: Icons.smartphone,
    ),
    Product(
      name: 'Beauty Skin Care',
      price: 1450,
      category: 'Cosmetics',
      icon: Icons.spa,
    ),
    Product(
      name: 'Mobile Accessories',
      price: 650,
      category: 'Accessories',
      icon: Icons.cable,
    ),
    Product(
      name: 'Fashion Bag',
      price: 2200,
      category: 'Fashion',
      icon: Icons.shopping_bag,
    ),
    Product(
      name: 'Home Decor',
      price: 1800,
      category: 'Home & Living',
      icon: Icons.chair,
    ),
  ];

  final List<Map<String, dynamic>> banners = [
    {
      'title': 'FASHION & BEAUTY',
      'subtitle': 'Discover Your Elegant Style',
      'icon': Icons.shopping_bag,
    },
    {
      'title': 'MOBILE ACCESSORIES',
      'subtitle': 'Upgrade Your Everyday Life',
      'icon': Icons.headphones,
    },
    {
      'title': 'ELECTRONICS',
      'subtitle': 'Explore Modern Technology',
      'icon': Icons.devices,
    },
  ];

  @override
  void initState() {
    super.initState();

    sliderTimer = Timer.periodic(
      const Duration(seconds: 4),
      (timer) {
        if (!mounted || !pageController.hasClients) return;

        final nextPage = (currentSlide + 1) % banners.length;

        pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    sliderTimer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  int get cartCount {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  double get cartTotal {
    double total = 0;

    for (final product in products) {
      total += product.price * (cart[product.name] ?? 0);
    }

    return total;
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesCategory = selectedCategory == 'All' ||
          product.category == selectedCategory;

      final matchesSearch = product.name
          .toLowerCase()
          .contains(searchQuery.trim().toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  void addToCart(Product product) {
    setState(() {
      cart[product.name] = (cart[product.name] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
        backgroundColor: black,
      ),
    );
  }

  void removeFromCart(Product product) {
    setState(() {
      final quantity = cart[product.name] ?? 0;

      if (quantity > 1) {
        cart[product.name] = quantity - 1;
      } else {
        cart.remove(product.name);
      }
    });
  }

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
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
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.white,
                  size: 29,
                ),
                onPressed: () => changePage(2),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: gold,
                      shape: BoxShape.circle,
                    ),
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
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          homePage(),
          categoriesPage(),
          cartPage(),
          accountPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: changePage,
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
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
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
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          searchBox(),

          const SizedBox(height: 20),

          cartSummaryBox(),

          const SizedBox(height: 25),

          welcomeBanner(),

          const SizedBox(height: 28),

          sectionTitle('Categories'),

          const SizedBox(height: 14),

          categoryList(),

          const SizedBox(height: 28),

          sectionTitle('Explore Collections'),

          const SizedBox(height: 14),

          sliderWidget(),

          const SizedBox(height: 12),

          sliderIndicators(),

          const SizedBox(height: 28),

          sectionTitle(
            searchQuery.isEmpty ? 'Featured Products' : 'Search Results',
          ),

          const SizedBox(height: 15),

          if (filteredProducts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'No products found',
                  style: TextStyle(fontSize: 16),
                ),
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
                childAspectRatio: 0.70,
                crossAxisSpacing: 13,
                mainAxisSpacing: 13,
              ),
              itemBuilder: (context, index) {
                return productCard(filteredProducts[index]);
              },
            ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: gold, width: 1.3),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            searchQuery = value;
            selectedCategory = 'All';
          });
        },
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          border: InputBorder.none,
          icon: const Icon(Icons.search, color: gold, size: 27),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close, color: gold),
            onPressed: () {
              setState(() {
                searchQuery = '';
              });
            },
          ),
        ),
      ),
    );
  }

  Widget cartSummaryBox() {
    return InkWell(
      onTap: () => changePage(2),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold, width: 1),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.shopping_cart,
              color: gold,
              size: 34,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Shopping Cart',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$cartCount items in your cart',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'TOTAL',
                  style: TextStyle(
                    color: gold,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '৳${cartTotal.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget welcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF101010),
            Color(0xFF302819),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CHOICES',
            style: TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: 17),
          Text(
            'Discover Quality Products',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Explore your favourite collections at affordable prices.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget categoryList() {
    return SizedBox(
      height: 125,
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
    );
  }

  Widget categoryCard(String name, IconData icon) {
    final selected = selectedCategory == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = selected ? 'All' : name;
          searchQuery = '';
        });
      },
      child: Container(
        width: 115,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? black : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? gold : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: gold,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: selected ? Colors.white : black,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sliderWidget() {
    return SizedBox(
      height: 180,
      child: PageView.builder(
        controller: pageController,
        itemCount: banners.length,
        onPageChanged: (index) {
          setState(() {
            currentSlide = index;
          });
        },
        itemBuilder: (context, index) {
          final banner = banners[index];

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF101010),
                  Color(0xFF352B18),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        banner['title'],
                        style: const TextStyle(
                          color: gold,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        banner['subtitle'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'EXPLORE NOW  →',
                        style: TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  banner['icon'],
                  color: gold,
                  size: 65,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget sliderIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        banners.length,
        (index) {
          final active = currentSlide == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 7,
            width: active ? 24 : 7,
            decoration: BoxDecoration(
              color: active ? gold : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          );
        },
      ),
    );
  }

  Widget productCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: Icon(
                product.icon,
                size: 72,
                color: gold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: black,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '৳${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: gold,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => addToCart(product),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.add_shopping_cart,
                      color: gold,
                      size: 20,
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

  Widget categoriesPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        sectionTitle('All Categories'),
        const SizedBox(height: 15),
        ...categories.where((c) => c != 'All').map(
          (category) => Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.category,
                color: gold,
              ),
              title: Text(category),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  searchQuery = '';
                  selectedIndex = 0;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget cartPage() {
    final cartProducts = products
        .where((p) => (cart[p.name] ?? 0) > 0)
        .toList();

    if (cartProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 75,
              color: gold,
            ),
            SizedBox(height: 15),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(15),
            children: [
              sectionTitle('My Cart'),
              const SizedBox(height: 15),
              ...cartProducts.map((product) {
                final quantity = cart[product.name] ?? 0;

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          product.icon,
                          size: 40,
                          color: gold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '৳${product.price.toStringAsFixed(0)}',
                                style: const TextStyle(color: gold),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => removeFromCart(product),
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => addToCart(product),
                          icon: const Icon(
                            Icons.add_circle_outline,
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          color: black,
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
                    '৳${cartTotal.toStringAsFixed(0)}',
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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Checkout will be connected later.',
                      ),
                    ),
                  );
                },
                child: const Text('Checkout'),
              ),
            ],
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
            child: Icon(
              Icons.person,
              color: black,
              size: 50,
            ),
          ),
          SizedBox(height: 15),
          Text(
            'Welcome to Your Choices',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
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
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
