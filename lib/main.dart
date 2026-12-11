
import 'package:flutter/material.dart';

void main() {
  runApp(const YourChoicesApp());
}

// ================= APP THEME =================

const gold = Color(0xFFD4AF37);
const black = Color(0xFF111111);
const cream = Color(0xFFFFFBF3);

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
          foregroundColor: Colors.white,
        ),
      ),
      home: const StoreHome(),
    );
  }
}

// ================= DATA MODELS =================

class Category {
  final int id;
  final String name;
  final int? parentId;
  final IconData icon;

  const Category(
    this.id,
    this.name,
    this.icon, {
    this.parentId,
  });
}

class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final String description;
  final IconData icon;
  final List<String> colors;
  final List<String> sizes;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
    this.colors = const ['Black', 'Gold'],
    this.sizes = const [],
  });
}

// ================= SAMPLE CATEGORIES =================

const categories = <Category>[
  Category(1, 'Electronics', Icons.devices),
  Category(2, 'Fashion', Icons.checkroom),
  Category(3, 'Beauty & Cosmetics', Icons.spa),
  Category(4, 'Mobile Accessories', Icons.phone_android,
      parentId: 1),
  Category(5, 'Headphones', Icons.headphones,
      parentId: 1),
  Category(6, 'Watches', Icons.watch,
      parentId: 2),
  Category(7, 'Skincare', Icons.face_retouching_natural,
      parentId: 3),
  Category(8, 'Mobile Phones', Icons.smartphone,
      parentId: 1),
  Category(9, 'Men Fashion', Icons.man,
      parentId: 2),
  Category(10, 'Women Fashion', Icons.woman,
      parentId: 2),
  Category(11, 'Home & Living', Icons.chair),
];

// ================= SAMPLE PRODUCTS =================

final products = <Product>[
  Product(
    id: 1,
    name: 'Wireless Earbuds',
    category: 'Headphones',
    price: 1250,
    description:
        'Premium wireless earbuds with a modern design and comfortable fit.',
    icon: Icons.headphones,
  ),
  Product(
    id: 2,
    name: 'Classic Smart Watch',
    category: 'Watches',
    price: 1850,
    description:
        'Stylish smart watch suitable for everyday use.',
    icon: Icons.watch,
    colors: ['Black', 'Gold', 'Silver'],
  ),
  Product(
    id: 3,
    name: 'Premium Phone Case',
    category: 'Mobile Accessories',
    price: 450,
    description:
        'Protective premium mobile phone case.',
    icon: Icons.phone_android,
    colors: ['Black', 'Blue', 'Gold'],
  ),
  Product(
    id: 4,
    name: 'Daily Skin Care Set',
    category: 'Skincare',
    price: 990,
    description:
        'A skincare collection for your daily routine.',
    icon: Icons.spa,
  ),
  Product(
    id: 5,
    name: 'Premium Headphones',
    category: 'Headphones',
    price: 2200,
    description:
        'Comfortable headphones with a stylish appearance.',
    icon: Icons.headphones,
    colors: ['Black', 'White'],
  ),
  Product(
    id: 6,
    name: 'Fashion Watch',
    category: 'Watches',
    price: 1500,
    description: 'Elegant watch for everyday fashion.',
    icon: Icons.watch,
    colors: ['Gold', 'Silver'],
  ),
  Product(
    id: 7,
    name: 'Mobile Charger',
    category: 'Mobile Accessories',
    price: 650,
    description: 'A convenient charging accessory.',
    icon: Icons.battery_charging_full,
  ),
  Product(
    id: 8,
    name: 'Fashion Collection',
    category: 'Men Fashion',
    price: 1750,
    description: 'Modern everyday fashion collection.',
    icon: Icons.checkroom,
    sizes: ['S', 'M', 'L', 'XL'],
  ),
];

// ================= HOME SCREEN =================

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});

  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int selectedTab = 0;

  final Map<int, int> cart = {};
  final List<Map<String, dynamic>> orders = [];

  bool loggedIn = false;
  String customerName = '';

  double get cartTotal {
    double total = 0;
    cart.forEach((id, quantity) {
      final product = products.firstWhere((p) => p.id == id);
      total += product.price * quantity;
    });
    return total;
  }

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} added to cart')),
    );
  }

  void changeQuantity(int id, int amount) {
    setState(() {
      final next = (cart[id] ?? 0) + amount;
      if (next <= 0) {
        cart.remove(id);
      } else {
        cart[id] = next;
      }
    });
  }

  void placeOrder(String name, String phone, String address) {
    if (cart.isEmpty) return;

    setState(() {
      orders.insert(0, {
        'number': DateTime.now().millisecondsSinceEpoch
            .toString(),
        'name': name,
        'phone': phone,
        'address': address,
        'total': cartTotal,
        'status': 'Pending',
        'items': Map<int, int>.from(cart),
        'date': DateTime.now().toString().substring(0, 16),
      });
      cart.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your order has been created locally!'),
      ),
    );

    setState(() => selectedTab = 3);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onAdd: addToCart,
        onProduct: openProduct,
        onCategory: (category) => openCategory(category),
      ),
      CategoriesPage(
        onCategory: openCategory,
      ),
      CartPage(
        cart: cart,
        total: cartTotal,
        onChange: changeQuantity,
        onCheckout: checkout,
      ),
      AccountPage(
        loggedIn: loggedIn,
        customerName: customerName,
        orders: orders,
        onLogin: login,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Choices',
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => selectedTab = 2),
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        backgroundColor: cream,
        indicatorColor: gold.withOpacity(0.18),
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
            icon: Icon(Icons.category_outlined),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          onAdd: () => addToCart(product),
        ),
      ),
    );
  }

  void openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsPage(
          category: category,
          onProduct: openProduct,
          onAdd: addToCart,
        ),
      ),
    );
  }

  void checkout() {
    if (cart.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          total: cartTotal,
          onPlaceOrder: placeOrder,
        ),
      ),
    );
  }

  void login(String name) {
    setState(() {
      loggedIn = true;
      customerName = name;
    });
  }
}

// ================= HOME PAGE =================

class HomePage extends StatelessWidget {
  final Function(Product) onAdd;
  final Function(Product) onProduct;
  final Function(Category) onCategory;

  const HomePage({
    super.key,
    required this.onAdd,
    required this.onProduct,
    required this.onCategory,
  });

  @override
  Widget build(BuildContext context) {
    final mainCategories =
        categories.where((c) => c.parentId == null).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: black,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR CHOICES',
                  style: TextStyle(
                    color: gold,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Discover Quality Products',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Shop your favourite products at affordable prices.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const SectionTitle('Categories'),
          const SizedBox(height: 12),
          SizedBox(
            height: 115,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: mainCategories.map((category) {
                return GestureDetector(
                  onTap: () => onCategory(category),
                  child: Container(
                    width: 115,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(category.icon, color: gold, size: 34),
                        const SizedBox(height: 8),
                        Text(
                          category.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 25),
          const SectionTitle('Featured Products'),
          const SizedBox(height: 12),
          ProductGrid(
            items: products,
            onAdd: onAdd,
            onProduct: onProduct,
          ),
        ],
      ),
    );
  }
}

// ================= SHARED WIDGETS =================

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: black,
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final Function(Product) onAdd;
  final Function(Product) onProduct;

  const ProductGrid({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onProduct,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('No products found.'));
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return GestureDetector(
          onTap: () => onProduct(product),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Center(
                    child: Icon(
                      product.icon,
                      color: gold,
                      size: 65,
                    ),
                  ),
                ),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '৳ ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Color(0xFF99751B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: black,
                      foregroundColor: gold,
                    ),
                    onPressed: () => onAdd(product),
                    child: const Text('Add to Cart'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ================= CATEGORY PAGE =================

class CategoriesPage extends StatelessWidget {
  final Function(Category) onCategory;

  const CategoriesPage({
    super.key,
    required this.onCategory,
  });

  @override
  Widget build(BuildContext context) {
    final mainCategories =
        categories.where((c) => c.parentId == null).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle('All Categories'),
        const SizedBox(height: 12),
        ...mainCategories.map((category) {
          final children = categories
              .where((c) => c.parentId == category.id)
              .toList();

          return Card(
            color: Colors.white,
            child: ExpansionTile(
              leading: Icon(category.icon, color: gold),
              title: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                ListTile(
                  title: Text('All ${category.name}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => onCategory(category),
                ),
                ...children.map(
                  (child) => ListTile(
                    leading: Icon(child.icon, color: gold),
                    title: Text(child.name),
                    onTap: () => onCategory(child),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ================= CATEGORY PRODUCTS =================

class CategoryProductsPage extends StatefulWidget {
  final Category category;
  final Function(Product) onProduct;
  final Function(Product) onAdd;

  const CategoryProductsPage({
    super.key,
    required this.category,
    required this.onProduct,
    required this.onAdd,
  });

  @override
  State<CategoryProductsPage> createState() =>
      _CategoryProductsPageState();
}

class _CategoryProductsPageState
    extends State<CategoryProductsPage> {
  @override
  Widget build(BuildContext context) {
    final childIds = categories
        .where((c) => c.parentId == widget.category.id)
        .map((c) => c.id)
        .toList();

    final childNames = categories
        .where((c) => c.parentId == widget.category.id)
        .map((c) => c.name)
        .toList();

    final isMain = widget.category.parentId == null;

    final filtered = products.where((p) {
      if (isMain) {
        return p.category == widget.category.name ||
            childNames.contains(p.category);
      }
      return p.category == widget.category.name;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (childNames.isNotEmpty) ...[
              const SectionTitle('Subcategories'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories
                    .where((c) => childIds.contains(c.id))
                    .map(
                      (c) => ActionChip(
                        avatar: Icon(c.icon, color: gold, size: 18),
                        label: Text(c.name),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryProductsPage(
                              category: c,
                              onProduct: widget.onProduct,
                              onAdd: widget.onAdd,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
            ],
            SectionTitle('Products (${filtered.length})'),
            const SizedBox(height: 12),
            ProductGrid(
              items: filtered,
              onAdd: widget.onAdd,
              onProduct: widget.onProduct,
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
  final VoidCallback onAdd;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  State<ProductDetailsPage> createState() =>
      _ProductDetailsPageState();
}

class _ProductDetailsPageState
    extends State<ProductDetailsPage> {
  String? selectedColor;
  String? selectedSize;
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(product.icon, color: gold, size: 110),
          ),
          const SizedBox(height: 22),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '৳ ${product.price.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 22,
              color: Color(0xFF99751B),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle('Description'),
          const SizedBox(height: 8),
          Text(product.description),
          if (product.colors.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionTitle('Select Color'),
            Wrap(
              spacing: 8,
              children: product.colors.map((color) {
                return ChoiceChip(
                  label: Text(color),
                  selected: selectedColor == color,
                  onSelected: (_) =>
                      setState(() => selectedColor = color),
                );
              }).toList(),
            ),
          ],
          if (product.sizes.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionTitle('Select Size'),
            Wrap(
              spacing: 8,
              children: product.sizes.map((size) {
                return ChoiceChip(
                  label: Text(size),
                  selected: selectedSize == size,
                  onSelected: (_) =>
                      setState(() => selectedSize = size),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Quantity',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => setState(() {
                  if (quantity > 1) quantity--;
                }),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$quantity'),
              IconButton(
                onPressed: () => setState(() => quantity++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: black,
              foregroundColor: gold,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () {
              if (product.sizes.isNotEmpty && selectedSize == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a size')),
                );
                return;
              }

              for (int i = 0; i < quantity; i++) {
                widget.onAdd();
              }
              Navigator.pop(context);
            },
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}

// ================= SHOPPING CART =================

class CartPage extends StatelessWidget {
  final Map<int, int> cart;
  final double total;
  final Function(int, int) onChange;
  final VoidCallback onCheckout;

  const CartPage({
    super.key,
    required this.cart,
    required this.total,
    required this.onChange,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final ids = cart.keys.toList();

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: SectionTitle('Shopping Cart'),
        ),
        Expanded(
          child: ids.isEmpty
              ? const Center(
                  child: Text('Your cart is empty.'),
                )
              : ListView.builder(
                  itemCount: ids.length,
                  itemBuilder: (context, index) {
                    final id = ids[index];
                    final product =
                        products.firstWhere((p) => p.id == id);
                    final quantity = cart[id]!;

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: Icon(product.icon, color: gold, size: 35),
                        title: Text(product.name),
                        subtitle: Text(
                          '৳ ${product.price.toStringAsFixed(0)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => onChange(id, -1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('$quantity'),
                            IconButton(
                              onPressed: () => onChange(id, 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (ids.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text('৳ ${total.toStringAsFixed(0)}'),
                  ],
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: black,
                      foregroundColor: gold,
                      padding: const EdgeInsets.all(16),
                    ),
                    onPressed: onCheckout,
                    child: const Text('Proceed to Checkout'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ================= CHECKOUT =================

class CheckoutPage extends StatefulWidget {
  final double total;
  final Function(String, String, String) onPlaceOrder;

  const CheckoutPage({
    super.key,
    required this.total,
    required this.onPlaceOrder,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Widget input(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionTitle('Delivery Information'),
          const SizedBox(height: 20),
          input('Full Name', nameController),
          input('Phone Number', phoneController,
              keyboard: TextInputType.phone),
          input('Full Delivery Address', addressController),
          const SizedBox(height: 15),
          const Text('Payment Method'),
          const Card(
            child: ListTile(
              leading: Icon(Icons.payments_outlined, color: gold),
              title: Text('Cash on Delivery'),
              subtitle: Text('Pay when your order arrives'),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Subtotal: ৳ ${widget.total.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: black,
              foregroundColor: gold,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () {
              if (nameController.text.trim().isEmpty ||
                  phoneController.text.trim().isEmpty ||
                  addressController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete all fields'),
                  ),
                );
                return;
              }

              widget.onPlaceOrder(
                nameController.text.trim(),
                phoneController.text.trim(),
                addressController.text.trim(),
              );

              Navigator.pop(context);
            },
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }
}

// ================= ACCOUNT & ORDERS =================

class AccountPage extends StatelessWidget {
  final bool loggedIn;
  final String customerName;
  final List<Map<String, dynamic>> orders;
  final Function(String) onLogin;

  const AccountPage({
    super.key,
    required this.loggedIn,
    required this.customerName,
    required this.orders,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 15),
        CircleAvatar(
          radius: 43,
          backgroundColor: gold.withOpacity(0.2),
          child: const Icon(Icons.person, size: 50, color: gold),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            loggedIn ? customerName : 'Welcome to Your Choices',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (!loggedIn)
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginPage(onLogin: onLogin),
                ),
              );
            },
            child: const Text('Login / Register'),
          ),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.receipt_long, color: gold),
            title: const Text('My Orders'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrdersPage(orders: orders),
                ),
              );
            },
          ),
        ),
        const Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.location_on_outlined, color: gold),
            title: Text('Delivery Address'),
          ),
        ),
        const Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.support_agent, color: gold),
            title: Text('Customer Support'),
          ),
        ),
        const Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.info_outline, color: gold),
            title: Text('About Your Choices'),
          ),
        ),
      ],
    );
  }
}

// ================= LOGIN =================

class LoginPage extends StatefulWidget {
  final Function(String) onLogin;

  const LoginPage({super.key, required this.onLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Account')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.person, color: gold, size: 75),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: black,
                  foregroundColor: gold,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: () {
                  if (nameController.text.trim().isEmpty ||
                      phoneController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter your name and phone'),
                      ),
                    );
                    return;
                  }

                  widget.onLogin(nameController.text.trim());
                  Navigator.pop(context);
                },
                child: const Text('Continue'),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Demo login only. Real account authentication requires the website API.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ================= ORDER HISTORY =================

class OrdersPage extends StatelessWidget {
  final List<Map<String, dynamic>> orders;

  const OrdersPage({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No orders yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(
                      Icons.shopping_bag_outlined,
                      color: gold,
                    ),
                    title: Text(
                      'Order #${order['number']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '৳ ${order['total'].toStringAsFixed(0)}'
                      '\n${order['date']}',
                    ),
                    trailing: Text(
                      order['status'],
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
