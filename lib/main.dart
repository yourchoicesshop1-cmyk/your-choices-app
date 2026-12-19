import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const black = Color(0xFF090909);
const panel = Color(0xFF171717);
const gold = Color(0xFFD4AF37);
const lightGold = Color(0xFFF4D675);
const cream = Color(0xFFFFF8E7);

final ValueNotifier<bool> isBangla = ValueNotifier<bool>(true);
String tr(String bn, String en) => isBangla.value ? bn : en;

// App-side category hierarchy: Parent > Subcategory > Sub-subcategory.
const Map<String, Map<String, List<String>>> shopCategoryTree = {
  'Fashion': {
    "Men's Fashion": ['Men Clothing', 'Men Shoes', 'Men Bags', 'Men Accessories'],
    "Women's Fashion": ['Women Clothing', 'Women Shoes', 'Women Bags', 'Women Accessories'],
    "Kids Fashion": ['Kids Clothing', 'Kids Shoes', 'Kids Accessories'],
  },
  'Electronics': {
    'Mobile Phones & Tablets': ['Smartphones', 'Tablets', 'Phone Gadgets'],
    'Computers & Accessories': ['Laptops', 'Keyboards & Mouse', 'Computer Accessories'],
    'Audio Devices': ['Earbuds', 'Headphones', 'Speakers'],
    'Smart Gadgets': ['Smart Watches', 'Fitness Bands', 'Other Gadgets'],
  },
  'Mobile Accessories': {
    'Phone Protection': ['Phone Covers', 'Screen Protectors'],
    'Charging': ['Chargers', 'Cables', 'Power Banks'],
    'Mobile Gadgets': ['Phone Holders', 'Other Mobile Accessories'],
  },
  'Beauty & Cosmetics': {
    'Skincare': ['Face Care', 'Body Care', 'Sunscreen'],
    'Makeup': ['Face Makeup', 'Eye Makeup', 'Lip Makeup'],
    'Hair Care': ['Hair Tools', 'Hair Products'],
  },
  'Automobile & Motorcycle': {
    'Car Accessories': ['Car Interior', 'Car Exterior', 'Car Electronics'],
    'Motorcycle Accessories': ['Bike Parts', 'Riding Gear', 'Bike Gadgets'],
  },
  'Watches': {
    "Men's Watches": ['Analog Watches', 'Digital Watches', 'Luxury Watches'],
    "Women's Watches": ['Analog Watches', 'Digital Watches', 'Fashion Watches'],
    'Watch Accessories': ['Watch Straps', 'Watch Tools'],
  },
  'Pet Products': {
    'Dogs': ['Dog Toys', 'Dog Clothing', 'Dog Feeding'],
    'Cats': ['Cat Toys', 'Cat Feeding', 'Cat Accessories'],
    'Pet Accessories': ['Collars & Leashes', 'Grooming', 'Pet Travel'],
  },
  'Home & Living': {
    'Home Decor': ['Wall Decor', 'Lighting', 'Decor Accessories'],
    'Kitchen & Dining': ['Kitchen Tools', 'Cookware', 'Dining Accessories'],
    'Furniture & Storage': ['Furniture', 'Storage & Organization'],
    'Home Improvement': ['Cleaning', 'Bathroom Accessories'],
  },
};

String _normalizeCategoryText(String value) => value
    .toLowerCase()
    .replaceAll('&', ' and ')
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String _mapWebsiteCategoryToApp(String rawCategory, String productName) {
  String? classify(String value) {
    final text = _normalizeCategoryText(value);
    bool has(List<String> words) => words.any((word) => text.contains(_normalizeCategoryText(word)));
    if (has(['pet', 'dog', 'cat', 'bird', 'aquarium', 'puppy', 'kitten', 'pet supplies'])) return 'Pet Products';
    if (has(['motorcycle', 'motorbike', 'car accessories', 'automotive', 'automobile', 'vehicle', 'bike parts', 'car parts', 'riding gear'])) return 'Automobile & Motorcycle';
    if (has(['smart watch', 'smartwatch', 'wrist watch', 'wristwatch', 'watch strap', 'watch band', 'watch'])) return 'Watches';
    if (has(['beauty', 'cosmetic', 'skincare', 'skin care', 'makeup', 'hair care', 'haircare', 'lipstick', 'mascara', 'serum', 'moisturizer', 'sunscreen'])) return 'Beauty & Cosmetics';
    if (has(['phone case', 'phone cover', 'mobile cover', 'screen protector', 'tempered glass', 'charger', 'charging cable', 'usb cable', 'power bank', 'phone holder', 'mobile accessories', 'mobile accessory', 'earphone case'])) return 'Mobile Accessories';
    if (has(['fashion', 'clothing', 'apparel', 'men wear', 'women wear', 'shoes', 'handbag', 'dress', 'jacket', 'shirt', 'pants', 'jeans', 'saree', 'kurti', 'sneaker', 'backpack'])) return 'Fashion';
    if (has(['home and living', 'home decor', 'kitchen', 'dining', 'furniture', 'storage', 'decor', 'cookware', 'cleaning', 'bathroom', 'bedsheet', 'pillow', 'lamp', 'home improvement'])) return 'Home & Living';
    if (has(['electronics', 'electronic', 'smartphone', 'mobile phone', 'cell phone', 'tablet', 'ipad', 'computer', 'laptop', 'keyboard', 'mouse', 'earbud', 'headphone', 'speaker', 'camera', 'projector', 'electrical appliance', 'gadget'])) return 'Electronics';
    return null;
  }

  return classify(rawCategory) ?? classify(productName) ?? 'Other';
}

void main() => runApp(const YourChoicesApp());

class Product {
  final int id;
  final String name, category, description, image;
  final double price, oldPrice, rating;
  final int stock;
  final String subcategory;
  final String subsubcategory;
  final String source;
  final String affiliateUrl;
  final List<String> variations;
  final List<String> galleryImages;
  final Map<String, String> variationImages;
  final List<String> sizes;
  final int reviewCount;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.variations,
    this.rating = 0,
    this.stock = 0,
    this.subcategory = '',
    this.subsubcategory = '',
    this.source = 'own',
    this.affiliateUrl = '',
    this.galleryImages = const [],
    this.variationImages = const {},
    this.sizes = const [],
    this.reviewCount = 0,
  });

  static String _nameOf(dynamic value) {
    if (value is String) return value.trim();
    if (value is Map) {
      final v = value['name'] ?? value['title'] ?? value['value'] ?? value['label'];
      return v?.toString().trim() ?? '';
    }
    return '';
  }

  static double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryValue = json['category'] ?? json['category_name'] ??
        json['categoryName'] ?? json['product_category'] ?? json['category_title'];
    String rawCategory = _nameOf(categoryValue);
    if (rawCategory.isEmpty && json['categories'] is List && (json['categories'] as List).isNotEmpty) {
      rawCategory = (json['categories'] as List).map(_nameOf).where((v) => v.isNotEmpty).join(' ');
    }
    if (rawCategory.isEmpty && json['category'] is Map) {
      final categoryMap = Map<String, dynamic>.from(json['category'] as Map);
      rawCategory = _nameOf(categoryMap['name'] ?? categoryMap['title'] ?? categoryMap['category_name']);
    }
    final category = _mapWebsiteCategoryToApp(rawCategory, (json['name'] ?? '').toString());

    final subValue = json['subCategory'] ?? json['subcategory'] ?? json['sub_category'];
    final subcategory = _nameOf(subValue);
    final subSubValue = json['subSubCategory'] ?? json['sub_subcategory'] ?? json['subsubcategory'];
    final subsubcategory = _nameOf(subSubValue);

    String image = (json['picture_url'] ?? json['picture'] ?? json['image'] ?? json['thumbnail'] ?? '').toString();
    if (image.isEmpty && json['galleries'] is List && (json['galleries'] as List).isNotEmpty) {
      final first = (json['galleries'] as List).first;
      if (first is Map) image = (first['picture_url'] ?? first['image_url'] ?? first['image'] ?? first['picture'] ?? '').toString();
    }

    final galleryImages = <String>[];
    final rawGallery = json['galleries'] ?? json['gallery'] ?? json['images'];
    if (rawGallery is List) {
      for (final entry in rawGallery) {
        final url = entry is Map
            ? (entry['picture_url'] ?? entry['image_url'] ?? entry['image'] ?? entry['picture'] ?? entry['url'] ?? '').toString()
            : entry.toString();
        if (url.startsWith('http') && !galleryImages.contains(url)) galleryImages.add(url);
      }
    }
    if (image.startsWith('http') && !galleryImages.contains(image)) galleryImages.insert(0, image);

    final variationImages = <String, String>{};
    final rawVariantImages = json['variants'] ?? json['product_variants'] ?? json['skus'];
    if (rawVariantImages is List) {
      for (final entry in rawVariantImages) {
        if (entry is! Map) continue;
        final name = _nameOf(entry['color'] ?? entry['attribute_value'] ?? entry['value'] ?? entry['name'] ?? entry['variant_name']);
        final url = (entry['image'] ?? entry['image_url'] ?? entry['picture'] ?? entry['picture_url'] ?? '').toString();
        if (name.isNotEmpty && url.startsWith('http')) variationImages[name] = url;
      }
    }

    final price = _number(json['final_price'] ?? json['price']);
    final discount = _number(json['discount_amount'] ?? json['discount']);
    final discountType = (json['discount_type'] ?? 'amount').toString().toLowerCase();
    double oldPrice = price;
    if (discount > 0) {
      if (discountType.contains('percent')) {
        oldPrice = discount < 100 ? price / (1 - discount / 100) : price;
      } else {
        oldPrice = price + discount;
      }
    }

    final rawVariations = json['variations'] ?? json['variation'] ?? json['attributes'];
    final variationNames = <String>[];
    if (rawVariations is List) {
      for (final item in rawVariations) {
        if (item is Map) {
          final attributeName = (item['attribute_name'] ?? item['attribute'] ??
              item['type'] ?? item['name'] ?? item['title'] ?? '').toString().toLowerCase();
          final isSizeAttribute = attributeName.contains('size') || attributeName.contains('সাইজ');
          final values = item['values'] ?? item['options'];
          if (values is List && !isSizeAttribute) {
            for (final value in values) {
              final name = _nameOf(value);
              if (name.isNotEmpty && !variationNames.contains(name)) variationNames.add(name);
            }
          }
          final name = _nameOf(item['value'] ?? item['attribute_value'] ?? item['color'] ?? (isSizeAttribute ? null : item['size']) ?? (isSizeAttribute ? null : item['name']) ?? item['title']);
          if (name.isNotEmpty && !variationNames.contains(name)) variationNames.add(name);
        } else {
          final name = item.toString().trim();
          if (name.isNotEmpty && !variationNames.contains(name)) variationNames.add(name);
        }
      }
    }
    if (variationNames.isEmpty) variationNames.add('Default');

    const supportedSizeOrder = ['S', 'M', 'L', 'XL', 'XXL', '3XL'];
    final foundSizes = <String>{};
    void addSize(dynamic value) {
      final raw = _nameOf(value).toUpperCase().replaceAll(' ', '');
      if (supportedSizeOrder.contains(raw)) foundSizes.add(raw);
    }
    final rawSizes = json['sizes'] ?? json['available_sizes'] ??
        json['size_options'] ?? json['product_sizes'];
    if (rawSizes is List) {
      for (final value in rawSizes) addSize(value);
    } else if (rawSizes is String) {
      for (final value in rawSizes.split(RegExp(r'[,|/]'))) addSize(value);
    }
    if (rawVariations is List) {
      for (final item in rawVariations) {
        if (item is! Map) continue;
        final attributeName = (item['attribute_name'] ?? item['attribute'] ??
            item['type'] ?? item['name'] ?? item['title'] ?? '').toString().toLowerCase();
        final values = item['values'] ?? item['options'];
        if (attributeName.contains('size') || attributeName.contains('সাইজ')) {
          if (values is List) {
            for (final value in values) addSize(value);
          }
          addSize(item['value'] ?? item['size'] ?? item['attribute_value']);
        }
        addSize(item['size']);
      }
    }
    final rawSkuVariants = json['variants'] ?? json['product_variants'] ?? json['skus'];
    if (rawSkuVariants is List) {
      for (final item in rawSkuVariants) {
        if (item is Map) addSize(item['size'] ?? item['size_name']);
      }
    }
    final sizes = supportedSizeOrder.where(foundSizes.contains).toList();

    return Product(
      id: int.tryParse((json['id'] ?? '').toString()) ?? 0,
      name: (json['name'] ?? 'Unnamed Product').toString(),
      category: category,
      description: (json['description'] ?? json['details'] ?? json['short_description'] ?? '').toString(),
      image: image,
      price: price,
      oldPrice: oldPrice,
      variations: variationNames,
      stock: int.tryParse((json['stock_quantity'] ?? json['current_stock'] ?? json['stock'] ?? 0).toString()) ?? 0,
      rating: _number(json['average_rating'] ?? json['rating']),
      subcategory: subcategory,
      subsubcategory: subsubcategory,
      source: (json['source'] ?? json['product_source'] ?? json['product_source_name'] ?? json['supplier'] ?? 'own').toString().toLowerCase(),
      affiliateUrl: (json['affiliate_url'] ?? json['affiliate_link'] ?? json['promotion_link'] ?? json['tracking_url'] ?? '').toString().trim(),
      galleryImages: galleryImages,
      variationImages: variationImages,
      sizes: sizes,
      reviewCount: int.tryParse((json['reviews_count'] ?? json['review_count'] ?? json['total_reviews'] ?? 0).toString()) ?? 0,
    );
  }
}

class ProductPageResult {
  final List<Product> products;
  final int currentPage;
  final int lastPage;
  const ProductPageResult(this.products, this.currentPage, this.lastPage);
}

class ProductApiService {
  static const String endpoint = 'https://yourchoices.shop/api/v1/products';

  static Future<ProductPageResult> fetchPage(int page) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final uri = Uri.parse(endpoint).replace(queryParameters: {
        'per_page': '30',
        'page': '$page',
      });
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 25));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 30));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Server response ${response.statusCode}');
      }
      final decoded = jsonDecode(body);
      if (decoded is! Map || decoded['success'] != true) {
        throw Exception('Invalid product API response');
      }
      final results = decoded['results'];
      if (results is! Map || results['data'] is! List) {
        throw Exception('Product list was not found in API response');
      }
      final list = (results['data'] as List)
          .whereType()
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
          .where((product) => product.id > 0 && product.name.isNotEmpty)
          .toList();
      final current = int.tryParse('${results['current_page'] ?? page}') ?? page;
      final last = int.tryParse('${results['last_page'] ?? current}') ?? current;
      return ProductPageResult(list, current, last);
    } finally {
      client.close(force: true);
    }
  }
}

class ShippingMethod {
  final String name;
  final double fee;
  final String deliveryTime;
  final String currency;

  const ShippingMethod({
    required this.name,
    required this.fee,
    required this.deliveryTime,
    this.currency = 'BDT',
  });
}

class ProductShippingResult {
  final String source;
  final bool available;
  final List<ShippingMethod> methods;
  final String message;

  const ProductShippingResult({
    required this.source,
    required this.available,
    required this.methods,
    this.message = '',
  });
}

String normalizedProductSource(String raw) {
  final value = raw.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  if (value.contains('cj')) return 'cj';
  if (value.contains('ali')) return 'aliexpress';
  return 'own';
}

String productSourceLabel(String raw) {
  switch (normalizedProductSource(raw)) {
    case 'cj': return 'CJ Dropshipping';
    case 'aliexpress': return 'AliExpress';
    default: return 'Own Product';
  }
}

class ShippingApiService {
  static const String baseUrl = 'https://yourchoices.shop/api/v1';

  static double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static Future<ProductShippingResult> fetch({
    required int productId,
    required int quantity,
    required String productSource,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final uri = Uri.parse('$baseUrl/products/$productId/shipping').replace(
        queryParameters: {
          'quantity': '$quantity',
          'country': 'BD',
        },
      );
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 25));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 30));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } catch (_) {
        throw Exception('Shipping API returned an invalid response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map
            ? (decoded['message'] ?? 'Shipping request failed (${response.statusCode})').toString()
            : 'Shipping request failed (${response.statusCode})';
        throw Exception(message);
      }
      if (decoded is! Map || decoded['success'] != true) {
        throw Exception(decoded is Map
            ? (decoded['message'] ?? 'Shipping information could not be loaded.').toString()
            : 'Shipping information could not be loaded.');
      }

      final source = normalizedProductSource((decoded['source'] ?? decoded['product_source'] ?? productSource).toString());
      final rawShipping = decoded['shipping'];
      final shipping = rawShipping is Map
          ? Map<String, dynamic>.from(rawShipping)
          : <String, dynamic>{};
      final methods = <ShippingMethod>[];

      if (source == 'own') {
        final rawOptions = shipping['options'] ?? shipping['methods'] ?? decoded['shipping_options'] ?? decoded['options'] ?? decoded['methods'];
        Map<String, dynamic>? insideOption;
        Map<String, dynamic>? outsideOption;
        if (rawOptions is List) {
          for (final raw in rawOptions) {
            if (raw is! Map) continue;
            final option = Map<String, dynamic>.from(raw);
            final name = (option['name'] ?? option['method'] ?? option['method_name'] ?? option['title'] ?? '').toString().toLowerCase();
            if (name.contains('inside') && name.contains('dhaka')) insideOption = option;
            if (name.contains('outside') && name.contains('dhaka')) outsideOption = option;
          }
        }
        final insideFee = shipping['inside_dhaka'] ?? shipping['inside_dhaka_fee'] ?? insideOption?['fee_bdt'] ?? insideOption?['fee'] ?? insideOption?['price'];
        final outsideFee = shipping['outside_dhaka'] ?? shipping['outside_dhaka_fee'] ?? outsideOption?['fee_bdt'] ?? outsideOption?['fee'] ?? outsideOption?['price'];
        if (insideFee != null) {
          methods.add(ShippingMethod(
            name: 'Inside Dhaka',
            fee: _number(insideFee),
            deliveryTime: (shipping['inside_dhaka_delivery_time'] ?? insideOption?['delivery_time'] ?? shipping['delivery_time'] ?? '').toString(),
          ));
        }
        if (outsideFee != null) {
          methods.add(ShippingMethod(
            name: 'Outside Dhaka',
            fee: _number(outsideFee),
            deliveryTime: (shipping['outside_dhaka_delivery_time'] ?? outsideOption?['delivery_time'] ?? shipping['delivery_time'] ?? '').toString(),
          ));
        }
      } else if (source == 'cj') {
        final rawOptions = shipping['options'] ?? shipping['methods'] ?? decoded['shipping_options'] ?? decoded['options'] ?? decoded['methods'];
        if (rawOptions is List) {
          for (final raw in rawOptions) {
            if (raw is! Map) continue;
            final option = Map<String, dynamic>.from(raw);
            final name = (option['name'] ?? option['logisticName'] ?? option['logistic_name'] ?? option['method'] ?? option['method_name'] ?? option['title'] ?? 'Delivery').toString();
            final fee = _number(option['fee_bdt'] ?? option['shipping_fee_bdt'] ?? option['shipping_fee'] ?? option['delivery_fee'] ?? option['price_bdt'] ?? option['fee'] ?? option['price'] ?? option['totalPostageFee'] ?? option['logisticPrice']);
            final time = (option['aging'] ?? option['logisticAging'] ?? option['delivery_time'] ?? option['estimated_delivery'] ?? option['delivery_days'] ?? option['time'] ?? '').toString();
            final currency = (option['currency'] ?? 'BDT').toString();
            methods.add(ShippingMethod(name: name, fee: fee, deliveryTime: time, currency: currency));
          }
        }
      }

      final available = shipping['available'] == true || methods.isNotEmpty;
      return ProductShippingResult(
        source: source,
        available: available,
        methods: methods,
        message: (shipping['message'] ?? decoded['message'] ?? '').toString(),
      );
    } finally {
      client.close(force: true);
    }
  }
}

class AuthApiService {
  static const String baseUrl = 'https://yourchoices.shop/api/v1';
  static const String _tokenKey = 'yc_api_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future> _send(
    String method,
    String path, {
    Map<String, dynamic>? data,
    bool authenticated = false,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.openUrl(method, Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 25));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      if (authenticated) {
        final token = await readToken();
        if (token == null || token.isEmpty) {
          throw Exception('Please sign in again. Authentication token is missing.');
        }
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (data != null) request.write(jsonEncode(data));
      final response = await request.close().timeout(const Duration(seconds: 30));
      final body = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try { decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body); }
      catch (_) { decoded = <String, dynamic>{'message': body}; }
      final result = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{'data': decoded};
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errors = result['errors'];
        String message = (result['message'] ?? 'Request failed (${response.statusCode})').toString();
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) message = first.first.toString();
        }
        throw Exception(message);
      }
      return result;
    } finally {
      client.close(force: true);
    }
  }

  static Map<String, dynamic> _userFrom(Map<String, dynamic> result) {
    final raw = result['user'] ?? result['data'] ?? result;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }

  static Future> login(String identifier, String password) async {
    final value = identifier.trim();
    if (value.isEmpty) throw Exception('ইমেইল অথবা আন্তর্জাতিক ফরম্যাটে মোবাইল নম্বর লিখুন।');
    final result = await _send('POST', '/login', data: {
      'identifier': value.contains('@') ? value.toLowerCase() : value,
      'password': password,
    });
    final token = result['token']?.toString() ?? '';
    if (token.isEmpty) throw Exception('Login response did not include an API token.');
    await saveToken(token);
    return _userFrom(result);
  }

  static Future> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();
    final result = await _send('POST', '/register', data: {
      'name': name.trim(),
      'email': cleanEmail,
      'phone': cleanPhone,
      'password': password,
      'password_confirmation': password,
    });
    final token = result['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw Exception('Registration সফল হলেও Laravel API login token দেয়নি। RegisterController আপডেট হয়েছে কি না পরীক্ষা করুন।');
    }
    await saveToken(token);
    return _userFrom(result);
  }

  static Future> profile() async =>
      _send('GET', '/profile', authenticated: true);

  static Future<void> logout() async {
    try { await _send('POST', '/logout', authenticated: true); }
    finally { await clearToken(); }
  }
}

class ProductImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  const ProductImage({super.key, required this.url, this.width, this.height, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return Container(
        width: width, height: height, color: const Color(0xFFF3F3F3),
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 34),
      );
    }
    return Image.network(
      url, width: width, height: height, fit: fit,
      errorBuilder: (_, __, ___) => Container(
        width: width, height: height, color: const Color(0xFFF3F3F3),
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 34),
      ),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              width: width, height: height, color: const Color(0xFFF3F3F3),
              alignment: Alignment.center,
              child: const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: gold)),
            ),
    );
  }
}

class CartItem {
  final Product product;
  final String variation;
  int quantity;
  final String shippingMethodName;
  final double shippingFee;
  final String shippingEta;
  final String shippingCurrency;

  CartItem(this.product, String variationText, this.quantity)
      : shippingMethodName = _extract(variationText, r'Shipping: (.*?) / Fee:'),
        shippingFee = double.tryParse(_extract(variationText, r'/ Fee: ([0-9]+(?:\.[0-9]+)?)')) ?? 0,
        shippingEta = _extract(variationText, r'/ ETA: (.*?) / Currency:'),
        shippingCurrency = _extract(variationText, r'/ Currency: ([A-Z]{3})'),
        variation = _cleanVariation(variationText);

  static String _extract(String value, String pattern) =>
      RegExp(pattern).firstMatch(value)?.group(1)?.trim() ?? '';
  static String _cleanVariation(String value) => value
      .replaceAll(RegExp(r' / Shipping: .*$', dotAll: true), '')
      .trim();
  CartItem copy() => CartItem(
        product,
        variation + (shippingMethodName.isEmpty ? '' : ' / Shipping: $shippingMethodName / Fee: $shippingFee / ETA: $shippingEta / Currency: $shippingCurrency'),
        quantity,
      );
}

class ShopOrder {
  final String id, date, address, status, payment, delivery, note, source;
  final double total;
  final List<String> items;
  ShopOrder({
    required this.id, required this.date, required this.address,
    required this.status, required this.payment, required this.delivery,
    required this.note, required this.total, required this.source,
    required this.items,
  });
}

class YourChoicesIntro extends StatefulWidget {
  final VoidCallback onFinished;
  const YourChoicesIntro({super.key, required this.onFinished});

  @override
  State<YourChoicesIntro> createState() => _YourChoicesIntroState();
}

class _YourChoicesIntroState extends State<YourChoicesIntro> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: black,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF090909), Color(0xFF19150A), Color(0xFF090909)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Spacer(),
                  Container(
                    width: 94, height: 94,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: gold, width: 1.5),
                      color: panel,
                      boxShadow: const [BoxShadow(color: Color(0x44D4AF37), blurRadius: 28, spreadRadius: 2)],
                    ),
                    alignment: Alignment.center,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/your_choices_logo.png',
                        width: 82, height: 82, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.shopping_bag_outlined, color: lightGold, size: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text('Your Choices', textAlign: TextAlign.center, style: TextStyle(color: lightGold, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                  const SizedBox(height: 12),
                  const Text('Shop Smart- Live Better', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 15, fontWeight: FontWeight.w500, letterSpacing: .4)),
                  const SizedBox(height: 72),
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: gold)),
                  const Spacer(),
                  Container(width: 54, height: 1, color: gold.withValues(alpha: .75)),
                  const SizedBox(height: 10),
                  const Text('Ahammed Rayhan & Mojammel Emon', textAlign: TextAlign.center, style: TextStyle(color: lightGold, fontSize: 10, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class YourChoicesApp extends StatefulWidget {
  const YourChoicesApp({super.key});
  @override State<YourChoicesApp> createState() => _YourChoicesAppState();
}

class _YourChoicesAppState extends State<YourChoicesApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _introFinished = false;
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
    _restoreSession();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    isBangla.value = prefs.getBool('yc_bangla') ?? true;
    if (mounted) setState(() {});
  }

  Future<void> _restoreSession() async {
    final token = await AuthApiService.readToken();
    if (token == null || token.isEmpty) return;
    try {
      final response = await AuthApiService.profile();
      final raw = response['user'] ?? response['data'] ?? response;
      final user = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        loggedIn = true;
        customerName = (user['name'] ?? '').toString();
        customerEmail = (user['email'] ?? '').toString();
        phone = (user['mobile'] ?? user['phone'] ?? '').toString();
      });
    } catch (_) {
      await AuthApiService.clearToken();
    }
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

  void signIn(String n, String e, String m) => setState(() {
        loggedIn = true;
        customerName = n;
        customerEmail = e;
        phone = m;
      });

  void signOut() {
    AuthApiService.logout().catchError((_) {});
    if (mounted) setState(() { loggedIn = false; customerName = ''; customerEmail = ''; phone = ''; });
  }

  Future<bool> requestLogin() async {
    if (loggedIn) return true;
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return false;
    final ok = await navigator.push<bool>(MaterialPageRoute(builder: (_) => AuthPage(onSuccess: signIn)));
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
    final result = await navigator.push<bool>(MaterialPageRoute(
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
          final groups = <String, List<CartItem>>{};
          for (final item in checkoutItems) {
            final key = productSourceLabel(item.product.source);
            groups.putIfAbsent(key, () => <CartItem>[]).add(item);
          }
          var sequence = 0;
          for (final entry in groups.entries) {
            sequence++;
            final sourceItems = entry.value;
            final sourceSubtotal = sourceItems.fold<double>(0, (sum, item) => sum + item.product.price * item.quantity);
            final sourceShipping = sourceItems.fold<double>(0, (sum, item) => sum + item.shippingFee);
            final sourceDelivery = sourceItems.map((item) => item.shippingMethodName.isEmpty
                ? 'Shipping not selected for ${item.product.name}'
                : '${item.product.name}: ${item.shippingMethodName} (৳${item.shippingFee.toStringAsFixed(2)})${item.shippingEta.isEmpty ? '' : ' • ${item.shippingEta}'}')
                .join(' | ');
            orders.insert(0, ShopOrder(
              id: 'YC${DateTime.now().millisecondsSinceEpoch}-$sequence',
              date: DateTime.now().toString().substring(0, 16),
              address: address,
              status: 'Pending',
              payment: payment,
              delivery: sourceDelivery,
              note: note,
              total: sourceSubtotal + sourceShipping,
              source: entry.key,
              items: sourceItems.map((e) => '${e.product.name} (${e.variation}) × ${e.quantity}').toList(),
            ));
          }
          if (fromCart) cart.clear();
        }),
      ),
    ));
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully!')));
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
          colorScheme: const ColorScheme.dark(primary: gold, secondary: lightGold, surface: panel),
          appBarTheme: const AppBarTheme(backgroundColor: black, foregroundColor: gold, elevation: 0),
          useMaterial3: true,
        ),
        home: !_introFinished
            ? YourChoicesIntro(onFinished: () { if (mounted) setState(() => _introFinished = true); })
            : StorePage(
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
    super.key, required this.loggedIn, required this.customerName,
    required this.customerEmail, required this.phone, required this.cart,
    required this.cartCount, required this.wishlist, required this.orders,
    required this.onAdd, required this.onQty, required this.onWishlist,
    required this.onLogin, required this.onLogout, required this.onBuyNow,
    required this.onCartCheckout, required this.onSetLanguage,
  });

  @override State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final List<Product> _products = [];
  bool _isLoadingProducts = false;
  bool _isLoadingMore = false;
  String? _productError;
  int _currentPage = 0;
  int _lastPage = 1;
  final ScrollController _homeScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _homeScrollController.addListener(_onHomeScroll);
    _loadProducts(reset: true);
  }

  void _onHomeScroll() {
    if (!_homeScrollController.hasClients || _isLoadingProducts || _isLoadingMore) return;
    final position = _homeScrollController.position;
    if (position.maxScrollExtent - position.pixels <= 420 && _currentPage < _lastPage) {
      _loadProducts();
    }
  }

  @override
  void dispose() {
    _homeScrollController.removeListener(_onHomeScroll);
    _homeScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({bool reset = false}) async {
    if (_isLoadingProducts || _isLoadingMore) return;
    if (!reset && _currentPage >= _lastPage) return;
    if (mounted) {
      setState(() {
        if (reset) {
          _isLoadingProducts = true;
          _productError = null;
        } else {
          _isLoadingMore = true;
        }
      });
    }
    final requestedPage = reset ? 1 : _currentPage + 1;
    try {
      final result = await ProductApiService.fetchPage(requestedPage);
      if (!mounted) return;
      setState(() {
        if (reset) {
          _products.clear();
          _currentPage = 0;
        }
        final existingIds = _products.map((p) => p.id).toSet();
        for (final product in result.products) {
          if (existingIds.add(product.id)) _products.add(product);
        }
        _currentPage = result.currentPage;
        _lastPage = result.lastPage < result.currentPage ? result.currentPage : result.lastPage;
        _productError = null;
      });
    } catch (error) {
      if (mounted) setState(() => _productError = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProducts = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  int tab = 0;
  String category = 'All', search = '', subcategory = '', subsubcategory = '';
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
            onSubmitted: (v) { setState(() => search = v); Navigator.pop(ctx); goTab(0); },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('বন্ধ', 'CANCEL'))),
            ElevatedButton(onPressed: () { setState(() => search = controller.text.trim()); Navigator.pop(ctx); goTab(0); }, child: Text(tr('খুঁজুন', 'SEARCH'))),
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
        leading: Builder(builder: (drawerContext) => IconButton(
          tooltip: tr('মেনু', 'Menu'),
          onPressed: () => Scaffold.of(drawerContext).openDrawer(),
          icon: const Icon(Icons.menu, color: gold, size: 27),
        )),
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
          IconButton(tooltip: tr('কার্ট', 'Cart'), onPressed: () => goTab(3), icon: Badge(label: Text('${widget.cartCount}'), isLabelVisible: widget.cartCount > 0, child: const Icon(Icons.shopping_bag_outlined, color: gold))),
          IconButton(tooltip: tr('প্রোফাইল', 'Profile'), onPressed: openProfile, icon: const Icon(Icons.person_outline, color: gold)),
        ],
      ),
      drawer: shopDrawer(),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (tab == 0 && notification.metrics.pixels >= notification.metrics.maxScrollExtent - 500) {
            _loadProducts();
          }
          return false;
        },
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: gold.withValues(alpha: .18),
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
        onTap: () { Navigator.pop(context); action(); },
      );

  void openProfile() {
    if (!widget.loggedIn) { widget.onLogin(); return; }
    Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage(
      loggedIn: widget.loggedIn, name: widget.customerName, email: widget.customerEmail, phone: widget.phone,
      orders: widget.orders, onLogin: widget.onLogin, onLogout: widget.onLogout, onSetLanguage: widget.onSetLanguage,
    )));
  }

  void openWishlist() => Navigator.push(context, MaterialPageRoute(builder: (_) => WishlistPage(
    products: _products, wishlist: widget.wishlist, onWishlist: widget.onWishlist,
    onOpen: openDetails, onAdd: (p) => widget.onAdd(p, p.variations.first, 1),
  )));

  void openLanguage() => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: panel,
          title: Text(tr('ভাষা নির্বাচন', 'Choose Language'), style: const TextStyle(color: gold)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(title: const Text('বাংলা'), onTap: () { widget.onSetLanguage(true); Navigator.pop(ctx); }),
            ListTile(title: const Text('English'), onTap: () { widget.onSetLanguage(false); Navigator.pop(ctx); }),
          ]),
        ),
      );

  static const List<String> _homeSlides = [
    'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=1200&q=90',
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=1200&q=90',
    'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=1200&q=90',
  ];

  String _homeCategoryImage(String name) {
    switch (name) {
      case 'Fashion': return 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=500&q=85';
      case 'Home & Living': return 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=500&q=85';
      case 'Electronics': return 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500&q=85';
      case 'Beauty & Care': return 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=500&q=85';
      default: return 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500&q=85';
    }
  }

  Widget _homeImage(String url, {double? height, BoxFit fit = BoxFit.cover}) => Image.network(
        url, height: height, width: double.infinity, fit: fit,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(height: height, color: const Color(0xFFF2F2F2), child: const Center(child: CircularProgressIndicator(color: gold, strokeWidth: 2))),
        errorBuilder: (_, __, ___) => Container(height: height, color: const Color(0xFFF1F1F1), child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 34)),
      );

  Widget _homeHeading(String title, IconData icon, VoidCallback onSeeAll) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
        child: Row(children: [
          Icon(icon, color: const Color(0xFFD4AF37), size: 25),
          const SizedBox(width: 7),
          Expanded(child: Text(title, style: const TextStyle(color: Color(0xFF111111), fontSize: 18, fontWeight: FontWeight.w800))),
          TextButton(onPressed: onSeeAll, child: const Text('See All  →', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700))),
        ]),
      );

  Widget homePage() {
    final shown = _products.where((p) =>
        (category == 'All' || p.category == category) &&
        (subcategory.isEmpty || p.subcategory == subcategory) &&
        (subsubcategory.isEmpty || p.subsubcategory == subsubcategory) &&
        (search.isEmpty ||
            p.name.toLowerCase().contains(search.toLowerCase()) ||
            p.category.toLowerCase().contains(search.toLowerCase()) ||
            p.subcategory.toLowerCase().contains(search.toLowerCase()) ||
            p.variations.any((v) => v.toLowerCase().contains(search.toLowerCase()))) &&
        p.price <= maxPrice).toList();
    final topProducts = shown;

    return Container(
      color: Colors.white,
      child: RefreshIndicator(
        onRefresh: () => _loadProducts(reset: true),
        child: ListView(
          controller: _homeScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 18),
          children: [
            SizedBox(
              height: 225,
              child: Stack(children: [
                PageView.builder(
                  itemCount: _homeSlides.length,
                  itemBuilder: (context, index) => Stack(fit: StackFit.expand, children: [
                    _homeImage(_homeSlides[index]),
                    Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0x99000000), Colors.transparent]))),
                    Positioned(
                      left: 20, top: 30, bottom: 24, width: 220,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('FASHION & BEAUTY', style: TextStyle(color: Color(0xFFFFD84D), fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1)),
                        const SizedBox(height: 5),
                        const Text('Look Beautiful\nFeel Confident', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, height: 1.05)),
                        const SizedBox(height: 13),
                        Container(
                          decoration: BoxDecoration(color: const Color(0xFFFFD329), borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: gold.withValues(alpha: .45), blurRadius: 12)]),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                          child: const Text('Shop Now  →', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
                        ),
                      ]),
                    ),
                  ]),
                ),
                Positioned(
                  bottom: 10, left: 0, right: 0,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3), width: 8, height: 8,
                    decoration: BoxDecoration(color: i == 0 ? gold : Colors.white70, shape: BoxShape.circle),
                  ))),
                ),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)), boxShadow: [BoxShadow(color: gold.withValues(alpha: .18), blurRadius: 10)]),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _quickCategory(Icons.phone_android, 'Phones', 'Mobile Accessories'),
                _quickCategory(Icons.desktop_windows, 'Electronics', 'Electronics'),
                _quickCategory(Icons.checkroom, 'Fashion', 'Fashion'),
                _quickCategory(Icons.face_retouching_natural, 'Cosmetics', 'Beauty & Cosmetics'),
                _quickCategory(Icons.more_horiz, 'More', 'All'),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Container(
                height: 94,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: gold, width: 1.3), boxShadow: [BoxShadow(color: gold.withValues(alpha: .2), blurRadius: 8)]),
                clipBehavior: Clip.antiAlias,
                child: Stack(fit: StackFit.expand, children: [
                  _homeImage('https://images.unsplash.com/photo-1607082349566-187342175e2f?w=1200&q=90'),
                  Container(color: Colors.black.withValues(alpha: .55)),
                  const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Free Delivery', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic)),
                    Text('On First Order', style: TextStyle(color: Color(0xFFFFD329), fontSize: 19, fontWeight: FontWeight.bold)),
                  ])),
                ]),
              ),
            ),
            _homeHeading('Top Categories', Icons.workspace_premium, () => goTab(1)),
            SizedBox(
              height: 145,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
                for (final item in ['Fashion', 'Home & Living', 'Electronics', 'Beauty & Care'])
                  GestureDetector(
                    onTap: () => goTab(1),
                    child: Container(
                      width: 145, margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold.withValues(alpha: .22)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .07), blurRadius: 5)]),
                      clipBehavior: Clip.antiAlias,
                      child: Column(children: [
                        Expanded(child: _homeImage(_homeCategoryImage(item))),
                        Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 8), color: const Color(0xFFF3F3F3), child: Text(item, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 12))),
                      ]),
                    ),
                  ),
              ]),
            ),
            _homeHeading('Trending Products', Icons.local_fire_department, () => goTab(1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                itemCount: topProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .70, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemBuilder: (context, i) {
                  final p = topProducts[i];
                  final discount = p.oldPrice > 0 ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;
                  return GestureDetector(
                    onTap: () => openDetails(p),
                    child: Container(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: gold.withValues(alpha: .35)), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .10), blurRadius: 7, offset: const Offset(0, 3))]),
                      clipBehavior: Clip.antiAlias,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: Stack(fit: StackFit.expand, children: [
                          ProductImage(url: p.image, fit: BoxFit.cover),
                          if (discount > 0) Positioned(left: 8, top: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(14)), child: Text('-$discount%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)))),
                          Positioned(right: 2, top: 2, child: IconButton(onPressed: () => widget.onWishlist(p), icon: Icon(widget.wishlist.contains(p.id) ? Icons.favorite : Icons.favorite_border, color: Colors.black, size: 25))),
                        ])),
                        Padding(padding: const EdgeInsets.fromLTRB(9, 7, 9, 2), child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w800))),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 9), child: Row(children: [const Icon(Icons.star, color: Color(0xFFFFC400), size: 14), Text(p.rating > 0 ? ' ${p.rating.toStringAsFixed(1)}  (Reviews)' : ' No reviews yet', style: const TextStyle(color: Colors.black87, fontSize: 10))])),
                        Padding(padding: const EdgeInsets.fromLTRB(9, 4, 8, 8), child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w900)),
                            if (p.oldPrice > p.price) Text('৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, fontSize: 11, decoration: TextDecoration.lineThrough)),
                          ])),
                          IconButton(onPressed: () => widget.onAdd(p, p.variations.first, 1), style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFD329), foregroundColor: Colors.black), icon: const Icon(Icons.shopping_cart, size: 20)),
                        ])),
                      ]),
                    ),
                  );
                },
              ),
            ),
            if (shown.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('No products found', style: TextStyle(color: Colors.black))),
            const SizedBox(height: 12),
            if (_isLoadingProducts && _products.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: gold))),
            if (_productError != null && _products.isEmpty) Padding(padding: const EdgeInsets.all(18), child: Column(children: [Text('পণ্য লোড করা যায়নি: $_productError', style: const TextStyle(color: Colors.red)), const SizedBox(height: 8), ElevatedButton(onPressed: () => _loadProducts(reset: true), child: const Text('আবার চেষ্টা করুন'))])),
            if (_isLoadingMore) const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: gold))),
            if (_productError != null && _products.isNotEmpty) Padding(padding: const EdgeInsets.all(12), child: Column(children: [Text(_productError!, style: const TextStyle(color: Colors.red, fontSize: 12)), TextButton(onPressed: () => _loadProducts(), child: Text(tr('পরের পেজ আবার লোড করুন', 'Retry loading next page')))])),
            if (!_isLoadingMore && _currentPage >= _lastPage && _products.isNotEmpty) Padding(padding: const EdgeInsets.all(12), child: Center(child: Text(tr('সব পণ্য দেখানো হয়েছে', 'All products loaded'), style: const TextStyle(color: Colors.black54, fontSize: 11)))),
            const ShopFooter(),
          ],
        ),
      ),
    );
  }

  Widget _quickCategory(IconData icon, String label, String filter) => GestureDetector(
        onTap: () { setState(() { category = filter == 'All' ? 'All' : filter; subcategory = ''; subsubcategory = ''; }); goTab(0); },
        child: SizedBox(width: 68, child: Column(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: black, shape: BoxShape.circle, border: Border.all(color: gold, width: 2), boxShadow: [BoxShadow(color: gold.withValues(alpha: .25), blurRadius: 6)]), child: Icon(icon, color: gold, size: 27)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 1),
        ])),
      );

  IconData _categoryIcon(String c) {
    switch (c) {
      case 'Fashion': return Icons.checkroom;
      case 'Electronics': return Icons.devices;
      case 'Mobile Accessories': return Icons.phone_android;
      case 'Beauty & Cosmetics': return Icons.face_retouching_natural;
      case 'Automobile & Motorcycle': return Icons.two_wheeler;
      case 'Watches': return Icons.watch;
      case 'Home & Living': return Icons.chair_alt;
      default: return Icons.pets;
    }
  }

  String _categoryLabel(String c) {
    const bn = {'Fashion': 'ফ্যাশন', 'Electronics': 'ইলেকট্রনিক্স', 'Mobile Accessories': 'মোবাইল এক্সেসরিজ', 'Beauty & Cosmetics': 'বিউটি ও কসমেটিকস', 'Automobile & Motorcycle': 'অটোমোবাইল ও মোটরসাইকেল', 'Pet Products': 'পেট প্রোডাক্টস', 'Watches': 'ঘড়ি', 'Home & Living': 'হোম ও লিভিং'};
    return isBangla.value ? (bn[c] ?? c) : c;
  }

  String _subLabel(String s) {
    const bn = {"Men's Fashion": 'পুরুষদের ফ্যাশন', "Women's Fashion": 'নারীদের ফ্যাশন', 'Kids Fashion': 'শিশুদের ফ্যাশন', 'Men Clothing': 'পুরুষদের পোশাক', 'Women Clothing': 'নারীদের পোশাক', 'Men Shoes': 'পুরুষদের জুতা', 'Women Shoes': 'নারীদের জুতা', 'Men Bags': 'পুরুষদের ব্যাগ', 'Women Bags': 'নারীদের ব্যাগ', 'Men Accessories': 'পুরুষদের এক্সেসরিজ', 'Women Accessories': 'নারীদের এক্সেসরিজ', 'Mobile Phones & Tablets': 'মোবাইল ও ট্যাবলেট', 'Computers & Accessories': 'কম্পিউটার ও এক্সেসরিজ', 'Audio Devices': 'অডিও ডিভাইস', 'Smart Gadgets': 'স্মার্ট গ্যাজেট', 'Phone Protection': 'ফোন প্রোটেকশন', 'Charging': 'চার্জিং', 'Mobile Gadgets': 'মোবাইল গ্যাজেট', 'Skincare': 'স্কিনকেয়ার', 'Makeup': 'মেকআপ', 'Hair Care': 'হেয়ার কেয়ার', 'Car Accessories': 'গাড়ির এক্সেসরিজ', 'Motorcycle Accessories': 'মোটরসাইকেল এক্সেসরিজ', 'Home Decor': 'হোম ডেকর', 'Kitchen & Dining': 'কিচেন ও ডাইনিং', 'Furniture & Storage': 'ফার্নিচার ও স্টোরেজ'};
    return isBangla.value ? (bn[s] ?? s) : s;
  }

  void _selectCategory(String parent, String child, [String leaf = '']) {
    setState(() { category = parent; subcategory = child; subsubcategory = leaf; });
    goTab(0);
  }

  Widget categoriesPage() => ListView(padding: const EdgeInsets.all(14), children: [
        SectionTitle(tr('সকল ক্যাটাগরি', 'All Categories')),
        const SizedBox(height: 6),
        Text(tr('মূল ক্যাটাগরি থেকে সাব-ক্যাটাগরি ও সাব-সাব-ক্যাটাগরি বেছে নিন।', 'Browse parent categories, subcategories and sub-subcategories.'), style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10),
        ...shopCategoryTree.entries.map((entry) => Card(
          color: panel,
          child: ExpansionTile(
            iconColor: gold, collapsedIconColor: gold,
            leading: Icon(_categoryIcon(entry.key), color: gold),
            title: Text(_categoryLabel(entry.key), style: const TextStyle(fontWeight: FontWeight.bold)),
            children: [
              ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 24, right: 16), title: Text(tr('সব ${_categoryLabel(entry.key)} পণ্য', 'All ${entry.key} products'), style: const TextStyle(color: lightGold)), trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 13), onTap: () { setState(() { category = entry.key; subcategory = ''; subsubcategory = ''; }); goTab(0); }),
              ...entry.value.entries.map((subEntry) => ExpansionTile(
                tilePadding: const EdgeInsets.only(left: 18, right: 14),
                iconColor: lightGold, collapsedIconColor: lightGold,
                title: Text(_subLabel(subEntry.key), style: const TextStyle(color: cream, fontWeight: FontWeight.w600)),
                children: [
                  ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 42, right: 16), title: Text(tr('সব ${_subLabel(subEntry.key)}', 'All ${subEntry.key}'), style: const TextStyle(color: lightGold)), trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 13), onTap: () => _selectCategory(entry.key, subEntry.key)),
                  ...subEntry.value.map((leaf) => ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 54, right: 16), title: Text('•  ${_subLabel(leaf)}', style: const TextStyle(color: cream, fontSize: 13)), trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 12), onTap: () => _selectCategory(entry.key, subEntry.key, leaf))),
                ],
              )),
            ],
          ),
        )),
        const SizedBox(height: 20),
        const ShopFooter(),
      ]);

  Widget offersPage() {
    final deals = _products.where((p) => p.oldPrice > p.price).toList();
    return ListView(padding: const EdgeInsets.all(14), children: [
      SectionTitle(tr('বিশেষ অফার', 'Special Offers')),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold)), child: Text(tr('ওয়েবসাইটের বর্তমান পণ্যের অফার।', 'Offers on products currently listed on our website.'), style: const TextStyle(color: lightGold))),
      const SizedBox(height: 12),
      ...deals.map((p) => ListTile(
        tileColor: panel,
        leading: SizedBox(width: 52, height: 52, child: ProductImage(url: p.image, fit: BoxFit.cover)),
        title: Text(p.name),
        subtitle: Text('৳${p.price.toStringAsFixed(0)}  •  ৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: gold)),
        trailing: Text('${((p.oldPrice - p.price) / p.oldPrice * 100).round()}% OFF', style: const TextStyle(color: lightGold)),
        onTap: () => openDetails(p),
      )),
      const ShopFooter(),
    ]);
  }

  void openDetails(Product p) => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailsPage(
    product: p, allProducts: _products, isFavorite: widget.wishlist.contains(p.id),
    onWishlist: () => widget.onWishlist(p), onAdd: widget.onAdd, onBuyNow: widget.onBuyNow, onOpenProduct: openDetails,
  )));

  Widget cartPage() {
    if (widget.cart.isEmpty) return EmptyPage(icon: Icons.shopping_cart_outlined, title: tr('আপনার কার্ট খালি', 'Your cart is empty'), subtitle: tr('কার্টে পণ্য যোগ করলে এখানে দেখতে পাবেন।', 'Add products to your cart to see them here.'));
    final total = widget.cart.fold<double>(0, (s, e) => s + e.product.price * e.quantity);
    return ListView(padding: const EdgeInsets.all(15), children: [
      SectionTitle(tr('শপিং কার্ট', 'Shopping Cart')),
      ...List.generate(widget.cart.length, (i) => CartTile(item: widget.cart[i], onMinus: () => widget.onQty(i, -1), onPlus: () => widget.onQty(i, 1))),
      const SizedBox(height: 12),
      Text('${tr('সাবটোটাল', 'Subtotal')}: ৳${total.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 20)),
      goldButton(tr('চেকআউট করুন', 'Proceed to Checkout'), widget.onCartCheckout),
    ]);
  }

  Widget ordersPage() => OrdersPage(orders: widget.orders, showAppBar: false);
}

class WishlistPage extends StatelessWidget {
  final List<Product> products;
  final Set<int> wishlist;
  final Function(Product) onWishlist, onAdd;
  final Function(Product) onOpen;
  const WishlistPage({super.key, required this.products, required this.wishlist, required this.onWishlist, required this.onOpen, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final saved = products.where((p) => wishlist.contains(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('উইশলিস্ট', 'Wishlist'))),
      body: saved.isEmpty
          ? EmptyPage(icon: Icons.favorite_border, title: tr('উইশলিস্ট খালি', 'Your wishlist is empty'), subtitle: tr('পছন্দের পণ্য এখানে সংরক্ষণ করুন।', 'Save products you like here.'))
          : GridView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: saved.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .68, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemBuilder: (_, i) => ProductCard(product: saved[i], isFavorite: true, onFavorite: () => onWishlist(saved[i]), onTap: () => onOpen(saved[i]), onAdd: () => onAdd(saved[i])),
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
  const ProfilePage({super.key, required this.loggedIn, required this.name, required this.email, required this.phone, required this.orders, required this.onLogin, required this.onLogout, required this.onSetLanguage});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('প্রোফাইল', 'Profile'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Icon(Icons.account_circle, color: gold, size: 75),
          Center(child: Text(loggedIn ? name : tr('অতিথি', 'Welcome Guest'), style: const TextStyle(color: gold, fontSize: 22))),
          if (loggedIn) ...[
            ListTile(leading: const Icon(Icons.email_outlined, color: gold), title: Text(email), subtitle: Text(phone)),
            ListTile(leading: const Icon(Icons.receipt_long, color: gold), title: Text(tr('আমার অর্ডার', 'My Orders')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersPage(orders: orders)))),
            goldButton(tr('লগআউট', 'Logout'), () { onLogout(); Navigator.pop(context); }),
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
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  ListTile(title: const Text('বাংলা'), onTap: () { onSetLanguage(true); Navigator.pop(ctx); Navigator.pop(context); }),
                  ListTile(title: const Text('English'), onTap: () { onSetLanguage(false); Navigator.pop(ctx); Navigator.pop(context); }),
                ]),
              ),
            ),
          ),
          ListTile(leading: const Icon(Icons.support_agent, color: gold), title: Text(tr('কাস্টমার সাপোর্ট', 'Customer Support')), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportPage()))),
          const ShopFooter(),
        ]),
      );
}

class ShopFooter extends StatelessWidget {
  const ShopFooter({super.key});
  Widget section(String bn, String en, List<String> items) => ExpansionTile(
        tilePadding: EdgeInsets.zero, collapsedIconColor: gold, iconColor: gold,
        title: Text(tr(bn, en), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
        children: items.map((v) => ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 12), title: Text(v.split('|')[isBangla.value ? 0 : 1], style: const TextStyle(fontSize: 12, color: Colors.white70)))).toList(),
      );

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 18), padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: black, border: Border(top: BorderSide(color: gold, width: 1))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your Choices', style: TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(tr('Shop Smart- Live Better', 'Shop Smart- Live Better'), style: const TextStyle(color: lightGold, fontSize: 11)),
          const SizedBox(height: 8),
          Text(tr('সাশ্রয়ী দামে মানসম্মত পণ্য, সহজ অর্ডার এবং নির্ভরযোগ্য হোম ডেলিভারি।', 'Discover quality products at affordable prices with easy ordering and reliable home delivery.'), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 10),
          section('কাস্টমার সার্ভিস', 'Customer Service', ['যোগাযোগ করুন|Contact Us', 'সাধারণ জিজ্ঞাসা|Frequently Asked Questions', 'অর্ডার ট্র্যাক করুন|Track Your Order', 'রিটার্ন ও রিফান্ড|Returns & Refunds', 'শিপিং ও ডেলিভারি|Shipping & Delivery', 'কাস্টমার সাপোর্ট|Customer Support']),
          section('কোম্পানি সম্পর্কিত', 'Company Information', ['আমাদের সম্পর্কে|About Us', 'গোপনীয়তা নীতি|Privacy Policy', 'শর্তাবলি|Terms & Conditions', 'আমাদের নীতিমালা|Our Policies', 'কোম্পানির তথ্য|Company Details']),
          section('পেমেন্ট তথ্য', 'Payment Information', ['পেমেন্ট পদ্ধতি|Payment Methods', 'ক্যাশ অন ডেলিভারি|Cash on Delivery', 'নিরাপদ পেমেন্টের তথ্য|Secure Payment Information', 'অনলাইন পেমেন্ট গেটওয়ে এখনো সংযুক্ত নয়|Online payment gateway is not connected yet', 'পেমেন্ট ও রিফান্ড নীতি|Payment & Refund Policy']),
          section('যোগাযোগের তথ্য', 'Contact Information', ['ইমেইল: yourchoices.shop1@gmail.com|Email: yourchoices.shop1@gmail.com', 'ফোন: +966542433967|Phone: +966542433967', 'WhatsApp: 01906359783|WhatsApp: 01906359783', 'ঠিকানা: মোহিপাল, ফেনী-৩৯০০, বাংলাদেশ|Address: Mohipal, Feni-3900, Bangladesh']),
          const Divider(color: gold),
          Center(child: Text('© ${DateTime.now().year} Your Choices. ${tr('সর্বস্বত্ব সংরক্ষিত।', 'All rights reserved.')}', textAlign: TextAlign.center, style: const TextStyle(color: lightGold, fontSize: 10))),
        ]),
      );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite, onTap, onAdd;
  const ProductCard({super.key, required this.product, required this.isFavorite, required this.onFavorite, required this.onTap, required this.onAdd});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .3))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: Stack(children: [
              Positioned.fill(child: ProductImage(url: product.image, fit: BoxFit.contain)),
              Positioned(right: 3, top: 3, child: IconButton(onPressed: onFavorite, icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: gold))),
              Positioned(left: 8, top: 8, child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(6)), child: Text(product.stock > 0 ? 'In Stock' : 'Sold Out', style: const TextStyle(fontSize: 10, color: lightGold)))),
            ])),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), child: Row(children: [
              Text('৳${product.price.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 16)),
              if (product.oldPrice > product.price) ...[const SizedBox(width: 7), Text('৳${product.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough))],
            ])),
            Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), child: OutlinedButton(onPressed: product.stock > 0 ? onAdd : null, style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold)), child: const Text('ADD TO CART'))),
          ]),
        ),
      );
}

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final List<Product> allProducts;
  final bool isFavorite;
  final VoidCallback onWishlist;
  final Function(Product, String, int) onAdd, onBuyNow;
  final Function(Product) onOpenProduct;

  const ProductDetailsPage({
    super.key, required this.product, required this.allProducts,
    required this.isFavorite, required this.onWishlist, required this.onAdd,
    required this.onBuyNow, required this.onOpenProduct,
  });

  @override State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final PageController _galleryController = PageController();
  late String variation;
  String selectedSize = '';
  int quantity = 1;
  late bool favorite;
  int selectedGalleryIndex = 0;
  int selectedTabIndex = 0;
  String? selectedColorImage;
  bool _loadingShipping = false;
  ProductShippingResult? _shippingResult;
  String? _shippingError;
  int _shippingRequestNumber = 0;
  int _selectedShippingIndex = -1;
  bool _showAllShippingMethods = false;

  ShippingMethod? get _selectedShippingMethod {
    final methods = _shippingResult?.methods ?? const <ShippingMethod>[];
    if (methods.isEmpty || _selectedShippingIndex < 0 || _selectedShippingIndex >= methods.length) return null;
    return methods[_selectedShippingIndex];
  }

  bool get _isAliExpress => normalizedProductSource(widget.product.source) == 'aliexpress';
  bool get _canPurchaseNow => widget.product.stock > 0 && (_isAliExpress || _selectedShippingMethod != null);

  bool _canPurchase() {
    if (_isAliExpress) return true;
    if (_loadingShipping || _selectedShippingMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        tr('অর্ডারের আগে API থেকে একটি শিপিং মেথড নির্বাচন করুন।', 'Please load and select a shipping method before ordering.'),
      )));
      return false;
    }
    return true;
  }

  void _submitPurchase({required bool buyNow}) {
    if (!_canPurchase()) return;
    final p = widget.product;
    final base = '${variation == 'Default' ? '' : variation}${selectedSize.isNotEmpty ? ' / Size: $selectedSize' : ''}';
    final details = _isAliExpress
        ? '$base / Affiliate Link: ${p.affiliateUrl}'
        : '$base / Shipping: ${_selectedShippingMethod!.name} / Fee: ${_selectedShippingMethod!.fee.toStringAsFixed(2)} / ETA: ${_selectedShippingMethod!.deliveryTime} / Currency: ${_selectedShippingMethod!.currency}';
    if (buyNow) {
      widget.onBuyNow(p, details, quantity);
    } else {
      widget.onAdd(p, details, quantity);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        tr('কার্টে যোগ করা হয়েছে ($quantityটি)', 'Added $quantity item(s) to cart'),
      )));
    }
  }

  @override
  void initState() {
    super.initState();
    variation = widget.product.variations.isNotEmpty ? widget.product.variations.first : 'Default';
    selectedSize = widget.product.sizes.isNotEmpty ? widget.product.sizes.first : '';
    favorite = widget.isFavorite;
    _loadShipping();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  Future<void> _loadShipping() async {
    final requestNumber = ++_shippingRequestNumber;
    if (_isAliExpress) {
      setState(() { _loadingShipping = false; _shippingError = null; _shippingResult = null; _selectedShippingIndex = -1; });
      return;
    }
    setState(() { _loadingShipping = true; _shippingError = null; });
    try {
      final result = await ShippingApiService.fetch(productId: widget.product.id, quantity: quantity, productSource: widget.product.source);
      if (!mounted || requestNumber != _shippingRequestNumber) return;
      setState(() {
        _shippingResult = result;
        _selectedShippingIndex = -1;
        _showAllShippingMethods = false;
      });
    } catch (error) {
      if (!mounted || requestNumber != _shippingRequestNumber) return;
      setState(() => _shippingError = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted && requestNumber == _shippingRequestNumber) setState(() => _loadingShipping = false);
    }
  }

  Widget _affiliatePanel() {
    final link = widget.product.affiliateUrl.trim();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(11), border: Border.all(color: gold.withValues(alpha: .35))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.link, color: gold, size: 18),
          const SizedBox(width: 7),
          Expanded(child: Text(tr('AliExpress Affiliate Link', 'AliExpress Affiliate Link'), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 12))),
        ]),
        const SizedBox(height: 6),
        Text(
          link.isEmpty ? tr('এই পণ্যের Affiliate Link API থেকে পাওয়া যায়নি।', 'Affiliate link is not available for this product.') : link,
          maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        if (link.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
                    tr('Affiliate Link কপি হয়েছে। ব্রাউজারে পেস্ট করে অর্ডার সম্পন্ন করুন।', 'Affiliate link copied. Paste it in your browser to complete the purchase.'),
                  )));
                }
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(tr('AFFILIATE LINK কপি করুন', 'COPY AFFILIATE LINK')),
              style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold)),
            ),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          tr('AliExpress-এ অর্ডার সম্পন্ন হবে। এই পণ্যের জন্য অ্যাপের Dhaka Delivery বা CJ Shipping দেখানো হবে না।', 'Purchase is completed on AliExpress. Dhaka delivery and CJ shipping options do not apply to this item.'),
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ]),
    );
  }

  Widget _shippingPanel() {
    final methods = _shippingResult?.methods ?? const <ShippingMethod>[];
    final hasMethods = !_loadingShipping && _shippingError == null && methods.isNotEmpty;
    final selectedIndex = (_selectedShippingIndex >= 0 && _selectedShippingIndex < methods.length) ? _selectedShippingIndex : -1;

    Widget methodTile(int index, {bool compact = false}) {
      final method = methods[index];
      final selected = selectedIndex == index;
      return InkWell(
        onTap: () => setState(() => _selectedShippingIndex = index),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          margin: EdgeInsets.only(top: compact ? 0 : 6),
          padding: EdgeInsets.symmetric(horizontal: 9, vertical: compact ? 7 : 8),
          decoration: BoxDecoration(
            color: selected ? gold.withValues(alpha: .12) : black,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: selected ? gold : Colors.white12),
          ),
          child: Row(children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? gold : Colors.white54, size: 17),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(method.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontSize: 12, fontWeight: FontWeight.w600)),
              if (method.deliveryTime.isNotEmpty)
                Text('${tr('ডেলিভারি সময়', 'Delivery time')}: ${method.deliveryTime}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
            ])),
            const SizedBox(width: 6),
            Text(method.fee <= 0 ? tr('ফ্রি', 'Free') : '৳${method.fee.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(11), border: Border.all(color: gold.withValues(alpha: .30))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.local_shipping_outlined, color: gold, size: 17),
          const SizedBox(width: 6),
          Expanded(child: Text(tr('শিপিং মেথড', 'Shipping method'), style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold))),
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 30, height: 30),
            padding: EdgeInsets.zero,
            onPressed: _loadingShipping ? null : _loadShipping,
            icon: const Icon(Icons.refresh, color: lightGold, size: 17),
            tooltip: tr('আবার চেষ্টা করুন', 'Refresh'),
          ),
        ]),
        if (_loadingShipping)
          const Padding(padding: EdgeInsets.all(7), child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: gold, strokeWidth: 2)))),
        if (!_loadingShipping && _shippingError != null) ...[
          Text(_shippingError!, style: const TextStyle(color: Colors.redAccent, fontSize: 11)),
          TextButton(onPressed: _loadShipping, child: Text(tr('আবার চেষ্টা করুন', 'Try again'))),
        ],
        if (!_loadingShipping && _shippingError == null && !hasMethods)
          Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Text(
            _shippingResult?.message.isNotEmpty == true ? _shippingResult!.message : tr('এই পণ্যের শিপিং তথ্য এখন API থেকে পাওয়া যাচ্ছে না।', 'Shipping information is not currently available from the API.'),
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          )),
        if (hasMethods) ...[
          if (selectedIndex >= 0) methodTile(selectedIndex, compact: true),
          if (selectedIndex < 0 || methods.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap, foregroundColor: lightGold),
                onPressed: () => setState(() => _showAllShippingMethods = !_showAllShippingMethods),
                icon: Icon(_showAllShippingMethods ? Icons.expand_less : Icons.check_box_outlined, size: 15),
                label: Text(
                  _showAllShippingMethods ? tr('কম দেখান', 'Show less') : (selectedIndex < 0 ? tr('শিপিং মেথড বেছে নিন', 'Choose a shipping method') : tr('অন্যান্য ${methods.length - 1}টি মেথড বেছে নিন', 'Choose ${methods.length - 1} other methods')),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
          if (_showAllShippingMethods || selectedIndex < 0)
            ...List.generate(methods.length, (i) => i).where((i) => i != selectedIndex).map((i) => methodTile(i)),
          if (_shippingResult != null)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(tr('বাংলাদেশে ডেলিভারি', 'Delivery in Bangladesh'), style: const TextStyle(color: Colors.white38, fontSize: 9))),
        ],
      ]),
    );
  }

  Widget _featurePill(IconData icon, String title, String subtitle) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(10), border: Border.all(color: gold.withValues(alpha: .22))),
          child: Row(children: [
            Icon(icon, color: gold, size: 16),
            const SizedBox(width: 5),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60, fontSize: 9)),
            ])),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final related = widget.allProducts.where((x) => x.category == p.category && x.id != p.id).toList();
    final images = p.galleryImages.isNotEmpty ? p.galleryImages : <String>[p.image];
    final safeIndex = selectedGalleryIndex.clamp(0, images.length - 1).toInt();
    final colors = p.variationImages.keys.toList();
    final sizeOptions = p.sizes;
    final discount = p.oldPrice > p.price ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;
    final tabs = [tr('বিবরণ', 'Description'), tr('স্পেসিফিকেশন', 'Specifications'), '${tr('রিভিউ', 'Reviews')} (${p.reviewCount})'];

    Widget compactChoice(String label, bool selected, VoidCallback onTap) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? gold.withValues(alpha: .16) : black,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: selected ? gold : Colors.white24),
            ),
            child: Text(label, style: TextStyle(color: selected ? lightGold : cream, fontSize: 10, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        title: Text(tr('প্রোডাক্ট ডিটেইলস', 'Product Details'), style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: tr('শেয়ার', 'Share'),
            visualDensity: VisualDensity.compact,
            onPressed: () async {
              final text = p.affiliateUrl.isNotEmpty ? '${p.name} - ${p.affiliateUrl}' : '${p.name} (৳${p.price.toStringAsFixed(0)})';
              await Clipboard.setData(ClipboardData(text: text));
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('পণ্যের তথ্য কপি হয়েছে', 'Product info copied'))));
            },
            icon: const Icon(Icons.share_outlined, color: gold, size: 20),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() { favorite = !favorite; widget.onWishlist(); }),
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: gold, size: 20),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final gap = constraints.maxHeight < 720 ? 6.0 : 9.0;
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: gold.withValues(alpha: .28)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Swipeable gallery carousel
                Stack(children: [
                  Container(
                    height: constraints.maxHeight < 720 ? 205 : 245,
                    decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withValues(alpha: .3))),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: selectedColorImage != null
                          ? ProductImage(url: selectedColorImage!, fit: BoxFit.contain)
                          : PageView.builder(
                              controller: _galleryController,
                              itemCount: images.length,
                              onPageChanged: (i) => setState(() => selectedGalleryIndex = i),
                              itemBuilder: (_, i) => ProductImage(url: images[i], fit: BoxFit.contain),
                            ),
                    ),
                  ),
                  if (discount > 0)
                    Positioned(
                      left: 10, top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(10)),
                        child: Text('-$discount%', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ]),
                if (images.length > 1) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 54,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: List.generate(images.length, (i) => GestureDetector(
                        onTap: () {
                          setState(() { selectedGalleryIndex = i; selectedColorImage = null; });
                          if (_galleryController.hasClients) {
                            _galleryController.animateToPage(i, duration: const Duration(milliseconds: 220), curve: Curves.easeInOut);
                          }
                        },
                        child: Container(
                          width: 52, margin: const EdgeInsets.only(right: 7), padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: black,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: selectedColorImage == null && safeIndex == i ? gold : Colors.white24, width: selectedColorImage == null && safeIndex == i ? 1.8 : 1),
                          ),
                          child: ClipRRect(borderRadius: BorderRadius.circular(5), child: ProductImage(url: images[i], fit: BoxFit.cover)),
                        ),
                      )),
                    ),
                  ),
                ],
                SizedBox(height: gap),
                Text(p.name, style: const TextStyle(color: cream, fontSize: 16, height: 1.2, fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(productSourceLabel(p.source), style: const TextStyle(color: lightGold, fontSize: 9.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                  Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(color: lightGold, fontSize: 21, fontWeight: FontWeight.bold)),
                  if (p.oldPrice > p.price) Text('৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white54, fontSize: 12, decoration: TextDecoration.lineThrough)),
                  if (discount > 0) Text('$discount% OFF', style: const TextStyle(color: Colors.greenAccent, fontSize: 10.5, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 5),
                Row(children: [
                  Expanded(child: Row(children: [
                    Icon(p.stock > 0 ? Icons.check_circle : Icons.cancel, color: p.stock > 0 ? Colors.green : Colors.redAccent, size: 13),
                    const SizedBox(width: 4),
                    Text(p.stock > 0 ? tr('স্টকে আছে', 'In Stock') : tr('স্টক নেই', 'Out of Stock'), style: const TextStyle(color: lightGold, fontSize: 10.5)),
                  ])),
                  const Icon(Icons.star, color: gold, size: 14),
                  const SizedBox(width: 3),
                  Text(p.rating > 0 ? '${p.rating.toStringAsFixed(1)} (${p.reviewCount} ${tr('রিভিউ', 'Reviews')})' : tr('রিভিউ নেই', 'No reviews'), style: const TextStyle(color: lightGold, fontSize: 10.5)),
                ]),
                SizedBox(height: gap),
                // Quick Feature Highlights
                Row(children: [
                  _featurePill(Icons.verified_outlined, tr('ক্যাটাগরি', 'Category'), p.category),
                  const SizedBox(width: 6),
                  _featurePill(Icons.inventory_2_outlined, tr('স্টক', 'Stock'), p.stock > 0 ? '${p.stock} ${tr('টি', 'pcs')}' : tr('নেই', 'Out')),
                  const SizedBox(width: 6),
                  _featurePill(Icons.shield_outlined, tr('সোর্স', 'Source'), _isAliExpress ? 'Affiliate' : 'Direct'),
                ]),
                if (colors.isNotEmpty) ...[
                  SizedBox(height: gap),
                  Text(tr('কালার নির্বাচন করুন', 'Select Color'), style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: colors.map((colorName) {
                        final selected = variation == colorName;
                        final thumb = p.variationImages[colorName]!;
                        return GestureDetector(
                          onTap: () => setState(() { variation = colorName; selectedColorImage = thumb; }),
                          child: Container(
                            width: 48, margin: const EdgeInsets.only(right: 6), padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(6), border: Border.all(color: selected ? gold : Colors.white24, width: selected ? 1.5 : 0.8)),
                            child: Column(children: [
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: ProductImage(url: thumb, fit: BoxFit.cover))),
                              const SizedBox(height: 1),
                              Text(colorName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? lightGold : cream, fontSize: 7.5)),
                            ]),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                if (sizeOptions.isNotEmpty) ...[
                  SizedBox(height: gap),
                  Row(children: [
                    Text(tr('সাইজ', 'Size'), style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Expanded(child: Wrap(spacing: 5, runSpacing: 4, children: sizeOptions.map((size) => compactChoice(size, selectedSize == size, () => setState(() => selectedSize = size))).toList())),
                  ]),
                ],
                SizedBox(height: gap),
                Row(children: [
                  Text(tr('পরিমাণ', 'Quantity'), style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(visualDensity: VisualDensity.compact, constraints: const BoxConstraints.tightFor(width: 34, height: 34), padding: EdgeInsets.zero, onPressed: quantity > 1 ? () { setState(() => quantity--); _loadShipping(); } : null, icon: const Icon(Icons.remove_circle_outline, color: gold, size: 21)),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('$quantity', style: const TextStyle(color: cream, fontSize: 14, fontWeight: FontWeight.bold))),
                  IconButton(visualDensity: VisualDensity.compact, constraints: const BoxConstraints.tightFor(width: 34, height: 34), padding: EdgeInsets.zero, onPressed: quantity < p.stock ? () { setState(() => quantity++); _loadShipping(); } : null, icon: const Icon(Icons.add_circle_outline, color: gold, size: 21)),
                ]),
                SizedBox(height: gap),
                Row(children: [
                  const Icon(Icons.local_shipping_outlined, color: gold, size: 15),
                  const SizedBox(width: 5),
                  Text(tr('Estimated Delivery', 'Estimated Delivery'), style: const TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 4),
                if (_isAliExpress) _affiliatePanel() else _shippingPanel(),
                SizedBox(height: gap),
                // Inline action buttons directly below shipping
                Row(children: [
                  Expanded(child: SizedBox(height: 40, child: goldButton(tr('কার্টে যোগ করুন', 'ADD TO CART'), _canPurchaseNow ? () => _submitPurchase(buyNow: false) : null))),
                  const SizedBox(width: 8),
                  Expanded(child: SizedBox(height: 40, child: goldButton(tr('এখনই কিনুন', 'BUY NOW'), _canPurchaseNow ? () => _submitPurchase(buyNow: true) : null))),
                ]),
                SizedBox(height: gap + 2),
                // Tabs: Description / Specifications / Reviews
                Row(
                  children: List.generate(tabs.length, (i) {
                    final active = selectedTabIndex == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedTabIndex = i),
                        child: Column(children: [
                          Text(tabs[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? gold : Colors.white60, fontSize: 11, fontWeight: active ? FontWeight.bold : FontWeight.w500)),
                          const SizedBox(height: 5),
                          Container(height: 2, color: active ? gold : Colors.white12),
                        ]),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                if (selectedTabIndex == 0) ...[
                  Text(p.description.isEmpty ? tr('বিবরণ পাওয়া যায়নি', 'No description available') : p.description, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.35)),
                  if (p.description.length > 140)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => showModalBottomSheet(context: context, backgroundColor: panel, isScrollControlled: true, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: SingleChildScrollView(child: Text(p.description, style: const TextStyle(color: cream, height: 1.45)))))),
                        child: Text(tr('আরও দেখুন', 'View More'), style: const TextStyle(color: lightGold, fontSize: 11)),
                      ),
                    ),
                ] else if (selectedTabIndex == 1) ...[
                  Text('${tr('ক্যাটাগরি', 'Category')}: ${p.category}${p.subcategory.isNotEmpty ? ' > ${p.subcategory}' : ''}', style: const TextStyle(color: cream, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text('${tr('সোর্স', 'Source')}: ${productSourceLabel(p.source)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 3),
                  Text('${tr('স্টক', 'Stock')}: ${p.stock}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ] else ...[
                  Text(p.rating > 0 ? '★ ${p.rating.toStringAsFixed(1)} (${p.reviewCount} ${tr('রিভিউ', 'Reviews')})' : tr('এখনও কোনো রিভিউ নেই', 'No reviews yet'), style: const TextStyle(color: lightGold, fontSize: 11.5)),
                ],
                if (related.isNotEmpty) ...[
                  SizedBox(height: gap + 2),
                  Text(tr('সম্পর্কিত পণ্য', 'Related Products'), style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  ...related.take(4).map((x) => ListTile(
                    dense: true, contentPadding: EdgeInsets.zero,
                    leading: SizedBox(width: 42, height: 42, child: ProductImage(url: x.image, fit: BoxFit.cover)),
                    title: Text(x.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontSize: 11)),
                    subtitle: Text('৳${x.price.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 10)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 13),
                    onTap: () => widget.onOpenProduct(x),
                  )),
                ],
              ]),
            ),
          ],
        );
      }),
      // Sticky Bottom Bar
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: black,
            border: Border(top: BorderSide(color: gold.withValues(alpha: .35))),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 10, offset: const Offset(0, -3))],
          ),
          child: Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _canPurchaseNow ? () => _submitPurchase(buyNow: false) : null,
                style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text(tr('কার্টে যোগ', 'Add to Cart'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: _canPurchaseNow ? () => _submitPurchase(buyNow: true) : null,
                style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: black, disabledBackgroundColor: Colors.grey, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: Text(tr('এখনই কিনুন', 'Buy Now'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  final Function(String, String, String) onSuccess;
  const AuthPage({super.key, required this.onSuccess});
  @override State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final identifier = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final confirmController = TextEditingController();

  String mode = 'options';
  bool obscure = true;
  bool busy = false;

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Widget field(TextEditingController controller, String label, IconData icon, {bool secret = false, Widget? suffix, TextInputType? keyboardType}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller, obscureText: secret, keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label, prefixIcon: Icon(icon, color: gold), suffixIcon: suffix,
            filled: true, fillColor: black,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: gold.withValues(alpha: .35))),
          ),
        ),
      );

  Future<void> login() async {
    final value = identifier.text.trim();
    final pass = password.text;
    if (value.isEmpty || pass.isEmpty) { message('ইমেইল অথবা মোবাইল নম্বর এবং পাসওয়ার্ড লিখুন।'); return; }
    if (!value.contains('@') && !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(value)) { message('মোবাইল নম্বর country code-সহ লিখুন। উদাহরণ: +9665XXXXXXXX'); return; }
    setState(() => busy = true);
    try {
      final user = await AuthApiService.login(value, pass);
      final userEmail = (user['email'] ?? (value.contains('@') ? value : '')).toString();
      final userPhone = (user['phone'] ?? user['mobile'] ?? (value.contains('@') ? '' : value)).toString();
      widget.onSuccess((user['name'] ?? '').toString(), userEmail, userPhone);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      message(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> startRegistration() async {
    final n = name.text.trim(), e = email.text.trim().toLowerCase(), p = phone.text.trim(), pass = password.text, confirm = confirmController.text;
    if (n.isEmpty || e.isEmpty || p.isEmpty || pass.isEmpty || confirm.isEmpty) { message('নাম, ইমেইল, মোবাইল নম্বর ও পাসওয়ার্ড—সব ঘর পূরণ করুন।'); return; }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) { message('সঠিক ইমেইল লিখুন।'); return; }
    if (!RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(p)) { message('সঠিক মোবাইল নম্বর country code-সহ লিখুন। উদাহরণ: +9665XXXXXXXX'); return; }
    if (pass.length < 8) { message('পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের দিন।'); return; }
    if (pass != confirm) { message('দুটি পাসওয়ার্ড মিলছে না।'); return; }
    setState(() => busy = true);
    try {
      final user = await AuthApiService.register(name: n, email: e, phone: p, password: pass);
      widget.onSuccess((user['name'] ?? n).toString(), (user['email'] ?? e).toString(), (user['phone'] ?? user['mobile'] ?? p).toString());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      message(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    identifier.dispose(); password.dispose(); name.dispose(); email.dispose(); phone.dispose(); confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = mode == 'register' ? 'Create Your Account' : mode == 'login' ? 'Login to Your Account' : 'Welcome to Your Choices';
    return Scaffold(
      backgroundColor: black,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: Container(
                key: ValueKey(mode), width: 520, padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withValues(alpha: .55))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                    OutlinedButton(onPressed: busy ? null : () => setState(() => mode = 'register'), style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold), padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text('CREATE ACCOUNT / SIGN UP')),
                  ] else if (mode == 'login') ...[
                    field(identifier, 'Email Address or Mobile Number', Icons.person_outline, keyboardType: TextInputType.emailAddress),
                    field(password, 'Password', Icons.lock_outline, secret: obscure, suffix: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: gold))),
                    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => message('Password reset is not connected in this app version. Please use Forgot Password on the website.'), child: const Text('Forgot Password?', style: TextStyle(color: lightGold)))),
                    goldButton(busy ? 'PLEASE WAIT...' : 'SIGN IN', busy ? null : login),
                    const SizedBox(height: 8),
                    TextButton(onPressed: busy ? null : () => setState(() => mode = 'register'), child: const Text('CREATE A NEW ACCOUNT', style: TextStyle(color: lightGold, fontWeight: FontWeight.bold))),
                  ] else ...[
                    field(name, 'Full Name', Icons.person_outline),
                    const Text('Create your account with both email and mobile number. OTP verification is disabled.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 8),
                    field(email, 'Email Address', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                    field(phone, 'Mobile Number (+country code)', Icons.phone_outlined, keyboardType: TextInputType.phone),
                    field(password, 'Password', Icons.lock_outline, secret: obscure),
                    field(confirmController, 'Confirm Password', Icons.lock_reset, secret: true),
                    const SizedBox(height: 8),
                    goldButton(busy ? 'PLEASE WAIT...' : 'CREATE ACCOUNT', busy ? null : startRegistration),
                    TextButton(onPressed: busy ? null : () => setState(() => mode = 'login'), child: const Text('ALREADY HAVE AN ACCOUNT? SIGN IN', style: TextStyle(color: lightGold))),
                  ],
                  const SizedBox(height: 12),
                  const Text('Secure connection to yourchoices.shop', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 10)),
                  if (mode != 'options') TextButton(onPressed: busy ? null : () => setState(() => mode = 'options'), child: const Text('BACK', style: TextStyle(color: lightGold))),
                ]),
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
  const CheckoutPage({super.key, required this.items, required this.customerName, required this.customerPhone, required this.addresses, required this.initialAddress, required this.onSaveAddress, required this.onPlaceOrder});
  @override State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late List<String> saved;
  late String selected;
  late TextEditingController address, name, phone;
  final note = TextEditingController();
  int step = 0;
  bool submitting = false;
  String delivery = 'Selected methods from Product Details', payment = 'Cash on Delivery';

  double get subtotal => widget.items.fold(0, (s, e) => s + e.product.price * e.quantity);
  double get shipping => widget.items.fold(0, (s, e) => s + e.shippingFee);
  double get total => subtotal + shipping;

  Map<String, List<CartItem>> get sourceGroups {
    final groups = <String, List<CartItem>>{};
    for (final item in widget.items) {
      groups.putIfAbsent(productSourceLabel(item.product.source), () => []).add(item);
    }
    return groups;
  }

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
    setState(() { if (!saved.contains(a)) saved.add(a); selected = a; });
    widget.onSaveAddress(a);
  }

  void nextToPayment() {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please complete name, mobile number and delivery address.')));
      return;
    }
    if (widget.items.any((item) => normalizedProductSource(item.product.source) != 'aliexpress' && item.shippingMethodName.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please open each product and select its shipping method before checkout.')));
      return;
    }
    saveAddress();
    setState(() => step = 1);
  }

  void nextToReview() => setState(() => step = 2);

  void confirm() {
    if (submitting || name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) return;
    setState(() => submitting = true);
    widget.onPlaceOrder(address.text.trim(), note.text.trim(), total, payment, delivery);
    Navigator.pop(context, true);
  }

  @override
  void dispose() { address.dispose(); name.dispose(); phone.dispose(); note.dispose(); super.dispose(); }

  Widget heading(String t) => Padding(padding: const EdgeInsets.only(bottom: 10, top: 8), child: SectionTitle(t));

  Widget summary() => Card(
        color: panel,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            ...widget.items.map((e) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(width: 48, height: 48, child: ProductImage(url: e.product.image, fit: BoxFit.cover)),
              title: Text(e.product.name),
              subtitle: Text('${e.variation} • Qty: ${e.quantity}'),
              trailing: Text('৳${(e.product.price * e.quantity).round()}', style: const TextStyle(color: gold)),
            )),
            const Divider(color: gold),
            summaryRow('Subtotal', subtotal),
            summaryRow('Delivery', shipping),
            const Divider(color: gold),
            summaryRow('Total', total, bold: true),
          ]),
        ),
      );

  Widget summaryRow(String label, double value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label),
          Text('৳${value.toStringAsFixed(0)}', style: TextStyle(color: gold, fontSize: bold ? 20 : 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(step == 0 ? 'Checkout' : step == 1 ? 'Payment Options' : 'Review Your Order'),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => step == 0 ? Navigator.pop(context) : setState(() => step--)),
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [for (int i = 0; i < 3; i++) Expanded(child: Container(height: 4, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: i <= step ? gold : Colors.white24, borderRadius: BorderRadius.circular(5))))]),
          const SizedBox(height: 16),
          if (step == 0) ...[
            heading('Customer Information'),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name *', prefixIcon: Icon(Icons.person_outline, color: gold))),
            TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number *', prefixIcon: Icon(Icons.phone_outlined, color: gold))),
            const SizedBox(height: 14),
            heading('Delivery Address'),
            if (saved.isNotEmpty) ...saved.map((a) => RadioListTile<String>(value: a, groupValue: selected, activeColor: gold, title: Text(a), onChanged: (v) { setState(() { selected = v ?? ''; address.text = selected; }); })),
            TextField(controller: address, maxLines: 2, decoration: const InputDecoration(labelText: 'Full Delivery Address *', hintText: 'House, road, area, thana, district', prefixIcon: Icon(Icons.location_on_outlined, color: gold))),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: saveAddress, child: const Text('SAVE ADDRESS', style: TextStyle(color: lightGold)))),
            heading('Customer Note (Optional)'),
            TextField(controller: note, maxLines: 3, decoration: const InputDecoration(hintText: 'Any special instructions for your order?')),
            heading('Shipping / Delivery Method'),
            ...sourceGroups.entries.map((entry) => Card(
              color: panel,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.key, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                  ...entry.value.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('${item.product.name}: ${item.shippingMethodName.isEmpty ? 'No method selected' : item.shippingMethodName} • ${item.shippingFee.toStringAsFixed(2)} ${item.shippingCurrency.isEmpty ? 'BDT' : item.shippingCurrency}${item.shippingEta.isEmpty ? '' : ' • ${item.shippingEta}'}', style: const TextStyle(color: cream, fontSize: 12)),
                  )),
                ]),
              ),
            )),
            heading('Order Summary'),
            summary(),
            const SizedBox(height: 16),
            goldButton('PROCEED TO PAYMENT', nextToPayment),
          ] else if (step == 1) ...[
            heading('Select Payment Method'),
            for (final method in ['Cash on Delivery', 'bKash', 'Nagad', 'Debit / Credit Card']) RadioListTile<String>(value: method, groupValue: payment, activeColor: gold, title: Text(method), onChanged: (v) => setState(() => payment = v!)),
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
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SectionTitle('Customer Details'),
                  const SizedBox(height: 8),
                  Text('Name: ${name.text}'),
                  Text('Mobile: ${phone.text}'),
                  Text('Address: ${address.text}'),
                  Text('Note: ${note.text.isEmpty ? 'No note' : note.text}'),
                  const Divider(color: gold),
                  const SectionTitle('Delivery & Payment'),
                  Text('Delivery: $delivery'),
                  ...sourceGroups.entries.map((entry) => Text('${entry.key}: ৳${entry.value.fold<double>(0, (sum, item) => sum + item.shippingFee).toStringAsFixed(2)}')),
                  Text('Payment: $payment'),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            goldButton(submitting ? 'PLEASE WAIT...' : 'CONFIRM YOUR ORDER', submitting ? null : confirm),
          ],
          const SizedBox(height: 14),
          const Text(
            "Shipping fees shown here are carried forward from the selected Product Details methods. Live alternative-method changes at checkout require the server to return each source's available options.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ]),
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
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    color: panel,
                    child: ExpansionTile(
                      iconColor: gold, collapsedIconColor: gold,
                      title: Text(order.id, style: const TextStyle(color: gold)),
                      subtitle: Text('${order.source} • ${order.date} • ${order.status} • ৳${order.total.toStringAsFixed(0)}'),
                      children: [
                        ...order.items.map((item) => ListTile(title: Text(item))),
                        ListTile(leading: const Icon(Icons.location_on, color: gold), title: Text(order.address)),
                        ListTile(leading: const Icon(Icons.payment, color: gold), title: Text(order.payment)),
                        ListTile(leading: const Icon(Icons.local_shipping, color: gold), title: Text(order.delivery)),
                        if (order.note.isNotEmpty) ListTile(leading: const Icon(Icons.note_alt_outlined, color: gold), title: Text(order.note)),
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
  Widget build(BuildContext context) => Card(
        color: panel,
        child: ListTile(
          leading: SizedBox(width: 54, height: 54, child: ProductImage(url: item.product.image, fit: BoxFit.cover)),
          title: Text(item.product.name),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item.variation} • ৳${item.product.price.toStringAsFixed(0)}'),
            Row(children: [
              IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline, color: gold)),
              Text('${item.quantity}'),
              IconButton(onPressed: onPlus, icon: const Icon(Icons.add_circle_outline, color: gold)),
            ]),
          ]),
        ),
      );
}

class SupportPage extends StatelessWidget { const SupportPage({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Customer Support')), body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Your Choices Support\n\nConnect your WhatsApp Business number, email and support API here.', textAlign: TextAlign.center)))); }
class AboutPage extends StatelessWidget { const AboutPage({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('About Your Choices')), body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Discover quality products at affordable prices with easy ordering and reliable home delivery across Bangladesh.', textAlign: TextAlign.center)))); }
class AddressInfoPage extends StatelessWidget { const AddressInfoPage({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Manage Addresses')), body: const Center(child: Text('Saved addresses are managed during Checkout in this demo.'))); }

class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const EmptyPage({super.key, required this.icon, required this.title, required this.subtitle});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(25), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: gold, size: 65), const SizedBox(height: 15), Text(title, style: const TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(subtitle, textAlign: TextAlign.center)])));
}

class SectionTitle extends StatelessWidget { final String title; const SectionTitle(this.title, {super.key}); @override Widget build(BuildContext context) => Text(title, style: const TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold)); }

Widget appInput(TextEditingController c, String label, IconData icon, {bool obscure = false, Widget? suffix}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c, obscureText: obscure,
        decoration: InputDecoration(
          labelText: label, prefixIcon: Icon(icon, color: gold), suffixIcon: suffix,
          filled: true, fillColor: black,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: gold.withValues(alpha: .35))),
        ),
      ),
    );

Widget goldButton(String label, VoidCallback? onPressed) => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: black, disabledBackgroundColor: Colors.grey, padding: const EdgeInsets.symmetric(vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
