import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings_model.dart';
import '../models/customer_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/employee_model.dart';
import '../models/incentive_model.dart';
import '../models/invoice_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/payment_model.dart';
import '../models/product_model.dart';

/// GST Treatment dropdown option with title and description subtitle.
class GstTreatmentOption {
  const GstTreatmentOption({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;
}

/// Detailed breakdown of configured Order Buffer limit violations for a customer.
class OrderBufferCheckResult {
  const OrderBufferCheckResult({
    required this.parts,
    this.exceededOrderCount = false,
    this.exceededBalance = false,
  });

  final List<String> parts;
  final bool exceededOrderCount;
  final bool exceededBalance;

  bool get isExceeded => parts.isNotEmpty;
  String get summary => parts.join(' · ');
  String get summaryWithHint =>
      isExceeded ? '$summary. This order can only be sent for approval.' : '';
}

/// Central reactive state store for Giant Merchants sales operations.
class SalesDataService extends ChangeNotifier {
  SalesDataService({
    DateTime Function()? clock,
    bool initialAuthenticated = false,
  })  : _clock = clock ?? DateTime.now,
        _isAuthenticated = initialAuthenticated {
    final today = AppFormatters.dateOnly(_clock());
    _selectedRange = DateTimeRange(start: today, end: today);
    _seedInitialCatalogAndCustomers(today);
  }

  final DateTime Function() _clock;
  late DateTimeRange _selectedRange;
  bool _isAuthenticated;

  EmployeeModel _currentEmployee = const EmployeeModel(
    id: 'GM-EMP-042',
    name: 'Basha',
    role: 'Senior Sales Executive',
    phone: '+91 98401 44210',
    email: 'basha@giantmerchants.in',
    territory: 'Chennai & South Distribution',
  );

  final List<ProductModel> _products = const [
    // Category 1: cookies -> Cream Cookies (5) & Choco & Butter (5)
    ProductModel(
      id: 'prod-borbon',
      sku: '123',
      name: 'borbon',
      category: 'cookies',
      subCategory: 'Cream Cookies',
      unit: 'box',
      mrp: 20.00,
      unitPrice: 200.00,
      sellingPrice: 198.00,
      tier1Price: 180.00,
      tier2Price: 188.00,
      tier3Price: 195.00,
      stockQuantity: 200,
      gstRate: 0.05,
      incentivePerUnit: 100.0,
    ),
    ProductModel(
      id: 'prod-cookie-van',
      sku: '124',
      name: 'Vanilla Cream',
      category: 'cookies',
      subCategory: 'Cream Cookies',
      unit: 'box',
      mrp: 160.00,
      unitPrice: 150.00,
      sellingPrice: 145.00,
      tier1Price: 132.00,
      tier2Price: 138.00,
      tier3Price: 142.00,
      stockQuantity: 150,
      gstRate: 0.05,
      incentivePerUnit: 60.0,
    ),
    ProductModel(
      id: 'prod-cookie-str',
      sku: '125',
      name: 'Strawberry Puff',
      category: 'cookies',
      subCategory: 'Cream Cookies',
      unit: 'box',
      mrp: 170.00,
      unitPrice: 160.00,
      sellingPrice: 155.00,
      tier1Price: 140.00,
      tier2Price: 146.00,
      tier3Price: 151.00,
      stockQuantity: 120,
      gstRate: 0.05,
      incentivePerUnit: 65.0,
    ),
    ProductModel(
      id: 'prod-cookie-ela',
      sku: '126',
      name: 'Elaichi Cream',
      category: 'cookies',
      subCategory: 'Cream Cookies',
      unit: 'box',
      mrp: 155.00,
      unitPrice: 146.00,
      sellingPrice: 140.00,
      tier1Price: 128.00,
      tier2Price: 134.00,
      tier3Price: 138.00,
      stockQuantity: 180,
      gstRate: 0.05,
      incentivePerUnit: 55.0,
    ),
    ProductModel(
      id: 'prod-cookie-org',
      sku: '127',
      name: 'Orange Cream',
      category: 'cookies',
      subCategory: 'Cream Cookies',
      unit: 'box',
      mrp: 165.00,
      unitPrice: 154.00,
      sellingPrice: 148.00,
      tier1Price: 135.00,
      tier2Price: 141.00,
      tier3Price: 145.00,
      stockQuantity: 140,
      gstRate: 0.05,
      incentivePerUnit: 60.0,
    ),
    ProductModel(
      id: 'prod-cookie-chc',
      sku: '128',
      name: 'Choco Chip Box',
      category: 'cookies',
      subCategory: 'Choco & Butter',
      unit: 'box',
      mrp: 240.00,
      unitPrice: 230.00,
      sellingPrice: 220.00,
      tier1Price: 202.00,
      tier2Price: 210.00,
      tier3Price: 216.00,
      stockQuantity: 110,
      gstRate: 0.05,
      incentivePerUnit: 90.0,
    ),
    ProductModel(
      id: 'prod-cookie-jra',
      sku: '129',
      name: 'Butter Jeera',
      category: 'cookies',
      subCategory: 'Choco & Butter',
      unit: 'box',
      mrp: 180.00,
      unitPrice: 172.00,
      sellingPrice: 165.00,
      tier1Price: 150.00,
      tier2Price: 157.00,
      tier3Price: 162.00,
      stockQuantity: 160,
      gstRate: 0.05,
      incentivePerUnit: 70.0,
    ),
    ProductModel(
      id: 'prod-cookie-csh',
      sku: '130',
      name: 'Cashew Delight',
      category: 'cookies',
      subCategory: 'Choco & Butter',
      unit: 'box',
      mrp: 285.00,
      unitPrice: 270.00,
      sellingPrice: 260.00,
      tier1Price: 238.00,
      tier2Price: 248.00,
      tier3Price: 254.00,
      stockQuantity: 95,
      gstRate: 0.05,
      incentivePerUnit: 110.0,
    ),
    ProductModel(
      id: 'prod-cookie-osm',
      sku: '131',
      name: 'Osmania Gold',
      category: 'cookies',
      subCategory: 'Choco & Butter',
      unit: 'box',
      mrp: 190.00,
      unitPrice: 182.00,
      sellingPrice: 175.00,
      tier1Price: 160.00,
      tier2Price: 166.00,
      tier3Price: 171.00,
      stockQuantity: 130,
      gstRate: 0.05,
      incentivePerUnit: 75.0,
    ),
    ProductModel(
      id: 'prod-cookie-fdg',
      sku: '132',
      name: 'Dark Fudge',
      category: 'cookies',
      subCategory: 'Choco & Butter',
      unit: 'box',
      mrp: 265.00,
      unitPrice: 250.00,
      sellingPrice: 240.00,
      tier1Price: 220.00,
      tier2Price: 228.00,
      tier3Price: 235.00,
      stockQuantity: 85,
      gstRate: 0.05,
      incentivePerUnit: 95.0,
    ),

    // Category 2: Rice & Grains -> Basmati Rice (5) & Daily Staples (5)
    ProductModel(
      id: 'prod-rice-ryl',
      sku: '201',
      name: 'Royal Basmati 25kg',
      category: 'Rice & Grains',
      subCategory: 'Basmati Rice',
      unit: 'bag',
      mrp: 2850.00,
      unitPrice: 2680.00,
      sellingPrice: 2620.00,
      tier1Price: 2480.00,
      tier2Price: 2540.00,
      tier3Price: 2590.00,
      stockQuantity: 75,
      gstRate: 0.05,
      incentivePerUnit: 150.0,
    ),
    ProductModel(
      id: 'prod-rice-sel',
      sku: '202',
      name: 'Sella Basmati 25kg',
      category: 'Rice & Grains',
      subCategory: 'Basmati Rice',
      unit: 'bag',
      mrp: 2520.00,
      unitPrice: 2380.00,
      sellingPrice: 2320.00,
      tier1Price: 2190.00,
      tier2Price: 2250.00,
      tier3Price: 2290.00,
      stockQuantity: 90,
      gstRate: 0.05,
      incentivePerUnit: 130.0,
    ),
    ProductModel(
      id: 'prod-rice-tbr',
      sku: '203',
      name: 'Tibar Basmati 10kg',
      category: 'Rice & Grains',
      subCategory: 'Basmati Rice',
      unit: 'bag',
      mrp: 1090.00,
      unitPrice: 1020.00,
      sellingPrice: 990.00,
      tier1Price: 930.00,
      tier2Price: 955.00,
      tier3Price: 975.00,
      stockQuantity: 115,
      gstRate: 0.05,
      incentivePerUnit: 80.0,
    ),
    ProductModel(
      id: 'prod-rice-dbr',
      sku: '204',
      name: 'Dubar Basmati 10kg',
      category: 'Rice & Grains',
      subCategory: 'Basmati Rice',
      unit: 'bag',
      mrp: 980.00,
      unitPrice: 920.00,
      sellingPrice: 890.00,
      tier1Price: 840.00,
      tier2Price: 860.00,
      tier3Price: 878.00,
      stockQuantity: 125,
      gstRate: 0.05,
      incentivePerUnit: 70.0,
    ),
    ProductModel(
      id: 'prod-rice-mgr',
      sku: '205',
      name: 'Mogra Broken 25kg',
      category: 'Rice & Grains',
      subCategory: 'Basmati Rice',
      unit: 'bag',
      mrp: 1650.00,
      unitPrice: 1540.00,
      sellingPrice: 1490.00,
      tier1Price: 1400.00,
      tier2Price: 1440.00,
      tier3Price: 1470.00,
      stockQuantity: 105,
      gstRate: 0.05,
      incentivePerUnit: 95.0,
    ),
    ProductModel(
      id: 'prod-grn-pon',
      sku: '206',
      name: 'Ponni Boiled 25kg',
      category: 'Rice & Grains',
      subCategory: 'Daily Staples',
      unit: 'bag',
      mrp: 1720.00,
      unitPrice: 1620.00,
      sellingPrice: 1580.00,
      tier1Price: 1490.00,
      tier2Price: 1530.00,
      tier3Price: 1560.00,
      stockQuantity: 160,
      gstRate: 0.05,
      incentivePerUnit: 90.0,
    ),
    ProductModel(
      id: 'prod-grn-sna',
      sku: '207',
      name: 'Sona Masoori 25kg',
      category: 'Rice & Grains',
      subCategory: 'Daily Staples',
      unit: 'bag',
      mrp: 1640.00,
      unitPrice: 1530.00,
      sellingPrice: 1485.00,
      tier1Price: 1410.00,
      tier2Price: 1445.00,
      tier3Price: 1470.00,
      stockQuantity: 145,
      gstRate: 0.05,
      incentivePerUnit: 85.0,
    ),
    ProductModel(
      id: 'prod-grn-idl',
      sku: '208',
      name: 'Idli Rice 25kg',
      category: 'Rice & Grains',
      subCategory: 'Daily Staples',
      unit: 'bag',
      mrp: 1480.00,
      unitPrice: 1390.00,
      sellingPrice: 1350.00,
      tier1Price: 1275.00,
      tier2Price: 1310.00,
      tier3Price: 1335.00,
      stockQuantity: 135,
      gstRate: 0.05,
      incentivePerUnit: 80.0,
    ),
    ProductModel(
      id: 'prod-grn-tur',
      sku: '209',
      name: 'Toor Dal 10kg',
      category: 'Rice & Grains',
      subCategory: 'Daily Staples',
      unit: 'bag',
      mrp: 1580.00,
      unitPrice: 1490.00,
      sellingPrice: 1450.00,
      tier1Price: 1370.00,
      tier2Price: 1405.00,
      tier3Price: 1435.00,
      stockQuantity: 100,
      gstRate: 0.05,
      incentivePerUnit: 95.0,
    ),
    ProductModel(
      id: 'prod-grn-urd',
      sku: '210',
      name: 'Urad Dal 10kg',
      category: 'Rice & Grains',
      subCategory: 'Daily Staples',
      unit: 'bag',
      mrp: 1420.00,
      unitPrice: 1340.00,
      sellingPrice: 1300.00,
      tier1Price: 1230.00,
      tier2Price: 1265.00,
      tier3Price: 1285.00,
      stockQuantity: 92,
      gstRate: 0.05,
      incentivePerUnit: 85.0,
    ),

    // Category 3: Oils & Ghee -> Cooking Oils (5) & Ghee & Butter (5)
    ProductModel(
      id: 'prod-oil-gnt',
      sku: '301',
      name: 'Groundnut Oil 15L',
      category: 'Oils & Ghee',
      subCategory: 'Cooking Oils',
      unit: 'tin',
      mrp: 2950.00,
      unitPrice: 2800.00,
      sellingPrice: 2740.00,
      tier1Price: 2610.00,
      tier2Price: 2670.00,
      tier3Price: 2710.00,
      stockQuantity: 65,
      gstRate: 0.05,
      incentivePerUnit: 160.0,
    ),
    ProductModel(
      id: 'prod-oil-sun',
      sku: '302',
      name: 'Sunflower Oil 15L',
      category: 'Oils & Ghee',
      subCategory: 'Cooking Oils',
      unit: 'tin',
      mrp: 2290.00,
      unitPrice: 2150.00,
      sellingPrice: 2100.00,
      tier1Price: 1990.00,
      tier2Price: 2040.00,
      tier3Price: 2080.00,
      stockQuantity: 85,
      gstRate: 0.05,
      incentivePerUnit: 120.0,
    ),
    ProductModel(
      id: 'prod-oil-ses',
      sku: '303',
      name: 'Gingelly Oil 5L',
      category: 'Oils & Ghee',
      subCategory: 'Cooking Oils',
      unit: 'can',
      mrp: 1560.00,
      unitPrice: 1470.00,
      sellingPrice: 1430.00,
      tier1Price: 1350.00,
      tier2Price: 1385.00,
      tier3Price: 1410.00,
      stockQuantity: 70,
      gstRate: 0.05,
      incentivePerUnit: 95.0,
    ),
    ProductModel(
      id: 'prod-oil-coc',
      sku: '304',
      name: 'Coconut Oil 5L',
      category: 'Oils & Ghee',
      subCategory: 'Cooking Oils',
      unit: 'can',
      mrp: 1380.00,
      unitPrice: 1290.00,
      sellingPrice: 1255.00,
      tier1Price: 1185.00,
      tier2Price: 1215.00,
      tier3Price: 1240.00,
      stockQuantity: 80,
      gstRate: 0.05,
      incentivePerUnit: 85.0,
    ),
    ProductModel(
      id: 'prod-oil-mst',
      sku: '305',
      name: 'Mustard Oil 15L',
      category: 'Oils & Ghee',
      subCategory: 'Cooking Oils',
      unit: 'tin',
      mrp: 2450.00,
      unitPrice: 2320.00,
      sellingPrice: 2260.00,
      tier1Price: 2140.00,
      tier2Price: 2195.00,
      tier3Price: 2235.00,
      stockQuantity: 55,
      gstRate: 0.05,
      incentivePerUnit: 130.0,
    ),
    ProductModel(
      id: 'prod-ghe-cow',
      sku: '306',
      name: 'Pure Cow Ghee 5L',
      category: 'Oils & Ghee',
      subCategory: 'Ghee & Butter',
      unit: 'tin',
      mrp: 3250.00,
      unitPrice: 3080.00,
      sellingPrice: 3010.00,
      tier1Price: 2860.00,
      tier2Price: 2930.00,
      tier3Price: 2980.00,
      stockQuantity: 45,
      gstRate: 0.12,
      incentivePerUnit: 180.0,
    ),
    ProductModel(
      id: 'prod-ghe-bil',
      sku: '307',
      name: 'Bilona Ghee 5L',
      category: 'Oils & Ghee',
      subCategory: 'Ghee & Butter',
      unit: 'tin',
      mrp: 3480.00,
      unitPrice: 3290.00,
      sellingPrice: 3210.00,
      tier1Price: 3050.00,
      tier2Price: 3120.00,
      tier3Price: 3180.00,
      stockQuantity: 38,
      gstRate: 0.12,
      incentivePerUnit: 195.0,
    ),
    ProductModel(
      id: 'prod-ghe-van',
      sku: '308',
      name: 'Bakery Vanaspati 15kg',
      category: 'Oils & Ghee',
      subCategory: 'Ghee & Butter',
      unit: 'tin',
      mrp: 2120.00,
      unitPrice: 1990.00,
      sellingPrice: 1940.00,
      tier1Price: 1840.00,
      tier2Price: 1885.00,
      tier3Price: 1920.00,
      stockQuantity: 60,
      gstRate: 0.05,
      incentivePerUnit: 110.0,
    ),
    ProductModel(
      id: 'prod-ghe-btr',
      sku: '309',
      name: 'Table Butter 5kg',
      category: 'Oils & Ghee',
      subCategory: 'Ghee & Butter',
      unit: 'box',
      mrp: 2680.00,
      unitPrice: 2540.00,
      sellingPrice: 2480.00,
      tier1Price: 2350.00,
      tier2Price: 2410.00,
      tier3Price: 2450.00,
      stockQuantity: 50,
      gstRate: 0.12,
      incentivePerUnit: 140.0,
    ),
    ProductModel(
      id: 'prod-ghe-jar',
      sku: '310',
      name: 'Ghee Jar Pack 1L',
      category: 'Oils & Ghee',
      subCategory: 'Ghee & Butter',
      unit: 'jar',
      mrp: 680.00,
      unitPrice: 640.00,
      sellingPrice: 620.00,
      tier1Price: 585.00,
      tier2Price: 600.00,
      tier3Price: 612.00,
      stockQuantity: 130,
      gstRate: 0.12,
      incentivePerUnit: 45.0,
    ),

    // Category 4: Spices & Masala -> Whole Spices (5) & Blended Powders (5)
    ProductModel(
      id: 'prod-spc-chl',
      sku: '401',
      name: 'Guntur Chilli 5kg',
      category: 'Spices & Masala',
      subCategory: 'Whole Spices',
      unit: 'pack',
      mrp: 1360.00,
      unitPrice: 1280.00,
      sellingPrice: 1245.00,
      tier1Price: 1175.00,
      tier2Price: 1205.00,
      tier3Price: 1230.00,
      stockQuantity: 95,
      gstRate: 0.05,
      incentivePerUnit: 75.0,
    ),
    ProductModel(
      id: 'prod-spc-cor',
      sku: '402',
      name: 'Coriander Seeds 5kg',
      category: 'Spices & Masala',
      subCategory: 'Whole Spices',
      unit: 'pack',
      mrp: 890.00,
      unitPrice: 830.00,
      sellingPrice: 805.00,
      tier1Price: 760.00,
      tier2Price: 780.00,
      tier3Price: 795.00,
      stockQuantity: 120,
      gstRate: 0.05,
      incentivePerUnit: 55.0,
    ),
    ProductModel(
      id: 'prod-spc-jra',
      sku: '403',
      name: 'Cumin Jeera 5kg',
      category: 'Spices & Masala',
      subCategory: 'Whole Spices',
      unit: 'pack',
      mrp: 1920.00,
      unitPrice: 1810.00,
      sellingPrice: 1765.00,
      tier1Price: 1670.00,
      tier2Price: 1715.00,
      tier3Price: 1745.00,
      stockQuantity: 70,
      gstRate: 0.05,
      incentivePerUnit: 105.0,
    ),
    ProductModel(
      id: 'prod-spc-pep',
      sku: '404',
      name: 'Black Pepper 2kg',
      category: 'Spices & Masala',
      subCategory: 'Whole Spices',
      unit: 'pack',
      mrp: 1580.00,
      unitPrice: 1495.00,
      sellingPrice: 1455.00,
      tier1Price: 1380.00,
      tier2Price: 1415.00,
      tier3Price: 1440.00,
      stockQuantity: 85,
      gstRate: 0.05,
      incentivePerUnit: 90.0,
    ),
    ProductModel(
      id: 'prod-spc-crd',
      sku: '405',
      name: 'Green Cardamom 1kg',
      category: 'Spices & Masala',
      subCategory: 'Whole Spices',
      unit: 'pack',
      mrp: 2490.00,
      unitPrice: 2350.00,
      sellingPrice: 2290.00,
      tier1Price: 2170.00,
      tier2Price: 2225.00,
      tier3Price: 2265.00,
      stockQuantity: 40,
      gstRate: 0.05,
      incentivePerUnit: 145.0,
    ),
    ProductModel(
      id: 'prod-mas-tur',
      sku: '406',
      name: 'Turmeric Powder 5kg',
      category: 'Spices & Masala',
      subCategory: 'Blended Powders',
      unit: 'pack',
      mrp: 980.00,
      unitPrice: 920.00,
      sellingPrice: 895.00,
      tier1Price: 845.00,
      tier2Price: 870.00,
      tier3Price: 885.00,
      stockQuantity: 110,
      gstRate: 0.05,
      incentivePerUnit: 60.0,
    ),
    ProductModel(
      id: 'prod-mas-smb',
      sku: '407',
      name: 'Sambar Masala 5kg',
      category: 'Spices & Masala',
      subCategory: 'Blended Powders',
      unit: 'pack',
      mrp: 1180.00,
      unitPrice: 1110.00,
      sellingPrice: 1080.00,
      tier1Price: 1020.00,
      tier2Price: 1045.00,
      tier3Price: 1065.00,
      stockQuantity: 105,
      gstRate: 0.05,
      incentivePerUnit: 70.0,
    ),
    ProductModel(
      id: 'prod-mas-grm',
      sku: '408',
      name: 'Garam Masala 2kg',
      category: 'Spices & Masala',
      subCategory: 'Blended Powders',
      unit: 'pack',
      mrp: 760.00,
      unitPrice: 710.00,
      sellingPrice: 690.00,
      tier1Price: 650.00,
      tier2Price: 670.00,
      tier3Price: 682.00,
      stockQuantity: 125,
      gstRate: 0.05,
      incentivePerUnit: 50.0,
    ),
    ProductModel(
      id: 'prod-mas-bry',
      sku: '409',
      name: 'Biryani Masala 2kg',
      category: 'Spices & Masala',
      subCategory: 'Blended Powders',
      unit: 'pack',
      mrp: 820.00,
      unitPrice: 770.00,
      sellingPrice: 745.00,
      tier1Price: 705.00,
      tier2Price: 725.00,
      tier3Price: 738.00,
      stockQuantity: 100,
      gstRate: 0.05,
      incentivePerUnit: 55.0,
    ),
    ProductModel(
      id: 'prod-mas-ksh',
      sku: '410',
      name: 'Kashmiri Mirch 5kg',
      category: 'Spices & Masala',
      subCategory: 'Blended Powders',
      unit: 'pack',
      mrp: 1620.00,
      unitPrice: 1520.00,
      sellingPrice: 1480.00,
      tier1Price: 1395.00,
      tier2Price: 1435.00,
      tier3Price: 1465.00,
      stockQuantity: 75,
      gstRate: 0.05,
      incentivePerUnit: 95.0,
    ),

    // Category 5: Beverages -> Tea & Coffee (5) & Juices & Drinks (5)
    ProductModel(
      id: 'prod-tea-ctc',
      sku: '501',
      name: 'Assam CTC Tea 5kg',
      category: 'Beverages',
      subCategory: 'Tea & Coffee',
      unit: 'bag',
      mrp: 1580.00,
      unitPrice: 1480.00,
      sellingPrice: 1440.00,
      tier1Price: 1360.00,
      tier2Price: 1395.00,
      tier3Price: 1425.00,
      stockQuantity: 90,
      gstRate: 0.05,
      incentivePerUnit: 90.0,
    ),
    ProductModel(
      id: 'prod-tea-dst',
      sku: '502',
      name: 'Hotel Dust Tea 5kg',
      category: 'Beverages',
      subCategory: 'Tea & Coffee',
      unit: 'bag',
      mrp: 1390.00,
      unitPrice: 1310.00,
      sellingPrice: 1275.00,
      tier1Price: 1205.00,
      tier2Price: 1240.00,
      tier3Price: 1260.00,
      stockQuantity: 110,
      gstRate: 0.05,
      incentivePerUnit: 80.0,
    ),
    ProductModel(
      id: 'prod-cof-flt',
      sku: '503',
      name: 'Filter Coffee 2kg',
      category: 'Beverages',
      subCategory: 'Tea & Coffee',
      unit: 'pack',
      mrp: 1120.00,
      unitPrice: 1050.00,
      sellingPrice: 1020.00,
      tier1Price: 965.00,
      tier2Price: 990.00,
      tier3Price: 1010.00,
      stockQuantity: 85,
      gstRate: 0.05,
      incentivePerUnit: 75.0,
    ),
    ProductModel(
      id: 'prod-cof-ins',
      sku: '504',
      name: 'Instant Coffee 2kg',
      category: 'Beverages',
      subCategory: 'Tea & Coffee',
      unit: 'pack',
      mrp: 1460.00,
      unitPrice: 1370.00,
      sellingPrice: 1335.00,
      tier1Price: 1260.00,
      tier2Price: 1295.00,
      tier3Price: 1320.00,
      stockQuantity: 70,
      gstRate: 0.18,
      incentivePerUnit: 95.0,
    ),
    ProductModel(
      id: 'prod-tea-pmx',
      sku: '505',
      name: 'Masala Chai Mix 2kg',
      category: 'Beverages',
      subCategory: 'Tea & Coffee',
      unit: 'pack',
      mrp: 790.00,
      unitPrice: 740.00,
      sellingPrice: 715.00,
      tier1Price: 675.00,
      tier2Price: 695.00,
      tier3Price: 708.00,
      stockQuantity: 95,
      gstRate: 0.18,
      incentivePerUnit: 55.0,
    ),
    ProductModel(
      id: 'prod-drk-mng',
      sku: '506',
      name: 'Mango Nectar Case',
      category: 'Beverages',
      subCategory: 'Juices & Drinks',
      unit: 'case',
      mrp: 660.00,
      unitPrice: 620.00,
      sellingPrice: 600.00,
      tier1Price: 565.00,
      tier2Price: 582.00,
      tier3Price: 594.00,
      stockQuantity: 140,
      gstRate: 0.12,
      incentivePerUnit: 45.0,
    ),
    ProductModel(
      id: 'prod-drk-mxf',
      sku: '507',
      name: 'Mixed Fruit Case',
      category: 'Beverages',
      subCategory: 'Juices & Drinks',
      unit: 'case',
      mrp: 680.00,
      unitPrice: 640.00,
      sellingPrice: 620.00,
      tier1Price: 585.00,
      tier2Price: 602.00,
      tier3Price: 614.00,
      stockQuantity: 130,
      gstRate: 0.12,
      incentivePerUnit: 45.0,
    ),
    ProductModel(
      id: 'prod-drk-lmn',
      sku: '508',
      name: 'Lemon Fizz Case',
      category: 'Beverages',
      subCategory: 'Juices & Drinks',
      unit: 'case',
      mrp: 540.00,
      unitPrice: 505.00,
      sellingPrice: 490.00,
      tier1Price: 460.00,
      tier2Price: 475.00,
      tier3Price: 484.00,
      stockQuantity: 165,
      gstRate: 0.12,
      incentivePerUnit: 35.0,
    ),
    ProductModel(
      id: 'prod-drk-apl',
      sku: '509',
      name: 'Apple Fizz Case',
      category: 'Beverages',
      subCategory: 'Juices & Drinks',
      unit: 'case',
      mrp: 720.00,
      unitPrice: 675.00,
      sellingPrice: 655.00,
      tier1Price: 615.00,
      tier2Price: 635.00,
      tier3Price: 648.00,
      stockQuantity: 115,
      gstRate: 0.12,
      incentivePerUnit: 50.0,
    ),
    ProductModel(
      id: 'prod-drk-bdm',
      sku: '510',
      name: 'Badam Milk Case',
      category: 'Beverages',
      subCategory: 'Juices & Drinks',
      unit: 'case',
      mrp: 860.00,
      unitPrice: 810.00,
      sellingPrice: 785.00,
      tier1Price: 740.00,
      tier2Price: 762.00,
      tier3Price: 778.00,
      stockQuantity: 98,
      gstRate: 0.12,
      incentivePerUnit: 60.0,
    ),
  ];

  final List<CustomerModel> _customers = [];
  final List<OrderModel> _orders = [];
  final List<InvoiceModel> _invoices = [];
  final List<PaymentModel> _payments = [];
  final List<AppNotificationModel> _notifications = [];
  final Set<String> _readOverdueInvoiceIds = {};
  final List<GstTreatmentOption> _gstTreatments = [
    const GstTreatmentOption(
      title: 'Registered Business - Regular',
      subtitle: 'Business that is registered under GST',
    ),
    const GstTreatmentOption(
      title: 'Unregistered Business',
      subtitle: 'Business that has not been registered under GST',
    ),
    const GstTreatmentOption(
      title: 'Registered Business - Composition',
      subtitle: 'Business registered under the GST Composition Scheme',
    ),
    const GstTreatmentOption(
      title: 'Consumer',
      subtitle: 'Regular customer who is not registered under GST',
    ),
  ];
  bool _autoGenerateCustomerNumber = true;
  String _customerNumberPrefix = 'CUS-';
  AppSettingsModel _settings = const AppSettingsModel();
  StagedOrderModel? _currentOrder;

  int _customerSequence = 9;
  int _orderSequence = 2;
  int _invoiceSequence = 2;
  int _paymentSequence = 5001;

  static const List<String> defaultBeats = [
    'TARAMANI -1',
    'VELACHERY -1',
    'KANCHIPURAM',
    'VELLORE',
    'CHENGALPATTU',
  ];

  void _seedInitialCatalogAndCustomers(DateTime today) {
    final primaryCustomer = CustomerModel(
      id: 'cust-1',
      customerCode: 'CUS-00001',
      shopName: 'Sri Murugan Stores',
      contactName: 'Karthik Subramanian',
      phone: '+91 9000000001',
      city: 'Chennai',
      address: 'Taramani',
      beat: 'TARAMANI -1',
      tier: CustomerTier.tier1,
      gstin: '33AABCS1429B1Z5',
      creditLimit: 100000,
      createdAt: today.subtract(const Duration(days: 14)),
    );

    final secondCustomer = CustomerModel(
      id: 'cust-2',
      customerCode: 'CUS-00002',
      shopName: 'Sri Lakshmi Super Market',
      contactName: 'Sundar Rajan',
      phone: '+91 98401 22310',
      city: 'Chennai',
      address: '15 Velachery Main Road',
      beat: 'VELACHERY -1',
      tier: CustomerTier.tier1,
      gstin: '33AABCL5521H1Z2',
      creditLimit: 120000,
      createdAt: today.subtract(const Duration(days: 12)),
    );

    _customers.addAll([
      primaryCustomer,
      secondCustomer,
      CustomerModel(
        id: 'cust-3',
        customerCode: 'CUS-00003',
        shopName: 'Annapurna Wholesale Mart',
        contactName: 'Ramesh Babu',
        phone: '+91 94440 88219',
        city: 'Chennai',
        address: '88 Bypass Road, Velachery',
        beat: 'VELACHERY -1',
        tier: CustomerTier.tier2,
        gstin: '33AAACA7821K1Z1',
        creditLimit: 150000,
        createdAt: today.subtract(const Duration(days: 9)),
      ),
      CustomerModel(
        id: 'cust-4',
        customerCode: 'CUS-00004',
        shopName: 'Velachery Food Bazar',
        contactName: 'Prakash Raj',
        phone: '+91 98409 77812',
        city: 'Chennai',
        address: '12 Vijayanagar Bus Stand',
        beat: 'VELACHERY -1',
        tier: CustomerTier.tier3,
        isAssigned: false,
        creditLimit: 60000,
        createdAt: today.subtract(const Duration(days: 7)),
      ),
      CustomerModel(
        id: 'cust-5',
        customerCode: 'CUS-00005',
        shopName: 'Kanchipuram Wholesale Mart',
        contactName: 'Senthil Nathan',
        phone: '+91 94432 51092',
        city: 'Kanchipuram',
        address: '18 Gandhi Salai, Near Market',
        beat: 'KANCHIPURAM',
        tier: CustomerTier.tier2,
        isAssigned: true,
        creditLimit: 110000,
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      CustomerModel(
        id: 'cust-6',
        customerCode: 'CUS-00006',
        shopName: 'Balaji Provision Store',
        contactName: 'Vignesh Kumar',
        phone: '+91 97901 66402',
        city: 'Kanchipuram',
        address: '92 Nellukara Street',
        beat: 'KANCHIPURAM',
        tier: CustomerTier.tier3,
        isAssigned: false,
        creditLimit: 50000,
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      CustomerModel(
        id: 'cust-7',
        customerCode: 'CUS-00007',
        shopName: 'Royal Spice Traders',
        contactName: 'Imran Khan',
        phone: '+91 97890 34118',
        city: 'Vellore',
        address: '7 Long Bazaar Street',
        beat: 'VELLORE',
        tier: CustomerTier.tier2,
        isAssigned: false,
        creditLimit: 75000,
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      CustomerModel(
        id: 'cust-8',
        customerCode: 'CUS-00008',
        shopName: 'Green Valley Foods',
        contactName: 'Meenakshi Sundaram',
        phone: '+91 99401 66712',
        city: 'Chengalpattu',
        address: '104 GST Main Road',
        beat: 'CHENGALPATTU',
        tier: CustomerTier.tier3,
        isAssigned: false,
        creditLimit: 80000,
        createdAt: today.subtract(const Duration(days: 2)),
      ),
    ]);

    _orders.add(
      OrderModel(
        id: 'ord-seed-1',
        orderNumber: 'ORD-00001',
        customer: primaryCustomer,
        items: [
          OrderItemModel(
            product: _products[0],
            quantity: 2,
            unitRate: 70.00,
          ),
        ],
        status: OrderStatus.outForDelivery,
        createdAt: DateTime(2026, 11, 2, 10, 30),
      ),
    );

    const seedCookie1 = ProductModel(
      id: 'seed-choc-biscuit',
      sku: '101',
      name: 'Chocolate Cream Biscuit 100g',
      category: 'Biscuits',
      unit: 'Pcs',
      mrp: 30.00,
      unitPrice: 28.00,
      tier1Price: 28.00,
      tier2Price: 28.00,
      tier3Price: 28.00,
      gstRate: 0.18,
    );
    const seedCookie2 = ProductModel(
      id: 'seed-van-biscuit',
      sku: '102',
      name: 'Vanilla Cream Biscuit 150g',
      category: 'Biscuits',
      unit: 'Pcs',
      mrp: 35.00,
      unitPrice: 30.00,
      tier1Price: 30.00,
      tier2Price: 30.00,
      tier3Price: 30.00,
      gstRate: 0.18,
    );
    const seedCookie3 = ProductModel(
      id: 'seed-choco-chip',
      sku: '103',
      name: 'Choco Chip Cookies 150g',
      category: 'Cookies',
      unit: 'Pcs',
      mrp: 60.00,
      unitPrice: 50.00,
      tier1Price: 50.00,
      tier2Price: 50.00,
      tier3Price: 50.00,
      gstRate: 0.18,
    );

    _invoices.add(
      InvoiceModel(
        id: 'inv-seed-1',
        invoiceNumber: 'INV-00001',
        orderNumber: 'ORD-00001',
        customer: secondCustomer,
        amount: 576.00,
        issuedAt: DateTime(2026, 11, 23, 10, 39),
        orderId: 'ord-seed-inv1',
        statusLabel: 'SENT',
        sentBy: 'Admin',
        roundingAdjustment: 0.16,
        items: const [
          OrderItemModel(product: seedCookie1, quantity: 1, unitRate: 28.00),
          OrderItemModel(product: seedCookie2, quantity: 12, unitRate: 30.00),
          OrderItemModel(product: seedCookie3, quantity: 2, unitRate: 50.00),
        ],
      ),
    );

    _payments.add(
      PaymentModel(
        id: 'pay-seed-1',
        receiptNumber: 'RCP-5000',
        customer: secondCustomer,
        amount: 100.00,
        mode: PaymentMode.cash,
        collectedAt: DateTime(2026, 11, 23, 16, 0),
        orderId: 'ord-seed-1',
        invoiceId: 'inv-seed-1',
        depositTo: 'CASH PAYMENT',
      ),
    );

    _notifications.add(
      AppNotificationModel(
        id: 'notif-1',
        title: 'November Wholesale Price List Updated',
        message:
            'Giant Merchants Food Products festive rates for Basmati Rice & Cold-Pressed Oils are now active.',
        createdAt: _clock(),
      ),
    );
  }

  DateTime get now => _clock();

  /// Monday 00:00 of the week containing [date].
  DateTime startOfWeek(DateTime date) {
    final d = AppFormatters.dateOnly(date);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  /// Date range for Monday–Sunday week at [weekOffset] (`0` = this week, `-1` = last week).
  DateTimeRange weekRangeForOffset(int weekOffset) {
    final baseMonday = startOfWeek(_clock()).add(Duration(days: weekOffset * 7));
    return DateTimeRange(
      start: baseMonday,
      end: baseMonday.add(const Duration(days: 6)),
    );
  }

  /// Date range for calendar month at [monthOffset] (`0` = this month, `-1` = last month).
  DateTimeRange monthRangeForOffset(int monthOffset) {
    final ref = _clock();
    final firstOfMonth = DateTime(ref.year, ref.month + monthOffset, 1);
    final lastOfMonth = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0);
    return DateTimeRange(start: firstOfMonth, end: lastOfMonth);
  }

  /// Calculates the active employee's earned incentives from invoiced (`OrderStatus.invoice`)
  /// orders within [range] (using linked invoice issue date when present).
  SalespersonIncentiveSummary currentEmployeeIncentiveInRange(
    DateTimeRange range,
  ) {
    final productQty = <String, int>{};
    final productEarned = <String, double>{};
    final productMap = <String, ProductModel>{};

    int orderCount = 0;
    int unitCount = 0;
    double totalEarned = 0.0;

    for (final order in _orders) {
      if (order.status != OrderStatus.invoice) continue;
      final inv = invoiceByOrderId(order.id);
      final creditedAt = inv?.issuedAt ?? order.createdAt;
      if (!AppFormatters.isWithinRange(creditedAt, range)) continue;

      orderCount++;
      for (final item in order.items) {
        final qty = item.quantity;
        final earned = qty * item.product.incentivePerUnit;
        unitCount += qty;
        totalEarned += earned;
        productMap[item.product.id] = item.product;
        productQty[item.product.id] = (productQty[item.product.id] ?? 0) + qty;
        productEarned[item.product.id] =
            (productEarned[item.product.id] ?? 0.0) + earned;
      }
    }

    final breakdowns = productMap.values.map((prod) {
      return IncentiveProductBreakdown(
        product: prod,
        quantitySold: productQty[prod.id] ?? 0,
        earnedAmount: productEarned[prod.id] ?? 0.0,
      );
    }).toList()
      ..sort((a, b) => b.earnedAmount.compareTo(a.earnedAmount));

    return SalespersonIncentiveSummary(
      id: _currentEmployee.id,
      name: _currentEmployee.name,
      earnedAmount: totalEarned,
      orderCount: orderCount,
      unitCount: unitCount,
      isCurrentUser: true,
      productBreakdowns: List.unmodifiable(breakdowns),
    );
  }

  /// Ranked salesperson leaderboard for [range] (e-invoiced orders, Mon–Sun weeks).
  /// Includes active employee's live invoiced orders and peer salesperson activity in the current week/month.
  List<SalespersonIncentiveSummary> incentiveLeaderboardForRange(
    DateTimeRange range,
  ) {
    final mine = currentEmployeeIncentiveInRange(range);
    final entries = <SalespersonIncentiveSummary>[mine];

    // Peer salesperson e-invoiced orders active on today's date (current week/month only)
    final today = AppFormatters.dateOnly(_clock());
    if (AppFormatters.isWithinRange(today, range)) {
      entries.add(
        const SalespersonIncentiveSummary(
          id: 'emp-siva',
          name: 'Siva',
          earnedAmount: 2600.0,
          orderCount: 2,
          unitCount: 16,
          isCurrentUser: false,
        ),
      );
    }

    // If neither the current employee nor peers earned anything in this period, return empty list
    final hasAny = entries.any((e) => e.earnedAmount > 0.01);
    if (!hasAny) return const [];

    entries.sort((a, b) {
      final cmp = b.earnedAmount.compareTo(a.earnedAmount);
      if (cmp != 0) return cmp;
      return b.unitCount.compareTo(a.unitCount);
    });
    return List.unmodifiable(entries);
  }
  DateTimeRange get selectedRange => _selectedRange;
  bool get isAuthenticated => _isAuthenticated;
  EmployeeModel get currentEmployee => _currentEmployee;
  List<ProductModel> get products => List.unmodifiable(_products);
  List<CustomerModel> get customers => List.unmodifiable(_customers);
  bool get autoGenerateCustomerNumber => _autoGenerateCustomerNumber;
  String get customerNumberPrefix => _customerNumberPrefix;
  String previewNextCustomerNumber([String? prefix]) {
    final resolvedPrefix =
        (prefix == null || prefix.trim().isEmpty) ? _customerNumberPrefix : prefix.trim();
    return '$resolvedPrefix${_customerSequence.toString().padLeft(5, '0')}';
  }

  String get nextCustomerNumber => previewNextCustomerNumber();

  List<GstTreatmentOption> get gstTreatments =>
      List.unmodifiable(_gstTreatments);

  void addGstTreatment(
    String name, {
    String subtitle = 'Custom GST treatment',
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final exists = _gstTreatments.any(
      (opt) => opt.title.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return;
    _gstTreatments.add(
      GstTreatmentOption(title: trimmed, subtitle: subtitle),
    );
    notifyListeners();
  }

  void updateCustomerNumberPreferences({
    required bool autoGenerate,
    required String prefix,
  }) {
    _autoGenerateCustomerNumber = autoGenerate;
    final cleaned = prefix.trim();
    if (cleaned.isNotEmpty) {
      _customerNumberPrefix = cleaned;
    }
    notifyListeners();
  }

  List<String> get beats {
    final ordered = <String>[...defaultBeats];
    for (final c in _customers) {
      if (c.beat.isNotEmpty && !ordered.contains(c.beat)) {
        ordered.add(c.beat);
      }
    }
    return List.unmodifiable(ordered);
  }

  List<CustomerModel> customersInBeat(String beat) =>
      _customers.where((c) => c.beat == beat).toList();
  List<OrderModel> get orders => List.unmodifiable(_orders);
  StagedOrderModel? get currentOrder => _currentOrder;
  List<InvoiceModel> get invoices => List.unmodifiable(_invoices);
  List<PaymentModel> get payments => List.unmodifiable(_payments);
  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  AppSettingsModel get settings => _settings;

  List<OrderModel> ordersForCustomer(String customerId) =>
      _orders.where((o) => o.customer.id == customerId).toList(growable: false);

  List<InvoiceModel> invoicesForCustomer(String customerId) => _invoices
      .where((i) => i.customer.id == customerId)
      .toList(growable: false);

  List<PaymentModel> paymentsForInvoice(String invoiceId) => _payments
      .where((p) => p.invoiceId == invoiceId)
      .toList(growable: false);

  double paidAmountForInvoice(String invoiceId) {
    return _payments
        .where((p) => p.invoiceId == invoiceId)
        .fold<double>(0.0, (sum, p) => sum + p.effectiveAppliedAmount);
  }

  double outstandingForInvoice(InvoiceModel invoice) {
    final diff = invoice.amount - paidAmountForInvoice(invoice.id);
    return diff > 0.01 ? diff : 0.0;
  }

  int pendingInvoiceCountForCustomer(String customerId) {
    return invoicesForCustomer(customerId)
        .where((inv) => outstandingForInvoice(inv) > 0.01)
        .length;
  }

  int get pendingInvoicesCount =>
      _invoices.where((inv) => outstandingForInvoice(inv) > 0.01).length;

  /// Effective due date for [invoice].
  DateTime dueDateForInvoice(InvoiceModel invoice) => invoice.effectiveDueDate;

  /// Number of days [invoice] is overdue relative to [_clock()], or `0` if not overdue or settled.
  int overdueDaysForInvoice(InvoiceModel invoice) {
    if (outstandingForInvoice(invoice) <= 0.01) return 0;
    final todayDate = AppFormatters.dateOnly(_clock());
    final dueDateOnly = AppFormatters.dateOnly(dueDateForInvoice(invoice));
    final diff = todayDate.difference(dueDateOnly).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Unpaid or partially paid invoices past their due date, sorted most overdue first.
  List<InvoiceModel> get overdueInvoices {
    final list = _invoices
        .where((inv) =>
            outstandingForInvoice(inv) > 0.01 &&
            overdueDaysForInvoice(inv) > 0)
        .toList();
    list.sort(
      (a, b) =>
          overdueDaysForInvoice(b).compareTo(overdueDaysForInvoice(a)),
    );
    return List.unmodifiable(list);
  }

  /// Sum of remaining balances across all [overdueInvoices].
  double get totalOverdueAmount => overdueInvoices.fold<double>(
        0.0,
        (sum, inv) => sum + outstandingForInvoice(inv),
      );

  bool isOverdueInvoiceUnread(String invoiceId) =>
      !_readOverdueInvoiceIds.contains(invoiceId);

  int get unreadOverdueInvoicesCount =>
      overdueInvoices.where((inv) => isOverdueInvoiceUnread(inv.id)).length;

  double invoiceOutstandingForCustomer(String customerId) {
    return invoicesForCustomer(customerId).fold<double>(
      0.0,
      (sum, inv) => sum + outstandingForInvoice(inv),
    );
  }

  double availableCreditForCustomer(String customerId) {
    if (_settings.enableMaxOutstandingBalance &&
        _settings.maxOutstandingBalance != null &&
        _settings.maxOutstandingBalance! > 0) {
      return math.max(
        0.0,
        _settings.maxOutstandingBalance! -
            invoiceOutstandingForCustomer(customerId),
      );
    }
    return 0.0;
  }

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  bool get isSelectedRangeToday {
    final today = AppFormatters.dateOnly(_clock());
    return AppFormatters.isSameDay(_selectedRange.start, today) &&
        AppFormatters.isSameDay(_selectedRange.end, today);
  }

  /// Computes KPI totals and day-by-day summary strictly for `selectedRange`.
  DashboardMetrics get metrics {
    final placedInRange = _orders
        .where(
          (o) =>
              o.status.isPlaced &&
              AppFormatters.isWithinRange(o.createdAt, _selectedRange),
        )
        .toList();

    final draftsInRange = _orders
        .where(
          (o) =>
              o.status == OrderStatus.draft &&
              AppFormatters.isWithinRange(o.createdAt, _selectedRange),
        )
        .toList();

    final paymentsInRange = _payments
        .where((p) => AppFormatters.isWithinRange(p.collectedAt, _selectedRange))
        .toList();

    final placedOrderAmount = placedInRange.fold<double>(
      0.0,
      (sum, o) => sum + o.totalAmount,
    );
    final collectedAmount = paymentsInRange.fold<double>(
      0.0,
      (sum, p) => sum + p.amount,
    );

    final Map<DateTime, List<OrderModel>> ordersByDay = {};
    for (final order in placedInRange) {
      final day = AppFormatters.dateOnly(order.createdAt);
      ordersByDay.putIfAbsent(day, () => []).add(order);
    }

    final Map<DateTime, List<PaymentModel>> paymentsByDay = {};
    for (final payment in paymentsInRange) {
      final day = AppFormatters.dateOnly(payment.collectedAt);
      paymentsByDay.putIfAbsent(day, () => []).add(payment);
    }

    final allDays = <DateTime>{...ordersByDay.keys, ...paymentsByDay.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    final summaries = allDays
        .map(
          (day) => DailyActivitySummary(
            date: day,
            placedOrders: ordersByDay[day] ?? const [],
            payments: paymentsByDay[day] ?? const [],
          ),
        )
        .toList();

    return DashboardMetrics(
      placedOrderAmount: placedOrderAmount,
      placedOrderCount: placedInRange.length,
      collectedAmount: collectedAmount,
      collectedCount: paymentsInRange.length,
      draftOrderCount: draftsInRange.length,
      dailySummaries: summaries,
    );
  }

  double outstandingBalanceForCustomer(String customerId) {
    final totalBilled = _orders
        .where((o) => o.customer.id == customerId && o.status.isPlaced)
        .fold<double>(0.0, (sum, o) => sum + o.totalAmount);
    final totalPaid = _payments
        .where((p) => p.customer.id == customerId)
        .fold<double>(0.0, (sum, p) => sum + p.amount);
    final diff = totalBilled - totalPaid;
    return diff > 0 ? diff : 0.0;
  }

  int orderCountForCustomer(String customerId) {
    return _orders
        .where((o) => o.customer.id == customerId && o.status.isPlaced)
        .length;
  }

  void updateDateRange(DateTimeRange range) {
    _selectedRange = DateTimeRange(
      start: AppFormatters.dateOnly(range.start),
      end: AppFormatters.dateOnly(range.end),
    );
    notifyListeners();
  }

  void resetDateRangeToToday() {
    final today = AppFormatters.dateOnly(_clock());
    _selectedRange = DateTimeRange(start: today, end: today);
    notifyListeners();
  }

  CustomerModel addCustomer({
    required String shopName,
    String? customerCode,
    String contactName = '',
    required String phone,
    String workPhone = '',
    String city = '',
    String state = '',
    String address = '',
    String pinCode = '',
    String beat = 'TARAMANI -1',
    CustomerTier tier = CustomerTier.tier1,
    bool hasTier = true,
    bool isAssigned = true,
    String customerType = 'Business',
    String salutation = '',
    String firstName = '',
    String lastName = '',
    String companyName = '',
    String gstTreatment = 'Unregistered Business',
    String gstin = '',
    String businessLegalName = '',
    String pan = '',
    String taxPreference = 'Taxable',
    String currency = 'INR - Indian Rupee',
    String accountsReceivable = 'Accounts Receivable',
    double openingBalance = 0,
    double creditLimit = 50000,
    String paymentTerms = 'Due on Receipt',
    String payWithin = 'Same day (on receipt)',
    String billingAttention = '',
    String billingCountry = 'India',
    String billingStreet2 = '',
    String billingPhone = '',
    String billingFax = '',
    bool shippingSameAsBilling = false,
    String shippingAttention = '',
    String shippingCountry = 'India',
    String shippingAddress = '',
    String shippingStreet2 = '',
    String shippingCity = '',
    String shippingState = '',
    String shippingPinCode = '',
    String shippingPhone = '',
    String shippingFax = '',
    String shippingMapLocation = '',
    String remarks = '',
    String locationPin = '',
    List<CustomerContactPerson> contactPersons = const [],
    List<String> documentNames = const [],
  }) {
    final resolvedBeat = beat.trim().isEmpty ? 'TARAMANI -1' : beat.trim();
    final seqCode =
        '$_customerNumberPrefix${(_customerSequence++).toString().padLeft(5, '0')}';
    final resolvedCode =
        (customerCode != null && customerCode.trim().isNotEmpty)
            ? customerCode.trim()
            : seqCode;
    final resolvedContact = contactName.trim().isNotEmpty
        ? contactName.trim()
        : [salutation, firstName, lastName]
            .where((p) => p.trim().isNotEmpty)
            .map((p) => p.trim())
            .join(' ');
    final customer = CustomerModel(
      id: 'cust-${DateTime.now().microsecondsSinceEpoch}',
      customerCode: resolvedCode,
      shopName: shopName.trim(),
      contactName: resolvedContact,
      phone: phone.trim(),
      workPhone: workPhone.trim(),
      city: city.trim().isEmpty ? resolvedBeat : city.trim(),
      state: state.trim(),
      address: address.trim(),
      pinCode: pinCode.trim(),
      beat: resolvedBeat,
      tier: tier,
      hasTier: hasTier,
      isAssigned: isAssigned,
      customerType: customerType,
      salutation: salutation.trim(),
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      companyName: companyName.trim(),
      gstTreatment: gstTreatment.trim().isEmpty
          ? 'Unregistered Business'
          : gstTreatment.trim(),
      gstin: gstin.trim(),
      businessLegalName: businessLegalName.trim(),
      pan: pan.trim(),
      taxPreference: taxPreference,
      currency: currency,
      accountsReceivable: accountsReceivable,
      openingBalance: openingBalance,
      creditLimit: creditLimit,
      paymentTerms: paymentTerms,
      payWithin: payWithin,
      billingAttention: billingAttention.trim(),
      billingCountry: billingCountry,
      billingStreet2: billingStreet2.trim(),
      billingPhone: billingPhone.trim(),
      billingFax: billingFax.trim(),
      shippingSameAsBilling: shippingSameAsBilling,
      shippingAttention: shippingAttention.trim(),
      shippingCountry: shippingCountry,
      shippingAddress: shippingAddress.trim(),
      shippingStreet2: shippingStreet2.trim(),
      shippingCity: shippingCity.trim(),
      shippingState: shippingState.trim(),
      shippingPinCode: shippingPinCode.trim(),
      shippingPhone: shippingPhone.trim(),
      shippingFax: shippingFax.trim(),
      shippingMapLocation: shippingMapLocation.trim(),
      remarks: remarks.trim(),
      locationPin: locationPin.trim(),
      contactPersons: List.unmodifiable(contactPersons),
      documentNames: List.unmodifiable(documentNames),
      createdAt: _clock(),
    );
    _customers.insert(0, customer);
    notifyListeners();
    return customer;
  }

  CustomerModel updateCustomer(CustomerModel updated) {
    final index = _customers.indexWhere((c) => c.id == updated.id);
    if (index == -1) return updated;
    _customers[index] = updated;
    for (int i = 0; i < _orders.length; i++) {
      if (_orders[i].customer.id == updated.id) {
        _orders[i] = _orders[i].copyWith(customer: updated);
      }
    }
    for (int i = 0; i < _invoices.length; i++) {
      if (_invoices[i].customer.id == updated.id) {
        _invoices[i] = _invoices[i].copyWith(customer: updated);
      }
    }
    notifyListeners();
    return updated;
  }

  void stageCurrentOrder({
    required CustomerModel customer,
    required List<OrderItemModel> items,
    String notes = '',
  }) {
    final total = items.fold<double>(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );
    final buffer = checkOrderBufferDetail(customer, total);
    _currentOrder = StagedOrderModel(
      customer: customer,
      items: List.unmodifiable(items),
      notes: notes.trim(),
      isApproved: false,
      limitViolationMessage: buffer.isExceeded ? buffer.summary : null,
    );
    notifyListeners();
  }

  void approveCurrentOrder() {
    final staged = _currentOrder;
    if (staged == null || staged.isApproved) return;
    _currentOrder = staged.copyWith(isApproved: true);
    notifyListeners();
  }

  void clearCurrentOrder() {
    if (_currentOrder == null) return;
    _currentOrder = null;
    notifyListeners();
  }

  OrderModel? commitCurrentOrder({required OrderStatus status}) {
    final staged = _currentOrder;
    if (staged == null) return null;
    final order = createOrder(
      customer: staged.customer,
      items: staged.items,
      status: status,
      notes: staged.notes,
    );
    _currentOrder = null;
    notifyListeners();
    return order;
  }

  OrderModel createOrder({
    required CustomerModel customer,
    required List<OrderItemModel> items,
    required OrderStatus status,
    String notes = '',
  }) {
    final seq = (_orderSequence++).toString().padLeft(5, '0');
    final orderNumber = status == OrderStatus.draft ? 'DRF-$seq' : 'ORD-$seq';
    final createdAt = _clock();
    final order = OrderModel(
      id: 'ord-${DateTime.now().microsecondsSinceEpoch}',
      orderNumber: orderNumber,
      customer: customer,
      items: List.unmodifiable(items),
      status: status,
      createdAt: createdAt,
      notes: notes.trim(),
    );
    _orders.insert(0, order);
    if (status.isPlaced) {
      final inv = _ensureInvoiceForOrder(order);
      _addOrderPlacedNotification(order, invoiceId: inv.id);
    }
    notifyListeners();
    return order;
  }

  InvoiceModel? invoiceByOrderId(String orderId) {
    final idx = _invoices.indexWhere((inv) => inv.orderId == orderId);
    return idx == -1 ? null : _invoices[idx];
  }

  InvoiceModel _ensureInvoiceForOrder(OrderModel order) {
    final existingIdx = _invoices.indexWhere((inv) => inv.orderId == order.id);
    if (existingIdx != -1) return _invoices[existingIdx];
    final seq = (_invoiceSequence++).toString().padLeft(5, '0');
    final created = InvoiceModel(
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
      invoiceNumber: 'INV-$seq',
      orderNumber: order.orderNumber,
      customer: order.customer,
      amount: order.totalAmount,
      issuedAt: order.createdAt,
      orderId: order.id,
      items: order.items,
      statusLabel:
          order.status == OrderStatus.sent ? 'SENT' : order.status.label.toUpperCase(),
      sentBy: _currentEmployee.name,
    );
    _invoices.insert(0, created);
    return created;
  }

  void _addOrderPlacedNotification(OrderModel order, {String? invoiceId}) {
    _notifications.insert(
      0,
      AppNotificationModel(
        id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Order Placed Successfully',
        message:
            '${order.orderNumber} for ${order.customer.shopName} (${AppFormatters.formatCurrency(order.totalAmount)}) has been placed.',
        createdAt: _clock(),
        orderId: order.id,
        invoiceId: invoiceId,
        customerId: order.customer.id,
      ),
    );
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final current = _orders[index];
    if (current.status == newStatus) return;
    final wasDraft = current.status == OrderStatus.draft;
    final updatedNumber = (wasDraft && newStatus.isPlaced)
        ? current.orderNumber.replaceFirst('DRF-', 'ORD-')
        : current.orderNumber;
    final updatedOrder = current.copyWith(
      status: newStatus,
      orderNumber: updatedNumber,
      createdAt: wasDraft ? _clock() : current.createdAt,
    );
    _orders[index] = updatedOrder;
    if (newStatus.isPlaced) {
      final inv = _ensureInvoiceForOrder(updatedOrder);
      final invIndex = _invoices.indexWhere((i) => i.orderId == orderId);
      if (invIndex != -1 && newStatus == OrderStatus.invoice) {
        _invoices[invIndex] =
            _invoices[invIndex].copyWith(statusLabel: 'INVOICED');
      }
      if (wasDraft) {
        _addOrderPlacedNotification(updatedOrder, invoiceId: inv.id);
      }
    }
    notifyListeners();
  }

  void convertDraftToPlaced(String orderId) {
    updateOrderStatus(orderId, OrderStatus.sent);
  }

  PaymentModel recordPayment({
    required CustomerModel customer,
    required double amount,
    required PaymentMode mode,
    String? orderId,
    String? invoiceId,
    String reference = '',
    String depositTo = 'CASH PAYMENT',
    String proofName = '',
    String notes = '',
    DateTime? collectedAt,
  }) {
    final payment = PaymentModel(
      id: 'pay-${DateTime.now().microsecondsSinceEpoch}',
      receiptNumber: 'RCP-${_paymentSequence++}',
      customer: customer,
      amount: amount,
      mode: mode,
      collectedAt: collectedAt ?? _clock(),
      orderId: orderId,
      invoiceId: invoiceId,
      reference: reference.trim(),
      depositTo: depositTo,
      proofName: proofName.trim(),
      notes: notes.trim(),
    );
    _payments.insert(0, payment);
    notifyListeners();
    return payment;
  }

  void updatePayment(PaymentModel updatedPayment) {
    final index = _payments.indexWhere((p) => p.id == updatedPayment.id);
    if (index == -1) return;
    _payments[index] = updatedPayment;
    notifyListeners();
  }

  void markOverdueInvoiceRead(String invoiceId) {
    if (_readOverdueInvoiceIds.add(invoiceId)) {
      notifyListeners();
    }
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    for (final inv in overdueInvoices) {
      _readOverdueInvoiceIds.add(inv.id);
    }
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void signIn({String? employeeName}) {
    if (employeeName != null && employeeName.trim().isNotEmpty) {
      _currentEmployee = _currentEmployee.copyWith(name: employeeName.trim());
    }
    _isAuthenticated = true;
    notifyListeners();
  }

  void updateSettings(AppSettingsModel updated) {
    _settings = updated;
    notifyListeners();
  }

  /// Returns the minimum allowed unit rate for [product] under [tier],
  /// using any configured Settings -> Product Pricing limit or the product default.
  double lowestPriceLimitForProduct(ProductModel product, CustomerTier tier) {
    return _settings.tierLowestPriceLimits[tier]?[product.id] ??
        product.priceForTier(tier);
  }

  /// Updates (or clears when [limit] is null) the minimum price limit for a
  /// specific [tier] and [productId].
  void updateProductLowestPrice(
    CustomerTier tier,
    String productId,
    double? limit,
  ) {
    final updatedMap = <CustomerTier, Map<String, double>>{
      for (final entry in _settings.tierLowestPriceLimits.entries)
        entry.key: Map<String, double>.from(entry.value),
    };
    final tierMap = updatedMap.putIfAbsent(tier, () => <String, double>{});
    if (limit == null) {
      tierMap.remove(productId);
    } else {
      tierMap[productId] = limit;
    }
    _settings = _settings.copyWith(tierLowestPriceLimits: updatedMap);
    notifyListeners();
  }

  /// Resets all customized minimum price limits for [tier] to catalog defaults.
  void resetProductLowestPrices(CustomerTier tier) {
    final updatedMap = <CustomerTier, Map<String, double>>{
      for (final entry in _settings.tierLowestPriceLimits.entries)
        if (entry.key != tier) entry.key: Map<String, double>.from(entry.value),
    };
    _settings = _settings.copyWith(tierLowestPriceLimits: updatedMap);
    notifyListeners();
  }

  /// Checks whether placing a new order for [customer] violates the configured
  /// Order Buffer limits (`Max outstanding invoice` or `Max outstanding balance`).
  OrderBufferCheckResult checkOrderBufferDetail(
    CustomerModel customer,
    double newOrderAmount,
  ) {
    final parts = <String>[];
    bool exceededCount = false;
    bool exceededBalance = false;

    if (_settings.enableMaxOutstandingInvoice &&
        _settings.maxOutstandingInvoice != null &&
        _settings.maxOutstandingInvoice! > 0) {
      final currentCount = orderCountForCustomer(customer.id);
      if (currentCount >= _settings.maxOutstandingInvoice!) {
        exceededCount = true;
        parts.add(
          '$currentCount outstanding order${currentCount == 1 ? '' : 's'} – limit is ${_settings.maxOutstandingInvoice}',
        );
      }
    }

    if (_settings.enableMaxOutstandingBalance &&
        _settings.maxOutstandingBalance != null &&
        _settings.maxOutstandingBalance! > 0) {
      final currentBalance = outstandingBalanceForCustomer(customer.id);
      final projected = currentBalance + newOrderAmount;
      if (projected > _settings.maxOutstandingBalance!) {
        exceededBalance = true;
        parts.add(
          'Outstanding balance would be ${AppFormatters.formatCurrency(projected)} – limit is ${AppFormatters.formatCurrency(_settings.maxOutstandingBalance!)}',
        );
      }
    }

    return OrderBufferCheckResult(
      parts: parts,
      exceededOrderCount: exceededCount,
      exceededBalance: exceededBalance,
    );
  }

  /// Checks whether placing a new order for [customer] violates the configured
  /// Order Buffer limits (`Max outstanding invoice` or `Max outstanding balance`).
  String? checkOrderBufferViolation(
    CustomerModel customer,
    double newOrderAmount,
  ) {
    final detail = checkOrderBufferDetail(customer, newOrderAmount);
    return detail.isExceeded ? detail.summaryWithHint : null;
  }

  void updateEmployeeProfile({
    String? name,
    String? phone,
    String? territory,
  }) {
    _currentEmployee = _currentEmployee.copyWith(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : null,
      phone: (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
      territory: (territory != null && territory.trim().isNotEmpty)
          ? territory.trim()
          : null,
    );
    notifyListeners();
  }
}

/// InheritedNotifier providing [SalesDataService] down the widget tree.
class SalesScope extends InheritedNotifier<SalesDataService> {
  const SalesScope({
    super.key,
    required SalesDataService service,
    required super.child,
  }) : super(notifier: service);

  static SalesDataService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SalesScope>();
    assert(scope != null, 'No SalesScope found in context.');
    return scope!.notifier!;
  }
}
