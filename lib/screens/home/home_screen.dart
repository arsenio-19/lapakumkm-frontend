import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/api_config.dart';
import '../../services/category_service.dart';

import '../product/product_detail_screen.dart';
import '../product/product_form_screen.dart';
import '../cart/cart_screen.dart';
import '../orders/order_history_screen.dart';
import '../profile/profile_screen.dart';
import '../seller/seller_orders_screen.dart';
import '../admin/admin_dashboard_screen.dart';

// ======================================================
// MODE SWITCHER
// ======================================================

class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({super.key});

  static const Color emerald = Color(0xFF059669);

  Future<void> _changeMode(
    BuildContext context,
    String mode,
  ) async {
    final auth = context.read<AuthProvider>();
    final productProvider = context.read<ProductProvider>();
    final cartProvider = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (auth.activeMode == mode) return;

    if (!auth.roles.contains(mode)) {
      final activated = await auth.activateRole(role: mode);

      if (!context.mounted) return;

      if (!activated) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              auth.errorMessage ?? 'Gagal mengaktifkan mode.',
            ),
          ),
        );
        return;
      }
    }

    try {
      if (mode == 'buyer') {
        await productProvider.fetchProducts();
        await cartProvider.fetchCart();
      } else if (mode == 'seller') {
        await productProvider.fetchMyProducts();
      }
    } catch (e) {
      if (!context.mounted) return;

      messenger.showSnackBar(
        SnackBar(content: Text('Gagal memuat data: $e')),
      );
      return;
    }

    if (!context.mounted) return;

    final success = await auth.setActiveMode(mode);

    if (!context.mounted) return;

    if (!success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal mengganti mode.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final activeMode = auth.activeMode ?? 'buyer';

        return PopupMenuButton<String>(
          tooltip: 'Ganti Mode',
          onSelected: (mode) => _changeMode(context, mode),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'buyer',
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    color: emerald,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    auth.hasBuyerRole
                        ? 'Mode Buyer'
                        : 'Aktifkan Mode Buyer',
                  ),
                  const Spacer(),
                  if (activeMode == 'buyer')
                    const Icon(
                      Icons.check_circle,
                      color: emerald,
                      size: 18,
                    ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'seller',
              child: Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    color: emerald,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    auth.hasSellerRole
                        ? 'Mode Seller'
                        : 'Aktifkan Mode Seller',
                  ),
                  const Spacer(),
                  if (activeMode == 'seller')
                    const Icon(
                      Icons.check_circle,
                      color: emerald,
                      size: 18,
                    ),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFD1FAE5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  activeMode == 'seller'
                      ? Icons.storefront_outlined
                      : Icons.shopping_bag_outlined,
                  color: emerald,
                  size: 18,
                ),
                const SizedBox(width: 7),
                Text(
                  activeMode == 'seller' ? 'Seller' : 'Buyer',
                  style: const TextStyle(
                    color: emerald,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: emerald,
                  size: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================================================
// BUYER HOME SCREEN
// ======================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  final CategoryService _categoryService = CategoryService();

  List<CategoryModel> _categories = [];

  bool _isCategoriesLoading = false;
  String? _categoryError;

  String _selectedCategory = 'Semua';
  int _selectedIndex = 0;

  static const Color emerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color amber = Color(0xFFF59E0B);
  static const Color background = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (context.read<AuthProvider>().activeMode == 'buyer') {
        context.read<ProductProvider>().fetchProducts();
        context.read<CartProvider>().fetchCart();
        _fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    if (!mounted) return;

    setState(() {
      _isCategoriesLoading = true;
      _categoryError = null;
    });

    try {
      final result = await _categoryService.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = result;
        _isCategoriesLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _categoryError = e.toString();
        _isCategoriesLoading = false;
      });
    }
  }

  String _getProductImageUrl(String? image) {
    if (image == null || image.isEmpty) return '';

    if (image.startsWith('http')) return image;

    final baseUrl = ApiConfig.baseUrl.replaceFirst('/api', '');

    return '$baseUrl/uploads/$image';
  }

  String _formatPrice(double price) {
    final value = price.toStringAsFixed(0);

    return 'Rp${value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  List<String> _getCategories() {
    final names = _categories
        .map((category) => category.name)
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .toList();

    names.sort();

    return ['Semua', ...names];
  }

  List<ProductModel> _filterProducts(
    List<ProductModel> products,
  ) {
    final keyword = _searchController.text.toLowerCase();

    return products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(keyword) ||
          product.description.toLowerCase().contains(keyword) ||
          (product.categoryName ?? '')
              .toLowerCase()
              .contains(keyword);

      final matchesCategory =
          _selectedCategory == 'Semua' ||
          product.categoryName == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      context.read<ProductProvider>().fetchProducts();
      _fetchCategories();
    } else if (index == 2) {
      context.read<CartProvider>().fetchCart();
    }
  }

  Widget _buildSelectedPage() {
    switch (_selectedIndex) {
      case 1:
        return _buildBuyerProductPage();
      case 2:
        return CartScreen();
      case 3:
        return const OrderHistoryScreen();
      case 4:
        return const ProfileScreen();
      default:
        return _buildMainContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<AuthProvider>().activeMode;

    if (mode == 'admin') {
      return const AdminDashboardScreen();
    }

    if (mode == 'seller') {
      return const SellerDashboardScreen();
    }

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 950;

            if (isDesktop) {
              return Row(
                children: [
                  _buildSidebar(),
                  Expanded(child: _buildSelectedPage()),
                ],
              );
            }

            return _buildSelectedPage();
          },
        ),
      ),
      bottomNavigationBar:
          MediaQuery.sizeOf(context).width < 950
              ? _buildBottomNavigation()
              : null,
    );
  }

  // ======================================================
  // SIDEBAR DESKTOP
  // ======================================================

  Widget _buildSidebar() {
    return Container(
      width: 245,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLogo(),
          const SizedBox(height: 45),
          const Text(
            'MENU UTAMA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 18),
          _buildSidebarItem(
            Icons.home_rounded,
            'Beranda',
            _selectedIndex == 0,
            onTap: () => _selectTab(0),
          ),
          _buildSidebarItem(
            Icons.shopping_bag_outlined,
            'Produk',
            _selectedIndex == 1,
            onTap: () => _selectTab(1),
          ),
          _buildSidebarItem(
            Icons.shopping_cart_outlined,
            'Keranjang',
            _selectedIndex == 2,
            onTap: () => _selectTab(2),
          ),
          _buildSidebarItem(
            Icons.receipt_long_outlined,
            'Pesanan',
            _selectedIndex == 3,
            onTap: () => _selectTab(3),
          ),
          _buildSidebarItem(
            Icons.person_outline,
            'Profil',
            _selectedIndex == 4,
            onTap: () => _selectTab(4),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.storefront_rounded,
                  color: emerald,
                  size: 30,
                ),
                SizedBox(height: 12),
                Text(
                  'Dukung UMKM Lokal',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: emeraldDark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Belanja produk lokal dan bantu usaha Indonesia berkembang.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: emerald,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.shopping_basket_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'LapakUMKM',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: emeraldDark,
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarItem(
    IconData icon,
    String title,
    bool selected, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFECFDF5)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: selected ? emerald : Colors.grey.shade600,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? emeraldDark : Colors.black87,
          ),
        ),
        dense: true,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  // ======================================================
  // BUYER HOME CONTENT
  // ======================================================

  Widget _buildMainContent() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final products = provider.products;
        final filteredProducts = _filterProducts(products);

        return RefreshIndicator(
          color: emerald,
          onRefresh: () async {
            await provider.refreshProducts();
            await _fetchCategories();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 22,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 28),
                    _buildWelcome(),
                    const SizedBox(height: 25),
                    _buildSearchBar(),
                    const SizedBox(height: 25),
                    _buildPromoBanner(),
                    const SizedBox(height: 32),
                    _buildSectionTitle(
                      'Kategori Pilihan',
                      'Jelajahi berbagai kategori produk',
                    ),
                    const SizedBox(height: 18),
                    _buildCategoryContent(),
                    const SizedBox(height: 32),
                    _buildSectionTitle(
                      'Produk Pilihan',
                      'Produk terbaik dari UMKM Indonesia',
                    ),
                    const SizedBox(height: 18),
                    if (provider.isLoading && products.isEmpty)
                      _buildLoading(),
                    if (provider.errorMessage != null &&
                        products.isEmpty)
                      _buildError(provider.errorMessage!, provider),
                    if (!provider.isLoading &&
                        provider.errorMessage == null &&
                        filteredProducts.isEmpty)
                      _buildEmpty(),
                    if (filteredProducts.isNotEmpty)
                      _buildProductGrid(filteredProducts),
                    const SizedBox(height: 35),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ======================================================
  // ALL PRODUCTS PAGE
  // ======================================================

  Widget _buildBuyerProductPage() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        final products = _filterProducts(provider.products);

        return RefreshIndicator(
          color: emerald,
          onRefresh: () async {
            await provider.refreshProducts();
            await _fetchCategories();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              _buildPageHeader(
                'Semua Produk',
                'Temukan produk dari berbagai UMKM.',
              ),
              const SizedBox(height: 22),
              _buildSearchBar(),
              const SizedBox(height: 20),
              _buildCategoryContent(),
              const SizedBox(height: 22),
              if (provider.isLoading && provider.products.isEmpty)
                _buildLoading(),
              if (provider.errorMessage != null &&
                  provider.products.isEmpty)
                _buildError(provider.errorMessage!, provider),
              if (!provider.isLoading &&
                  provider.errorMessage == null &&
                  products.isEmpty)
                _buildEmpty(),
              if (products.isNotEmpty)
                _buildProductGrid(products),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPageHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryContent() {
    if (_isCategoriesLoading && _categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: CircularProgressIndicator(color: emerald),
        ),
      );
    }

    if (_categoryError != null && _categories.isEmpty) {
      return Row(
        children: [
          const Expanded(
            child: Text(
              'Kategori gagal dimuat.',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _fetchCategories,
            child: const Text('Coba lagi'),
          ),
        ],
      );
    }

    return _buildCategories(_getCategories());
  }

  // ======================================================
  // HEADER RESPONSIVE
  // ======================================================

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 500;

        return Row(
          children: [
            if (MediaQuery.sizeOf(context).width < 950)
              Flexible(
                child: _buildLogo(),
              )
            else
              const Expanded(
                child: Text(
                  'Beranda',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            const ModeSwitcher(),
            if (!isNarrow) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      color: emerald,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Marketplace UMKM',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWelcome() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat datang!',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Temukan produk lokal berkualitas dengan mudah.',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Cari produk, kategori, atau kebutuhanmu...',
        hintStyle: const TextStyle(fontSize: 13),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: emerald,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() {});
          },
          icon: const Icon(Icons.close_rounded),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: emerald, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [emerald, emeraldDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: -25,
            child: Icon(
              Icons.shopping_basket_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: amber,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'BELANJA LOKAL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Dukung Produk Lokal,\nBangun UMKM Indonesia!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Temukan berbagai produk berkualitas dari penjual lokal.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCategories(List<String> categories) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: categories.map((category) {
        final selected = _selectedCategory == category;

        return InkWell(
          onTap: () {
            setState(() {
              _selectedCategory = category;
            });
          },
          borderRadius: BorderRadius.circular(30),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 19,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: selected ? emerald : Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: selected
                    ? emerald
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Text(
              category,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ======================================================
  // PRODUCT GRID
  // ======================================================

  Widget _buildProductGrid(List<ProductModel> products) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        int columns = 2;

        if (width >= 1200) {
          columns = 5;
        } else if (width >= 900) {
          columns = 4;
        } else if (width >= 600) {
          columns = 3;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.70,
          ),
          itemBuilder: (context, index) {
            return _buildProductCard(products[index]);
          },
        );
      },
    );
  }

  Widget _buildProductCard(ProductModel product) {
    final imageUrl = _getProductImageUrl(product.image);

    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                color: const Color(0xFFECFDF5),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildImagePlaceholder();
                        },
                      )
                    : _buildImagePlaceholder(),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 15,
                        color: emerald,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 12,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.sellerName ?? 'Penjual UMKM',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Stok: ${product.stock}',
                      style: TextStyle(
                        fontSize: 10,
                        color: product.stock > 0
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.shopping_bag_rounded,
        color: emerald,
        size: 55,
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 55),
      child: Center(
        child: CircularProgressIndicator(color: emerald),
      ),
    );
  }

  Widget _buildError(String message, ProductProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.red,
              size: 45,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil produk',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: provider.fetchProducts,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 45),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 55,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Produk tidak ditemukan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              'Coba gunakan kata kunci atau kategori lain.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // BOTTOM NAVIGATION
  // ======================================================

  Widget _buildCartIcon() {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_cart_outlined),
            if (cart.totalItems > 0)
              Positioned(
                right: -9,
                top: -7,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 17,
                    minHeight: 17,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    cart.totalItems > 99
                        ? '99+'
                        : '${cart.totalItems}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: emerald,
      unselectedItemColor: Colors.grey,
      selectedFontSize: 11,
      unselectedFontSize: 10,
      onTap: _selectTab,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.shopping_bag_outlined),
          label: 'Produk',
        ),
        BottomNavigationBarItem(
          icon: _buildCartIcon(),
          label: 'Keranjang',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Pesanan',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 15),
        child: Text(
          '© 2026 LapakUMKM - Dukung Produk Lokal Indonesia',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.black45,
          ),
        ),
      ),
    );
  }
}

// ======================================================
// BAGIAN 2: SELLER DASHBOARD
// ======================================================

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() =>
      _SellerDashboardScreenState();
}

class _SellerDashboardScreenState
    extends State<SellerDashboardScreen> {
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color amber = Color(0xFFF59E0B);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductProvider>().fetchMyProducts();
      }
    });
  }

  void _openSellerOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SellerOrdersScreen(),
      ),
    );
  }

  String _formatPrice(double price) {
    return 'Rp${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  String _getImageUrl(String? image) {
    if (image == null || image.isEmpty) return '';

    if (image.startsWith('http')) return image;

    final baseUrl = ApiConfig.baseUrl.replaceFirst('/api', '');

    return '$baseUrl/uploads/$image';
  }

  Future<void> _openProductForm({ProductModel? product}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await context.read<ProductProvider>().refreshMyProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    String sellerName = 'Penjual LapakUMKM';

    if (user is Map) {
      final data = user['data'];

      if (data is Map && data['name'] != null) {
        sellerName = data['name'].toString();
      } else if (user['name'] != null) {
        sellerName = user['name'].toString();
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              color: emerald,
              onRefresh: provider.refreshMyProducts,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1400,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 30),
                        _buildWelcome(sellerName),
                        const SizedBox(height: 25),
                        _buildStatistics(provider),
                        const SizedBox(height: 32),
                        _buildProductHeader(),
                        const SizedBox(height: 18),
                        if (provider.isSellerLoading &&
                            provider.myProducts.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: CircularProgressIndicator(
                                color: emerald,
                              ),
                            ),
                          ),
                        if (provider.sellerErrorMessage != null &&
                            provider.myProducts.isEmpty)
                          _buildError(
                            provider.sellerErrorMessage!,
                            provider,
                          ),
                        if (!provider.isSellerLoading &&
                            provider.sellerErrorMessage == null &&
                            provider.myProducts.isEmpty)
                          _buildEmpty(),
                        if (provider.myProducts.isNotEmpty)
                          _buildProductList(provider),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 500;

        return Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: emerald,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LapakUMKM',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                      color: emeraldDark,
                    ),
                  ),
                  Text(
                    'Seller Center',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Pesanan Masuk',
              onPressed: _openSellerOrders,
              icon: const Icon(
                Icons.receipt_long_outlined,
                color: emerald,
              ),
            ),
            if (!isNarrow)
              IconButton(
                tooltip: 'Profil',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline_rounded),
              ),
            const SizedBox(width: 5),
            const ModeSwitcher(),
          ],
        );
      },
    );
  }

  Widget _buildWelcome(String sellerName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [emerald, emeraldDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SELLER DASHBOARD',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Halo, $sellerName!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kelola produk dan kembangkan usaha UMKM kamu.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: amber,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Kelola Toko',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(ProductProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;

        final cards = [
          _buildStatCard(
            'Total Produk',
            '${provider.totalMyProducts}',
            Icons.inventory_2_outlined,
            emerald,
          ),
          _buildStatCard(
            'Total Stok',
            '${provider.totalMyStock}',
            Icons.warehouse_outlined,
            const Color(0xFF2563EB),
          ),
          _buildStatCard(
            'Stok Habis',
            '${provider.outOfStockProducts}',
            Icons.warning_amber_rounded,
            amber,
          ),
        ];

        if (isWide) {
          return Row(
            children: cards
                .map(
                  (card) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: card,
                    ),
                  ),
                )
                .toList(),
          );
        }

        return Column(
          children: cards
              .map(
                (card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Produk Saya',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172033),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Daftar produk yang kamu jual.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => _openProductForm(),
          style: ElevatedButton.styleFrom(
            backgroundColor: emerald,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 13,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Tambah'),
        ),
      ],
    );
  }

  Widget _buildProductList(ProductProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 3
            : constraints.maxWidth >= 550
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.myProducts.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            mainAxisExtent: 280,
          ),
          itemBuilder: (context, index) {
            return _buildSellerProductCard(
              provider.myProducts[index],
            );
          },
        );
      },
    );
  }

  Widget _buildSellerProductCard(ProductModel product) {
    final imageUrl = _getImageUrl(product.image);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: const Color(0xFFECFDF5),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.image_not_supported_outlined,
                              color: emerald,
                              size: 45,
                            );
                          },
                        )
                      : const Icon(
                          Icons.shopping_bag_outlined,
                          color: emerald,
                          size: 45,
                        ),
                ),
                Positioned(
                  top: 9,
                  right: 9,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    child: IconButton(
                      tooltip: 'Edit Produk',
                      onPressed: () {
                        _openProductForm(product: product);
                      },
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: emerald,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatPrice(product.price),
                    style: const TextStyle(
                      color: emerald,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Stok: ${product.stock}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: product.stock > 0
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.stock > 0 ? 'Tersedia' : 'Habis',
                          style: TextStyle(
                            color: product.stock > 0
                                ? emerald
                                : Colors.red,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
    String message,
    ProductProvider provider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 45,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil produk',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: provider.fetchMyProducts,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: Colors.grey,
            size: 55,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada produk',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Tambahkan produk pertama ke tokomu.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}