import 'dart:async';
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
  final String name, category, description, image, websiteCategory;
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
    this.websiteCategory = '',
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
      websiteCategory: rawCategory,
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

class HomeSlider {
  final String title, description, image, link, buttonText, mediaType, type;
  final int sortOrder;
  final bool active;
  const HomeSlider({
    this.title = '',
    this.description = '',
    required this.image,
    this.link = '',
    this.buttonText = '',
    this.mediaType = 'image',
    this.type = '',
    this.sortOrder = 0,
    this.active = true,
  });
  factory HomeSlider.fromJson(Map<String, dynamic> j) {
    final image = (j['image_url'] ?? j['imageUrl'] ?? j['image'] ?? j['video_url'] ?? j['url'] ?? j['picture_url'] ?? '').toString();
    final ext = image.split('?').first.toLowerCase();
    final media = (j['media_type'] ?? j['file_type'] ?? (['.mp4', '.webm', '.mov'].any((e) => ext.endsWith(e)) ? 'video' : 'image')).toString().toLowerCase();
    return HomeSlider(
      title: (j['title'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      image: image,
      link: (j['link'] ?? j['url_link'] ?? '').toString(),
      buttonText: (j['button_text'] ?? '').toString(),
      mediaType: media.contains('video') ? 'video' : 'image',
      type: (j['type'] ?? j['slider_type'] ?? '').toString().toLowerCase(),
      sortOrder: int.tryParse('${j['sort_order'] ?? 0}') ?? 0,
      active: j['is_active'] == null || j['is_active'] == true || '${j['is_active']}'.toLowerCase() == '1' || '${j['is_active']}'.toLowerCase() == 'true',
    );
  }
}

class ShopCategoryNode {
  final int id;
  final int? parentId;
  final int sortOrder;
  final String name, image;
  final List<ShopCategoryNode> children;
  const ShopCategoryNode({required this.id, this.parentId, this.sortOrder = 0, required this.name, this.image = '', this.children = const []});

  factory ShopCategoryNode.fromJson(Map<String, dynamic> j, [List<ShopCategoryNode> children = const []]) {
    final rawChildren = j['children'] ?? j['subcategories'] ?? j['sub_categories'] ?? j['childrens'] ?? const [];
    final nested = rawChildren is List
        ? rawChildren.whereType().map((e) => ShopCategoryNode.fromJson(Map<String, dynamic>.from(e))).toList()
        : <ShopCategoryNode>[];
    return ShopCategoryNode(
      id: int.tryParse('${j['id'] ?? 0}') ?? 0,
      parentId: int.tryParse('${j['parent_id'] ?? ''}'),
      sortOrder: int.tryParse('${j['sort_order'] ?? 0}') ?? 0,
      name: (j['name'] ?? j['title'] ?? j['category_name'] ?? '').toString(),
      image: (j['picture_url'] ?? j['image_url'] ?? j['image'] ?? j['picture'] ?? '').toString(),
      children: children.isNotEmpty ? children : nested,
    );
  }
}

class HomepageData {
  final List<HomeSlider> mainSliders, offerSliders;
  final List<ShopCategoryNode> categories;
  final List<Product> flashProducts;
  final Map<String, dynamic> settings;
  final bool flashActive;
  final int flashRemaining;
  const HomepageData({
    this.mainSliders = const [],
    this.offerSliders = const [],
    this.categories = const [],
    this.flashProducts = const [],
    this.settings = const {},
    this.flashActive = false,
    this.flashRemaining = 0,
  });
}

class HomepageApiService {
  static const String base = 'https://yourchoices.shop/api/v1';
  static Future<dynamic> _get(String path) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(Uri.parse('$base/$path')).timeout(const Duration(seconds: 20));
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 25));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode < 200 || res.statusCode >= 300) throw Exception('$path: HTTP ${res.statusCode}');
      return jsonDecode(body);
    } finally {
      client.close(force: true);
    }
  }

  static Map<String, dynamic> _map(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
  static List<dynamic> _findList(dynamic value, List<String> keys) {
    if (value is List) return value;
    if (value is! Map) return const [];
    for (final key in keys) {
      if (value[key] is List) return value[key] as List;
    }
    for (final key in ['data', 'results', 'result']) {
      if (value[key] != null) {
        final found = _findList(value[key], keys);
        if (found.isNotEmpty) return found;
      }
    }
    return const [];
  }

  static Map<String, dynamic> _findMap(dynamic value, List<String> keys) {
    if (value is! Map) return <String, dynamic>{};
    for (final key in keys) {
      if (value[key] is Map) return _map(value[key]);
    }
    for (final key in ['data', 'results', 'result']) {
      if (value[key] is Map) {
        final found = _findMap(value[key], keys);
        if (found.isNotEmpty) return found;
      }
    }
    return _map(value);
  }

  static Future<List<ShopCategoryNode>> _fetchCompleteCategoryTree(dynamic firstResponse) async {
    final records = <int, Map<String, dynamic>>{};
    void absorb(dynamic response) {
      final list = _findList(response, ['categories', 'data', 'items']);
      for (final item in list) {
        if (item is! Map) continue;
        final row = Map<String, dynamic>.from(item);
        final id = int.tryParse('${row['id'] ?? ''}') ?? 0;
        if (id > 0) {
          final old = records[id];
          if (old == null || (old['children'] is! List && row['children'] is List)) {
            records[id] = row;
          } else if (row['children'] is List && (old['children'] is! List || (old['children'] as List).isEmpty)) {
            old['children'] = row['children'];
          }
        }
        final nested = row['children'];
        if (nested is List) {
          for (final child in nested) {
            if (child is! Map) continue;
            final c = Map<String, dynamic>.from(child);
            final cid = int.tryParse('${c['id'] ?? ''}') ?? 0;
            if (cid > 0) records.putIfAbsent(cid, () => c);
            final leaves = c['children'];
            if (leaves is List) {
              for (final leaf in leaves) {
                if (leaf is Map) {
                  final l = Map<String, dynamic>.from(leaf);
                  final lid = int.tryParse('${l['id'] ?? ''}') ?? 0;
                  if (lid > 0) records.putIfAbsent(lid, () => l);
                }
              }
            }
          }
        }
      }
    }

    absorb(firstResponse);
    final root = _map(firstResponse);
    final resultMap = _map(root['results'] ?? root['data']);
    final lastPage = int.tryParse('${resultMap['last_page'] ?? root['last_page'] ?? 1}') ?? 1;
    for (var page = 2; page <= lastPage && page <= 100; page++) {
      try {
        absorb(await _get('categories?page=$page'));
      } catch (_) {}
    }

    final childrenByParent = <int, List<int>>{};
    for (final entry in records.entries) {
      final parent = int.tryParse('${entry.value['parent_id'] ?? ''}');
      if (parent != null && records.containsKey(parent)) {
        childrenByParent.putIfAbsent(parent, () => <int>[]).add(entry.key);
      }
    }

    List<ShopCategoryNode> build(int parentId, [Set<int>? path]) {
      final seen = path ?? <int>{};
      final ids = childrenByParent[parentId] ?? <int>[];
      final nodes = <ShopCategoryNode>[];
      for (final id in ids) {
        if (seen.contains(id)) continue;
        final row = records[id]!;
        final nextPath = <int>{...seen, id};
        final children = build(id, nextPath);
        final node = ShopCategoryNode.fromJson(row, children);
        if (node.name.trim().isNotEmpty && (row['is_active'] == null || row['is_active'] == true || '${row['is_active']}'.toLowerCase() == '1' || '${row['is_active']}'.toLowerCase() == 'true')) {
          nodes.add(node);
        }
      }
      nodes.sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        return order != 0 ? order : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      return nodes;
    }

    final roots = <ShopCategoryNode>[];
    for (final entry in records.entries) {
      final parent = int.tryParse('${entry.value['parent_id'] ?? ''}');
      if (parent == null || parent == 0 || !records.containsKey(parent)) {
        final row = entry.value;
        if (row['is_active'] == null || row['is_active'] == true || '${row['is_active']}'.toLowerCase() == '1' || '${row['is_active']}'.toLowerCase() == 'true') {
          roots.add(ShopCategoryNode.fromJson(row, build(entry.key, {entry.key})));
        }
      }
    }
    roots.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return roots;
  }

  static Future<HomepageData> fetch() async {
    final results = await Future.wait([
      _get('sliders').catchError((_) => null),
      _get('app-settings').catchError((_) => null),
      _get('categories').catchError((_) => null),
      _get('flash-deals').catchError((_) => null),
    ]);
    if (results.every((e) => e == null)) throw Exception('Homepage APIs are unavailable');
    final sliderRaw = _findList(results[0], ['sliders', 'data', 'items']);
    final allSliders = sliderRaw.whereType().map((e) => HomeSlider.fromJson(Map<String, dynamic>.from(e))).where((e) => e.image.startsWith('http') && e.active).toList();
    final main = <HomeSlider>[];
    final offers = <HomeSlider>[];
    for (final item in allSliders) {
      final t = item.type;
      if (t.contains('offer') || t.contains('special')) {
        offers.add(item);
      } else {
        main.add(item);
      }
    }
    offers.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final settings = _findMap(results[1], ['settings', 'app_settings']);
    final cats = await _fetchCompleteCategoryTree(results[2]);
    final dealMap = _findMap(results[3], ['flash_deal', 'deal']);
    final dealRoot = _map(results[3]);
    final activeValue = dealMap['active'] ?? dealMap['is_active'] ?? dealRoot['active'] ?? dealRoot['is_active'] ?? false;
    final active = activeValue == true || '$activeValue'.toLowerCase() == '1' || '$activeValue'.toLowerCase() == 'true';
    final remaining = int.tryParse('${dealMap['remaining_seconds'] ?? dealRoot['remaining_seconds'] ?? 0}') ?? 0;
    final dealList = _findList(results[3], ['products', 'data', 'items']);
    final products = dealList.whereType().map((e) => Product.fromJson(Map<String, dynamic>.from(e))).where((e) => e.id > 0).toList();
    return HomepageData(
      mainSliders: main,
      offerSliders: offers,
      categories: cats,
      flashProducts: products,
      settings: settings,
      flashActive: active,
      flashRemaining: remaining,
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
    case 'cj':
      return 'CJ Dropshipping';
    case 'aliexpress':
      return 'AliExpress';
    default:
      return 'Own Product';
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
      final request = await client
          .openUrl(method, Uri.parse('$baseUrl$path'))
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
      try {
        decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);
      } catch (_) {
        decoded = <String, dynamic>{'message': body};
      }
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
    try {
      await _send('POST', '/logout', authenticated: true);
    } finally {
      await clearToken();
    }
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
        width: width,
        height: height,
        color: const Color(0xFFF3F3F3),
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 34),
      );
    }
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: const Color(0xFFF3F3F3),
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 34),
      ),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              width: width,
              height: height,
              color: const Color(0xFFF3F3F3),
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

class TrackingEvent {
  final String title;
  final String time;
  final String note;
  const TrackingEvent({required this.title, required this.time, required this.note});
}

class ShopOrder {
  final String id, date, address, status, payment, delivery, note, source;
  final String trackingNumber, courierName, estimatedDelivery;
  final double total;
  final List<String> items;
  int trackingStep; // 0: Pending, 1: Confirmed, 2: Packed, 3: Out for Delivery, 4: Delivered
  final List<TrackingEvent> trackingHistory;

  ShopOrder({
    required this.id,
    required this.date,
    required this.address,
    required this.status,
    required this.payment,
    required this.delivery,
    required this.note,
    required this.total,
    required this.source,
    required this.items,
    required this.trackingNumber,
    required this.courierName,
    required this.estimatedDelivery,
    this.trackingStep = 1,
    this.trackingHistory = const [],
  });
}

class DeliveryBikeTracker extends StatefulWidget {
  final int step; // 0..4
  final String courierName;
  final String eta;
  final bool autoAnimate;

  const DeliveryBikeTracker({
    super.key,
    required this.step,
    required this.courierName,
    required this.eta,
    this.autoAnimate = true,
  });

  @override
  State<DeliveryBikeTracker> createState() => _DeliveryBikeTrackerState();
}

class _DeliveryBikeTrackerState extends State<DeliveryBikeTracker> with SingleTickerProviderStateMixin {
  late final AnimationController _bobController;

  @override
  void initState() {
    super.initState();
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bobController.dispose();
    super.dispose();
  }

  double _targetProgress(int step) {
    switch (step.clamp(0, 4)) {
      case 0:
        return 0.08;
      case 1:
        return 0.30;
      case 2:
        return 0.56;
      case 3:
        return 0.82;
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stages = [
      tr('পেন্ডিং', 'Pending'),
      tr('কনফার্মড', 'Confirmed'),
      tr('প্যাকড', 'Packed'),
      tr('রাইডার পথে', 'Out'),
      tr('ডেলিভার্ড', 'Delivered'),
    ];
    final target = _targetProgress(widget.step);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: .55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.two_wheeler, color: lightGold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('লাইভ ডেলিভারি মুভমেন্ট', 'Live Delivery Movement'),
                  style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: gold.withValues(alpha: .5)),
                ),
                child: Text(
                  widget.eta.isEmpty ? tr('শীঘ্রই আসছে', 'On the way') : widget.eta,
                  style: const TextStyle(color: lightGold, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${tr('রাইডার / কুরিয়ার', 'Courier')}: ${widget.courierName}',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final trackWidth = constraints.maxWidth - 28;
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: 14,
                      right: 14,
                      top: 34,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.05, end: target),
                      duration: const Duration(milliseconds: 1100),
                      curve: Curves.easeInOutCubic,
                      builder: (context, progress, _) {
                        final bikeLeft = (trackWidth * progress).clamp(0.0, trackWidth);
                        return Stack(
                          children: [
                            Positioned(
                              left: 14,
                              top: 34,
                              child: Container(
                                width: bikeLeft,
                                height: 4,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [gold, lightGold]),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            Positioned(
                              left: bikeLeft,
                              top: 0,
                              child: AnimatedBuilder(
                                animation: _bobController,
                                builder: (context, child) {
                                  final dy = widget.autoAnimate && widget.step < 4
                                      ? (_bobController.value - 0.5) * 4.0
                                      : 0.0;
                                  return Transform.translate(
                                    offset: Offset(0, dy),
                                    child: child,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: panel,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: gold),
                                    boxShadow: const [BoxShadow(color: Color(0x55D4AF37), blurRadius: 8)],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.inventory_2, color: lightGold, size: 13),
                                      SizedBox(width: 2),
                                      Icon(Icons.two_wheeler, color: gold, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(stages.length, (i) {
              final done = i <= widget.step;
              return Expanded(
                child: Text(
                  stages[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: done ? lightGold : Colors.white38,
                    fontSize: 9.5,
                    fontWeight: done ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class DeliveryTrackingPage extends StatefulWidget {
  final List<ShopOrder> orders;
  final String? initialOrderId;
  final void Function(String orderId)? onAdvanceStep;

  const DeliveryTrackingPage({
    super.key,
    required this.orders,
    this.initialOrderId,
    this.onAdvanceStep,
  });

  @override
  State<DeliveryTrackingPage> createState() => _DeliveryTrackingPageState();
}

class _DeliveryTrackingPageState extends State<DeliveryTrackingPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedId = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialOrderId != null && widget.initialOrderId!.isNotEmpty) {
      _selectedId = widget.initialOrderId!;
    } else if (widget.orders.isNotEmpty) {
      _selectedId = widget.orders.first.id;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  ShopOrder? _findOrder() {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      for (final o in widget.orders) {
        if (o.id.toLowerCase().contains(query) || o.trackingNumber.toLowerCase().contains(query)) {
          return o;
        }
      }
    }
    for (final o in widget.orders) {
      if (o.id == _selectedId) return o;
    }
    return widget.orders.isNotEmpty ? widget.orders.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final order = _findOrder();
    return Scaffold(
      backgroundColor: black,
      appBar: AppBar(title: Text(tr('ডেলিভারি ট্র্যাকিং', 'Delivery Tracking'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: tr('অর্ডার আইডি বা ট্র্যাকিং নম্বর লিখুন', 'Enter Order ID or Tracking No.'),
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.orders.length > 1)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.orders.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final o = widget.orders[i];
                  final active = order?.id == o.id;
                  return ChoiceChip(
                    label: Text(o.id, style: TextStyle(color: active ? black : cream, fontSize: 11)),
                    selected: active,
                    selectedColor: gold,
                    backgroundColor: panel,
                    onSelected: (_) => setState(() {
                      _searchCtrl.clear();
                      _selectedId = o.id;
                    }),
                  );
                },
              ),
            ),
          const SizedBox(height: 14),
          if (order == null)
            EmptyPage(
              icon: Icons.local_shipping_outlined,
              title: tr('কোনো অর্ডার পাওয়া যায়নি', 'No order found'),
              subtitle: tr('অর্ডার কনফার্ম করলে এখানে লাইভ বাইক ট্র্যাকিং দেখতে পাবেন।', 'Place an order to see live bike tracking here.'),
            )
          else ...[
            DeliveryBikeTracker(
              step: order.trackingStep,
              courierName: order.courierName,
              eta: order.estimatedDelivery,
            ),
            const SizedBox(height: 14),
            Card(
              color: panel,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${tr('অর্ডার আইডি', 'Order ID')}: ${order.id}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                    Text('${tr('ট্র্যাকিং নম্বর', 'Tracking No.')}: ${order.trackingNumber}', style: const TextStyle(color: cream, fontSize: 12)),
                    Text('${tr('ঠিকানা', 'Address')}: ${order.address}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    const Divider(color: gold),
                    ...order.trackingHistory.map((ev) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.check_circle, color: gold, size: 18),
                          title: Text(ev.title, style: const TextStyle(color: cream, fontWeight: FontWeight.w600)),
                          subtitle: Text(ev.note, style: const TextStyle(color: Colors.white60, fontSize: 11)),
                          trailing: Text(ev.time, style: const TextStyle(color: lightGold, fontSize: 10)),
                        )),
                    if (widget.onAdvanceStep != null && order.trackingStep < 4) ...[
                      const SizedBox(height: 10),
                      goldButton(
                        tr('পরবর্তী ধাপে আপডেট করুন', 'Advance Delivery Stage'),
                        () {
                          widget.onAdvanceStep!(order.id);
                          setState(() {});
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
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
                    width: 94,
                    height: 94,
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
                        width: 82,
                        height: 82,
                        fit: BoxFit.cover,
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
  @override
  State<YourChoicesApp> createState() => _YourChoicesAppState();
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
    if (mounted) {
      setState(() {
        loggedIn = false;
        customerName = '';
        customerEmail = '';
        phone = '';
      });
    }
  }

  Future<bool> requestLogin() async {
    if (loggedIn) return true;
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return false;
    final ok = await navigator.push<bool>(MaterialPageRoute(builder: (_) => AuthPage(onSuccess: signIn)));
    return ok == true && loggedIn;
  }

  void _advanceOrderStep(String orderId) {
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final current = orders[idx];
    if (current.trackingStep >= 4) return;
    final nextStep = current.trackingStep + 1;
    final labels = ['Pending', 'Confirmed', 'Packed', 'Out for Delivery', 'Delivered'];
    final notes = [
      'Order received',
      'Order confirmed & assigned to dispatch',
      'Parcel packed and handed to rider',
      'Delivery man picked up parcel and on the way',
      'Delivered to customer address',
    ];
    final nowTime = DateTime.now().toString().substring(11, 16);
    final updatedHistory = [
      ...current.trackingHistory,
      TrackingEvent(title: labels[nextStep], time: nowTime, note: notes[nextStep]),
    ];
    setState(() {
      orders[idx] = ShopOrder(
        id: current.id,
        date: current.date,
        address: current.address,
        status: labels[nextStep],
        payment: current.payment,
        delivery: current.delivery,
        note: current.note,
        total: current.total,
        source: current.source,
        items: current.items,
        trackingNumber: current.trackingNumber,
        courierName: current.courierName,
        estimatedDelivery: nextStep == 4 ? 'Delivered' : current.estimatedDelivery,
        trackingStep: nextStep,
        trackingHistory: updatedHistory,
      );
    });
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
    String? createdOrderId;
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
          final nowStr = DateTime.now().toString().substring(0, 16);
          final timeOnly = DateTime.now().toString().substring(11, 16);
          for (final entry in groups.entries) {
            sequence++;
            final sourceItems = entry.value;
            final sourceSubtotal = sourceItems.fold<double>(0, (sum, item) => sum + item.product.price * item.quantity);
            final sourceShipping = sourceItems.fold<double>(0, (sum, item) => sum + item.shippingFee);
            final sourceDelivery = sourceItems
                .map((item) => item.shippingMethodName.isEmpty
                    ? 'Shipping not selected for ${item.product.name}'
                    : '${item.product.name}: ${item.shippingMethodName} (৳${item.shippingFee.toStringAsFixed(2)})${item.shippingEta.isEmpty ? '' : ' • ${item.shippingEta}'}')
                .join(' | ');
            final orderId = 'YC${DateTime.now().millisecondsSinceEpoch}-$sequence';
            createdOrderId = orderId;
            final courier = entry.key == 'Own Product' ? 'Your Choices Express Rider' : '${entry.key} Courier';
            orders.insert(
              0,
              ShopOrder(
                id: orderId,
                date: nowStr,
                address: address,
                status: 'Out for Delivery',
                payment: payment,
                delivery: sourceDelivery,
                note: note,
                total: sourceSubtotal + sourceShipping,
                source: entry.key,
                items: sourceItems.map((e) => '${e.product.name} (${e.variation}) × ${e.quantity}').toList(),
                trackingNumber: 'TRK-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}-$sequence',
                courierName: courier,
                estimatedDelivery: '30-45 mins',
                trackingStep: 3,
                trackingHistory: [
                  TrackingEvent(title: 'Pending', time: timeOnly, note: 'Order placed'),
                  TrackingEvent(title: 'Confirmed', time: timeOnly, note: 'Order confirmed'),
                  TrackingEvent(title: 'Packed', time: timeOnly, note: 'Parcel packed'),
                  TrackingEvent(title: 'Out for Delivery', time: timeOnly, note: 'Rider picked up parcel & started'),
                ],
              ),
            );
          }
          if (fromCart) cart.clear();
        }),
      ),
    ));
    if (result == true && mounted && createdOrderId != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order confirmed! Delivery rider started.')));
      navigator.push(MaterialPageRoute(
        builder: (_) => DeliveryTrackingPage(
          orders: orders,
          initialOrderId: createdOrderId,
          onAdvanceStep: _advanceOrderStep,
        ),
      ));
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
            ? YourChoicesIntro(onFinished: () {
                if (mounted) setState(() => _introFinished = true);
              })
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
                onAdvanceOrderStep: _advanceOrderStep,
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
  final void Function(String orderId) onAdvanceOrderStep;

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
    required this.onAdvanceOrderStep,
  });

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final List<Product> _products = [];
  List<HomeSlider> _mainSliders = [];
  List<HomeSlider> _offerSliders = [];
  List<ShopCategoryNode> _websiteCategories = [];
  List<Product> _flashProducts = [];
  bool _flashActive = false;
  Timer? _flashTimer;
  int _flashRemaining = 0;
  bool _homeLoading = true;
  String? _homeError;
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
    _loadHomepageData();
  }

  Future<void> _loadHomepageData() async {
    if (mounted) {
      setState(() {
        _homeLoading = true;
        _homeError = null;
      });
    }
    try {
      final data = await HomepageApiService.fetch();
      if (!mounted) return;
      setState(() {
        _mainSliders = data.mainSliders;
        _offerSliders = data.offerSliders;
        _websiteCategories = data.categories;
        _flashProducts = data.flashProducts;
        _flashActive = data.flashActive;
        _flashRemaining = data.flashRemaining;
        _homeLoading = false;
        _flashTimer?.cancel();
        if (_flashActive && _flashRemaining > 0) {
          _flashTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
            if (!mounted || _flashRemaining <= 0) {
              timer.cancel();
              return;
            }
            setState(() => _flashRemaining--);
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _homeLoading = false;
          _homeError = e.toString();
        });
      }
    }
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
    _flashTimer?.cancel();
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

  void _openTracking([String? orderId]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeliveryTrackingPage(
          orders: widget.orders,
          initialOrderId: orderId,
          onAdvanceStep: widget.onAdvanceOrderStep,
        ),
      ),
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
          IconButton(tooltip: tr('ডেলিভারি ট্র্যাক', 'Track Delivery'), onPressed: () => _openTracking(), icon: const Icon(Icons.two_wheeler, color: gold)),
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
          NavigationDestination(
            icon: Badge(
              isLabelVisible: widget.cartCount > 0,
              label: Text('${widget.cartCount}', style: const TextStyle(fontSize: 9)),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: tr('কার্ট', 'Cart'),
          ),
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
              _drawerItem(Icons.two_wheeler, tr('ডেলিভারি ট্র্যাক', 'Track Delivery'), () => _openTracking()),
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
          onAdvanceOrderStep: widget.onAdvanceOrderStep,
        ),
      ),
    );
  }

  void openWishlist() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WishlistPage(
            products: _products,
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
          content: Column(mainAxisSize: MainAxisSize.min, children: [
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
          ]),
        ),
      );

  Widget homePage() {
    final shown = _products
        .where((p) =>
            (category == 'All' || p.websiteCategory == category || p.category == category || p.subcategory == category || p.subsubcategory == category) &&
            (subcategory.isEmpty || p.subcategory == subcategory) &&
            (subsubcategory.isEmpty || p.subsubcategory == subsubcategory) &&
            (search.isEmpty || p.name.toLowerCase().contains(search.toLowerCase()) || p.category.toLowerCase().contains(search.toLowerCase())) &&
            p.price <= maxPrice)
        .toList();
    final featured = shown.take(8).toList();
    return Container(
      color: black,
      child: RefreshIndicator(
        color: gold,
        backgroundColor: panel,
        onRefresh: () async {
          await Future.wait([_loadProducts(reset: true), _loadHomepageData()]);
        },
        child: ListView(
          controller: _homeScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 22),
          children: [
            if (_homeLoading && _mainSliders.isEmpty) const SizedBox(height: 190, child: Center(child: CircularProgressIndicator(color: gold))),
            if (_mainSliders.isNotEmpty) _buildMainSlider(),
            if (_homeError != null && _mainSliders.isEmpty) _homeRetryBanner(),
            if (_websiteCategories.isNotEmpty) ...[
              _homeHeadingDark(tr('ক্যাটাগরি', 'Categories'), Icons.grid_view_rounded, () => goTab(1)),
              SizedBox(
                height: 118,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: _websiteCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final c = _websiteCategories[i];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          category = c.name;
                          subcategory = '';
                          subsubcategory = '';
                        });
                        goTab(1);
                      },
                      child: Container(
                        width: 100,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: gold.withValues(alpha: .55))),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (c.image.startsWith('http'))
                            ClipRRect(borderRadius: BorderRadius.circular(30), child: Image.network(c.image, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.category, color: gold, size: 38)))
                          else
                            const Icon(Icons.category, color: gold, size: 38),
                          const SizedBox(height: 7),
                          Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: cream, fontSize: 11, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ],
            if (_offerSliders.isNotEmpty) ...[
              _homeHeadingDark(tr('বিশেষ অফার', 'Special Offers'), Icons.local_offer, () => goTab(2)),
              SizedBox(
                height: 142,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: _offerSliders.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => _offerSliderCard(_offerSliders[i]),
                ),
              ),
            ],
            if (_flashActive && _flashProducts.isNotEmpty) ...[
              _homeHeadingDark(tr('ফ্ল্যাশ ডিল', 'Flash Deals'), Icons.flash_on, () => goTab(2)),
              if (_flashRemaining > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text('${tr('সময় বাকি', 'Time left')}: ${_formatCountdown(_flashRemaining)}', style: const TextStyle(color: lightGold, fontWeight: FontWeight.bold)),
                ),
              const SizedBox(height: 9),
              _productHorizontalList(_flashProducts),
            ],
            _homeHeadingDark(tr('নতুন ও জনপ্রিয় পণ্য', 'Featured Products'), Icons.workspace_premium, () => goTab(1)),
            if (featured.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: featured.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .70, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemBuilder: (context, i) => _featuredProductCard(featured[i]),
                ),
              ),
            if (_isLoadingProducts && _products.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: gold))),
            if (_productError != null && _products.isEmpty)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(children: [
                  Text('${tr('পণ্য লোড করা যায়নি', 'Could not load products')}: $_productError', style: const TextStyle(color: Colors.red)),
                  TextButton(onPressed: () => _loadProducts(reset: true), child: Text(tr('আবার চেষ্টা করুন', 'Retry'))),
                ]),
              ),
            if (_isLoadingMore) const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: gold))),
            const SizedBox(height: 20),
            const ShopFooter(),
          ],
        ),
      ),
    );
  }

  String _formatCountdown(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Widget _homeHeadingDark(String title, IconData icon, VoidCallback onSeeAll) => Padding(
        padding: const EdgeInsets.fromLTRB(15, 19, 12, 10),
        child: Row(children: [
          Icon(icon, color: gold, size: 22),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(color: cream, fontSize: 17, fontWeight: FontWeight.w800))),
          TextButton(onPressed: onSeeAll, child: Text(tr('সব দেখুন', 'See All'), style: const TextStyle(color: lightGold, fontSize: 11))),
        ]),
      );

  Widget _homeRetryBanner() => Padding(
        padding: const EdgeInsets.all(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withValues(alpha: .4))),
          child: Row(children: [
            const Icon(Icons.cloud_off, color: gold),
            const SizedBox(width: 10),
            Expanded(child: Text(tr('হোমপেজের কিছু তথ্য লোড হয়নি', 'Some homepage content could not load'), style: const TextStyle(color: cream))),
            TextButton(onPressed: _loadHomepageData, child: Text(tr('আবার চেষ্টা', 'Retry'), style: const TextStyle(color: lightGold))),
          ]),
        ),
      );

  Widget _buildMainSlider() => SizedBox(
        height: 205,
        child: PageView.builder(
          itemCount: _mainSliders.length,
          itemBuilder: (context, index) {
            final slide = _mainSliders[index];
            return GestureDetector(
              onTap: () => _openExternalLink(slide.link),
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withValues(alpha: .65))),
                child: Stack(fit: StackFit.expand, children: [
                  slide.mediaType == 'video'
                      ? Container(color: panel, child: const Center(child: Icon(Icons.play_circle_outline, color: gold, size: 58)))
                      : Image.network(slide.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: panel, child: const Icon(Icons.image_not_supported, color: gold, size: 40))),
                  DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomLeft, end: Alignment.topRight, colors: [black.withValues(alpha: .85), Colors.transparent]))),
                  if (slide.title.isNotEmpty || slide.description.isNotEmpty)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (slide.title.isNotEmpty) Text(slide.title, style: const TextStyle(color: cream, fontSize: 20, fontWeight: FontWeight.w900)),
                        if (slide.description.isNotEmpty) Text(slide.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: lightGold, fontSize: 12)),
                      ]),
                    ),
                ]),
              ),
            );
          },
        ),
      );

  Widget _offerSliderCard(HomeSlider slide) => GestureDetector(
        onTap: () => _openExternalLink(slide.link),
        child: Container(
          width: 270,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: gold.withValues(alpha: .55))),
          child: Stack(fit: StackFit.expand, children: [
            slide.mediaType == 'video'
                ? Container(color: panel, child: const Center(child: Icon(Icons.play_circle_outline, color: gold, size: 48)))
                : Image.network(slide.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: panel, child: const Icon(Icons.local_offer, color: gold))),
            Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [black.withValues(alpha: .88), Colors.transparent]))),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (slide.title.isNotEmpty) Text(slide.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontWeight: FontWeight.bold, fontSize: 14)),
                if (slide.buttonText.isNotEmpty) Text(slide.buttonText, style: const TextStyle(color: lightGold, fontSize: 11)),
              ]),
            ),
          ]),
        ),
      );

  void _openExternalLink(String link) {
    if (link.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('এই লিংক খোলার সুবিধা পরবর্তী ধাপে যুক্ত হবে', 'Link opening will be enabled in a later step'))));
  }

  Widget _productHorizontalList(List<Product> products) => SizedBox(
        height: 245,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, i) => SizedBox(width: 155, child: _featuredProductCard(products[i])),
        ),
      );

  Widget _featuredProductCard(Product p) {
    final discount = p.oldPrice > p.price && p.oldPrice > 0 ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;
    return GestureDetector(
      onTap: () => openDetails(p),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: gold.withValues(alpha: .55))),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              ProductImage(url: p.image, fit: BoxFit.cover),
              if (discount > 0)
                Positioned(
                  left: 7,
                  top: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(12)),
                    child: Text('$discount% OFF', style: const TextStyle(color: lightGold, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  onPressed: () => widget.onWishlist(p),
                  icon: Icon(widget.wishlist.contains(p.id) ? Icons.favorite : Icons.favorite_border, color: black),
                ),
              ),
            ]),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(9, 7, 9, 2), child: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: black, fontWeight: FontWeight.bold, fontSize: 12))),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 3, 9, 8),
            child: Row(children: [
              Expanded(child: Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(color: black, fontSize: 16, fontWeight: FontWeight.w900))),
              IconButton(onPressed: () => widget.onAdd(p, p.variations.first, 1), visualDensity: VisualDensity.compact, icon: const Icon(Icons.add_shopping_cart, color: black)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget categoriesPage() => Container(
        color: black,
        child: ListView(padding: const EdgeInsets.fromLTRB(14, 16, 14, 24), children: [
          SectionTitle(tr('এক্সপ্লোর ক্যাটাগরি', 'Explore Categories')),
          Text(tr('আপনার পছন্দের বিভাগটি বেছে নিন', 'Discover products by category'), style: const TextStyle(color: lightGold, fontSize: 12)),
          const SizedBox(height: 16),
          if (_websiteCategories.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const Icon(Icons.category_outlined, color: gold, size: 40),
                const SizedBox(height: 8),
                Text(tr('ক্যাটাগরি পাওয়া যায়নি', 'No categories available'), style: const TextStyle(color: cream)),
                TextButton(onPressed: _loadHomepageData, child: Text(tr('আবার চেষ্টা করুন', 'Retry'))),
              ]),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _websiteCategories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .94, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemBuilder: (context, index) {
                final node = _websiteCategories[index];
                return _LuxuryCategoryCard(node: node, onTap: () => _openCategoryBrowser(node));
              },
            ),
          const SizedBox(height: 20),
          const ShopFooter(),
        ]),
      );

  void _openCategoryBrowser(ShopCategoryNode node) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryBrowserPage(
          root: node,
          onSelect: (selected) {
            setState(() {
              category = selected.name;
              subcategory = '';
              subsubcategory = '';
            });
            Navigator.popUntil(context, (route) => route.isFirst);
            goTab(0);
          },
        ),
      ),
    );
  }

  Widget offersPage() {
    final deals = _products.where((p) => p.oldPrice > p.price).toList();
    return Container(
      color: black,
      child: ListView(padding: const EdgeInsets.all(14), children: [
        SectionTitle(tr('বিশেষ অফার', 'Special Offers')),
        if (_offerSliders.isEmpty && deals.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Text(tr('বর্তমানে কোনো অফার পাওয়া যায়নি', 'No offers are available right now'), style: const TextStyle(color: cream))),
        ..._offerSliders.map((slide) => Padding(padding: const EdgeInsets.only(bottom: 12), child: AspectRatio(aspectRatio: 16 / 7, child: _offerSliderCard(slide)))),
        ...deals.map((p) => Card(
              color: panel,
              child: ListTile(
                leading: SizedBox(width: 52, height: 52, child: ProductImage(url: p.image, fit: BoxFit.cover)),
                title: Text(p.name, style: const TextStyle(color: cream)),
                subtitle: Text('৳${p.price.toStringAsFixed(0)} • ৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: gold)),
                onTap: () => openDetails(p),
              ),
            )),
        const ShopFooter(),
      ]),
    );
  }

  void openDetails(Product p) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailsPage(
            product: p,
            allProducts: _products,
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
    return ListView(padding: const EdgeInsets.all(15), children: [
      SectionTitle(tr('শপিং কার্ট', 'Shopping Cart')),
      ...List.generate(widget.cart.length, (i) => CartTile(item: widget.cart[i], onMinus: () => widget.onQty(i, -1), onPlus: () => widget.onQty(i, 1))),
      const SizedBox(height: 12),
      Text('${tr('সাবটোটাল', 'Subtotal')}: ৳${total.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 20)),
      goldButton(tr('চেকআউট করুন', 'Proceed to Checkout'), widget.onCartCheckout),
    ]);
  }

  Widget ordersPage() => OrdersPage(
        orders: widget.orders,
        showAppBar: false,
        onAdvanceStep: widget.onAdvanceOrderStep,
      );
}

class _LuxuryCategoryCard extends StatelessWidget {
  final ShopCategoryNode node;
  final VoidCallback onTap;
  const _LuxuryCategoryCard({required this.node, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFF171717),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: gold.withValues(alpha: .55)),
            boxShadow: [BoxShadow(color: gold.withValues(alpha: .07), blurRadius: 14, spreadRadius: 1)],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: node.image.startsWith('http')
                    ? Image.network(node.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _categoryArtwork(node.name))
                    : _categoryArtwork(node.name),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
              child: Row(children: [
                Expanded(child: Text(node.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontSize: 12, fontWeight: FontWeight.w700))),
                const Icon(Icons.arrow_forward_ios_rounded, color: gold, size: 12),
              ]),
            ),
          ]),
        ),
      );
}

Widget _categoryArtwork(String name) {
  final value = name.toLowerCase();
  IconData icon = Icons.category_rounded;
  if (value.contains('fashion') || value.contains('cloth') || value.contains('wear')) {
    icon = Icons.checkroom_rounded;
  } else if (value.contains('elect') || value.contains('computer') || value.contains('phone')) {
    icon = Icons.devices_rounded;
  } else if (value.contains('home') || value.contains('kitchen')) {
    icon = Icons.chair_rounded;
  } else if (value.contains('beauty') || value.contains('health')) {
    icon = Icons.spa_rounded;
  } else if (value.contains('auto') || value.contains('motor')) {
    icon = Icons.directions_car_filled_rounded;
  } else if (value.contains('baby') || value.contains('mother')) {
    icon = Icons.child_friendly_rounded;
  } else if (value.contains('sport') || value.contains('outdoor')) {
    icon = Icons.sports_soccer_rounded;
  }
  return Container(color: const Color(0xFF211C10), alignment: Alignment.center, child: Icon(icon, color: lightGold, size: 48));
}

class CategoryBrowserPage extends StatelessWidget {
  final ShopCategoryNode root;
  final ValueChanged<ShopCategoryNode> onSelect;
  const CategoryBrowserPage({super.key, required this.root, required this.onSelect});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: black,
        appBar: AppBar(title: Text(root.name, style: const TextStyle(color: lightGold, fontWeight: FontWeight.w700)), iconTheme: const IconThemeData(color: gold)),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [Color(0xFF302712), panel]), border: Border.all(color: gold.withValues(alpha: .45))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(root.name, style: const TextStyle(color: lightGold, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('${root.children.length} ${tr('টি বিভাগ', 'subcategories')}', style: const TextStyle(color: cream, fontSize: 12)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => onSelect(root),
                icon: const Icon(Icons.grid_view_rounded),
                label: Text(tr('এই ক্যাটাগরির সব পণ্য', 'View all in this category')),
                style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          if (root.children.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(30), child: Text(tr('এই ক্যাটাগরিতে সাবক্যাটাগরি নেই', 'No subcategories in this section'), style: const TextStyle(color: cream))))
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: root.children.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .94, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemBuilder: (_, i) {
                final sub = root.children[i];
                return _LuxuryCategoryCard(
                  node: sub,
                  onTap: () {
                    if (sub.children.isEmpty) {
                      onSelect(sub);
                      return;
                    }
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryBrowserPage(root: sub, onSelect: onSelect)));
                  },
                );
              },
            ),
        ]),
      );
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
  final void Function(String orderId)? onAdvanceOrderStep;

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
    this.onAdvanceOrderStep,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('প্রোফাইল', 'Profile'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Icon(Icons.account_circle, color: gold, size: 75),
          Center(child: Text(loggedIn ? name : tr('অতিথি', 'Welcome Guest'), style: const TextStyle(color: gold, fontSize: 22))),
          if (loggedIn) ...[
            ListTile(leading: const Icon(Icons.email_outlined, color: gold), title: Text(email), subtitle: Text(phone)),
            ListTile(
              leading: const Icon(Icons.receipt_long, color: gold),
              title: Text(tr('আমার অর্ডার', 'My Orders')),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersPage(orders: orders, onAdvanceStep: onAdvanceOrderStep))),
            ),
            goldButton(tr('লগআউট', 'Logout'), () {
              onLogout();
              Navigator.pop(context);
            }),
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
        tilePadding: EdgeInsets.zero,
        collapsedIconColor: gold,
        iconColor: gold,
        title: Text(tr(bn, en), style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
        children: items.map((v) => ListTile(dense: true, contentPadding: const EdgeInsets.only(left: 12), title: Text(v.split('|')[isBangla.value ? 0 : 1], style: const TextStyle(fontSize: 12, color: Colors.white70)))).toList(),
      );

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 18),
        padding: const EdgeInsets.all(16),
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withValues(alpha: .3))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: Stack(children: [
                Positioned.fill(child: ProductImage(url: product.image, fit: BoxFit.contain)),
                Positioned(right: 3, top: 3, child: IconButton(onPressed: onFavorite, icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: gold))),
                Positioned(left: 8, top: 8, child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(6)), child: Text(product.stock > 0 ? 'In Stock' : 'Sold Out', style: const TextStyle(fontSize: 10, color: lightGold)))),
              ]),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(children: [
                Text('৳${product.price.toStringAsFixed(0)}', style: const TextStyle(color: gold, fontSize: 16)),
                if (product.oldPrice > product.price) ...[const SizedBox(width: 7), Text('৳${product.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough))],
              ]),
            ),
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
    super.key,
    required this.product,
    required this.allProducts,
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('অর্ডারের আগে API থেকে একটি শিপিং মেথড নির্বাচন করুন।', 'Please load and select a shipping method before ordering.')),
      ));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('কার্টে যোগ করা হয়েছে ($quantityটি)', 'Added $quantity item(s) to cart'))));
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
      setState(() {
        _loadingShipping = false;
        _shippingError = null;
        _shippingResult = null;
        _selectedShippingIndex = -1;
      });
      return;
    }
    setState(() {
      _loadingShipping = true;
      _shippingError = null;
    });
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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        if (link.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link));
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Affiliate Link কপি হয়েছে। ব্রাউজারে পেস্ট করে অর্ডার সম্পন্ন করুন।', 'Affiliate link copied. Paste it in your browser to complete the purchase.'))));
                }
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(tr('AFFILIATE LINK কপি করুন', 'COPY AFFILIATE LINK')),
              style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold)),
            ),
          ),
        ],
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
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(method.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: cream, fontSize: 12, fontWeight: FontWeight.w600)),
                if (method.deliveryTime.isNotEmpty) Text('${tr('ডেলিভারি সময়', 'Delivery time')}: ${method.deliveryTime}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
              ]),
            ),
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
        if (_loadingShipping) const Padding(padding: EdgeInsets.all(7), child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: gold, strokeWidth: 2)))),
        if (!_loadingShipping && _shippingError != null) ...[
          Text(_shippingError!, style: const TextStyle(color: Colors.redAccent, fontSize: 11)),
          TextButton(onPressed: _loadShipping, child: Text(tr('আবার চেষ্টা করুন', 'Try again'))),
        ],
        if (!_loadingShipping && _shippingError == null && !hasMethods)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(
              _shippingResult?.message.isNotEmpty == true ? _shippingResult!.message : tr('এই পণ্যের শিপিং তথ্য এখন API থেকে পাওয়া যাচ্ছে না।', 'Shipping information is not currently available from the API.'),
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ),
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
          if (_showAllShippingMethods || selectedIndex < 0) ...List.generate(methods.length, (i) => i).where((i) => i != selectedIndex).map((i) => methodTile(i)),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final related = widget.allProducts.where((x) => x.category == p.category && x.id != p.id).toList();
    final images = p.galleryImages.isNotEmpty ? p.galleryImages : <String>[p.image];
    final safeIndex = selectedGalleryIndex.clamp(0, images.length - 1).toInt();
    final colors = p.variationImages.keys.toList();
    final sizeOptions = p.sizes;
    final discount = p.oldPrice > p.price ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;
    final tabs = [tr('বিবরণ', 'Description'), '${tr('রিভিউ', 'Reviews')} (${p.reviewCount})'];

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
            onPressed: () => setState(() {
              favorite = !favorite;
              widget.onWishlist();
            }),
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: gold, size: 20),
          ),
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final gap = constraints.maxHeight < 720 ? 6.0 : 9.0;
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: gold.withValues(alpha: .28)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                      left: 10,
                      top: 10,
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
                      children: List.generate(
                        images.length,
                        (i) => GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedGalleryIndex = i;
                              selectedColorImage = null;
                            });
                            if (_galleryController.hasClients) {
                              _galleryController.animateToPage(i, duration: const Duration(milliseconds: 220), curve: Curves.easeInOut);
                            }
                          },
                          child: Container(
                            width: 52,
                            margin: const EdgeInsets.only(right: 7),
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: black,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: selectedColorImage == null && safeIndex == i ? gold : Colors.white24, width: selectedColorImage == null && safeIndex == i ? 1.8 : 1),
                            ),
                            child: ClipRRect(borderRadius: BorderRadius.circular(5), child: ProductImage(url: images[i], fit: BoxFit.cover)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: gap),
                Text(p.name, style: const TextStyle(color: cream, fontSize: 16, height: 1.2, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                  Text('৳${p.price.toStringAsFixed(0)}', style: const TextStyle(color: lightGold, fontSize: 21, fontWeight: FontWeight.bold)),
                  if (p.oldPrice > p.price) Text('৳${p.oldPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white54, fontSize: 12, decoration: TextDecoration.lineThrough)),
                  if (discount > 0) Text('$discount% OFF', style: const TextStyle(color: Colors.greenAccent, fontSize: 10.5, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 5),
                Row(children: [
                  Icon(p.stock > 0 ? Icons.check_circle : Icons.cancel, color: p.stock > 0 ? Colors.green : Colors.redAccent, size: 14),
                  const SizedBox(width: 5),
                  Text(p.stock > 0 ? tr('স্টকে আছে', 'In Stock') : tr('স্টক নেই', 'Out of Stock'), style: TextStyle(color: p.stock > 0 ? Colors.green : Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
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
                          onTap: () => setState(() {
                            variation = colorName;
                            selectedColorImage = thumb;
                          }),
                          child: Container(
                            width: 48,
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(color: black, borderRadius: BorderRadius.circular(6), border: Border.all(color: selected ? gold : Colors.white24, width: selected ? 1.5 : 0.8)),
                            child: Column(children: [
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: ProductImage(url: thumb, fit: BoxFit.cover))),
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
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: quantity > 1
                        ? () {
                            setState(() => quantity--);
                            _loadShipping();
                          }
                        : null,
                    icon: const Icon(Icons.remove_circle_outline, color: gold, size: 21),
                  ),
                  Text('$quantity', style: const TextStyle(color: cream, fontSize: 14, fontWeight: FontWeight.bold)),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: quantity < p.stock
                        ? () {
                            setState(() => quantity++);
                            _loadShipping();
                          }
                        : null,
                    icon: const Icon(Icons.add_circle_outline, color: gold, size: 21),
                  ),
                ]),
                SizedBox(height: gap),
                if (_isAliExpress) _affiliatePanel() else _shippingPanel(),
                SizedBox(height: gap),
                Row(children: [
                  Expanded(child: SizedBox(height: 40, child: goldButton(tr('কার্টে যোগ করুন', 'ADD TO CART'), _canPurchaseNow ? () => _submitPurchase(buyNow: false) : null))),
                  const SizedBox(width: 8),
                  Expanded(child: SizedBox(height: 40, child: goldButton(tr('এখনই কিনুন', 'BUY NOW'), _canPurchaseNow ? () => _submitPurchase(buyNow: true) : null))),
                ]),
                SizedBox(height: gap + 2),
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
                if (selectedTabIndex == 0)
                  Text(p.description.isEmpty ? tr('বিবরণ পাওয়া যায়নি', 'No description available') : p.description, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.35))
                else
                  Text(p.rating > 0 ? '★ ${p.rating.toStringAsFixed(1)} (${p.reviewCount} ${tr('রিভিউ', 'Reviews')})' : tr('এখনও কোনো রিভিউ নেই', 'No reviews yet'), style: const TextStyle(color: lightGold, fontSize: 11.5)),
                if (related.isNotEmpty) ...[
                  SizedBox(height: gap + 2),
                  Text(tr('সম্পর্কিত পণ্য', 'Related Products'), style: const TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.bold)),
                  ...related.take(4).map((x) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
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
          controller: controller,
          obscureText: secret,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: gold),
            suffixIcon: suffix,
            filled: true,
            fillColor: black,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: gold.withValues(alpha: .35))),
          ),
        ),
      );

  Future<void> login() async {
    final value = identifier.text.trim();
    final pass = password.text;
    if (value.isEmpty || pass.isEmpty) {
      message('ইমেইল অথবা মোবাইল নম্বর এবং পাসওয়ার্ড লিখুন।');
      return;
    }
    if (!value.contains('@') && !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(value)) {
      message('মোবাইল নম্বর country code-সহ লিখুন। উদাহরণ: +9665XXXXXXXX');
      return;
    }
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
    if (n.isEmpty || e.isEmpty || p.isEmpty || pass.isEmpty || confirm.isEmpty) {
      message('নাম, ইমেইল, মোবাইল নম্বর ও পাসওয়ার্ড—সব ঘর পূরণ করুন।');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      message('সঠিক ইমেইল লিখুন।');
      return;
    }
    if (!RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(p)) {
      message('সঠিক মোবাইল নম্বর country code-সহ লিখুন। উদাহরণ: +9665XXXXXXXX');
      return;
    }
    if (pass.length < 8) {
      message('পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের দিন।');
      return;
    }
    if (pass != confirm) {
      message('দুটি পাসওয়ার্ড মিলছে না।');
      return;
    }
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
    identifier.dispose();
    password.dispose();
    name.dispose();
    email.dispose();
    phone.dispose();
    confirmController.dispose();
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
                key: ValueKey(mode),
                width: 520,
                padding: const EdgeInsets.all(22),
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
                    goldButton(busy ? 'PLEASE WAIT...' : 'SIGN IN', busy ? null : login),
                    const SizedBox(height: 8),
                    TextButton(onPressed: busy ? null : () => setState(() => mode = 'register'), child: const Text('CREATE A NEW ACCOUNT', style: TextStyle(color: lightGold, fontWeight: FontWeight.bold))),
                  ] else ...[
                    field(name, 'Full Name', Icons.person_outline),
                    field(email, 'Email Address', Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                    field(phone, 'Mobile Number (+country code)', Icons.phone_outlined, keyboardType: TextInputType.phone),
                    field(password, 'Password', Icons.lock_outline, secret: obscure),
                    field(confirmController, 'Confirm Password', Icons.lock_reset, secret: true),
                    const SizedBox(height: 8),
                    goldButton(busy ? 'PLEASE WAIT...' : 'CREATE ACCOUNT', busy ? null : startRegistration),
                    TextButton(onPressed: busy ? null : () => setState(() => mode = 'login'), child: const Text('ALREADY HAVE AN ACCOUNT? SIGN IN', style: TextStyle(color: lightGold))),
                  ],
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
          Row(children: [
            for (int i = 0; i < 3; i++) Expanded(child: Container(height: 4, margin: const EdgeInsets.symmetric(horizontal: 3), decoration: BoxDecoration(color: i <= step ? gold : Colors.white24, borderRadius: BorderRadius.circular(5))))
          ]),
          const SizedBox(height: 16),
          if (step == 0) ...[
            heading('Customer Information'),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name *', prefixIcon: Icon(Icons.person_outline, color: gold))),
            TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number *', prefixIcon: Icon(Icons.phone_outlined, color: gold))),
            const SizedBox(height: 14),
            heading('Delivery Address'),
            if (saved.isNotEmpty)
              ...saved.map((a) => RadioListTile<String>(
                    value: a,
                    groupValue: selected,
                    activeColor: gold,
                    title: Text(a),
                    onChanged: (v) => setState(() {
                      selected = v ?? '';
                      address.text = selected;
                    }),
                  )),
            TextField(controller: address, maxLines: 2, decoration: const InputDecoration(labelText: 'Full Delivery Address *', hintText: 'House, road, area, thana, district', prefixIcon: Icon(Icons.location_on_outlined, color: gold))),
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: saveAddress, child: const Text('SAVE ADDRESS', style: TextStyle(color: lightGold)))),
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
                  Text('Name: ${name.text}'),
                  Text('Mobile: ${phone.text}'),
                  Text('Address: ${address.text}'),
                  const Divider(color: gold),
                  Text('Delivery: $delivery'),
                  ...sourceGroups.entries.map((entry) => Text('${entry.key}: ৳${entry.value.fold<double>(0, (sum, item) => sum + item.shippingFee).toStringAsFixed(2)}')),
                  Text('Payment: $payment'),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            goldButton(submitting ? 'PLEASE WAIT...' : 'CONFIRM YOUR ORDER', submitting ? null : confirm),
          ],
        ]),
      );
}

class OrdersPage extends StatelessWidget {
  final List<ShopOrder> orders;
  final bool showAppBar;
  final void Function(String orderId)? onAdvanceStep;

  const OrdersPage({super.key, required this.orders, this.showAppBar = true, this.onAdvanceStep});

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
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            iconColor: gold,
                            collapsedIconColor: gold,
                            title: Text(order.id, style: const TextStyle(color: gold)),
                            subtitle: Text('${order.source} • ${order.date} • ${order.status} • ৳${order.total.toStringAsFixed(0)}'),
                            children: [
                              ...order.items.map((item) => ListTile(title: Text(item))),
                              ListTile(leading: const Icon(Icons.location_on, color: gold), title: Text(order.address)),
                              ListTile(leading: const Icon(Icons.payment, color: gold), title: Text(order.payment)),
                              ListTile(leading: const Icon(Icons.local_shipping, color: gold), title: Text(order.delivery)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DeliveryBikeTracker(
                            step: order.trackingStep,
                            courierName: order.courierName,
                            eta: order.estimatedDelivery,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DeliveryTrackingPage(
                                  orders: orders,
                                  initialOrderId: order.id,
                                  onAdvanceStep: onAdvanceStep,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.two_wheeler, color: lightGold),
                            label: Text(tr('বিস্তারিত ট্র্যাকিং দেখুন', 'Open Full Tracking')),
                            style: OutlinedButton.styleFrom(foregroundColor: lightGold, side: const BorderSide(color: gold)),
                          ),
                        ],
                      ),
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

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Customer Support')), body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Your Choices Support\n\nConnect your WhatsApp Business number, email and support API here.', textAlign: TextAlign.center))));
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('About Your Choices')), body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Discover quality products at affordable prices with easy ordering and reliable home delivery across Bangladesh.', textAlign: TextAlign.center))));
}

class EmptyPage extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const EmptyPage({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: gold, size: 65),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(color: gold, fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ]),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold));
}

Widget goldButton(String label, VoidCallback? onPressed) => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: black,
          disabledBackgroundColor: Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
