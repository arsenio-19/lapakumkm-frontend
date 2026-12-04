import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  static const Color emerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color amber = Color(0xFFF59E0B);

  @override
  State<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isAddingToCart = false;

  String _formatPrice(double price) {
    final value = price.toStringAsFixed(0);

    return 'Rp${value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  Future<void> _handleAddToCart() async {
    if (_isAddingToCart || widget.product.stock <= 0) return;

    setState(() {
      _isAddingToCart = true;
    });

    final success = await context.read<CartProvider>().addToCart(
          productId: widget.product.id,
          quantity: 1,
        );

    if (!mounted) return;

    setState(() {
      _isAddingToCart = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${widget.product.name} berhasil ditambahkan ke keranjang!'
              : 'Gagal menambahkan produk. ${context.read<CartProvider>().errorMessage ?? ''}',
        ),
        backgroundColor: success
        ? ProductDetailScreen.emerald
        : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Detail Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 650;

                final image = _buildProductImage();
                final information = _buildProductInformation();

                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: image),
                      const SizedBox(width: 35),
                      Expanded(child: information),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    image,
                    const SizedBox(height: 25),
                    information,
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildProductImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          color: const Color(0xFFECFDF5),
          child: widget.product.image != null &&
                  widget.product.image!.isNotEmpty
              ? Image.network(
                  widget.product.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildImagePlaceholder();
                  },
                )
              : _buildImagePlaceholder(),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.shopping_bag_rounded,
        size: 100,
        color: ProductDetailScreen.emerald,
      ),
    );
  }

  Widget _buildProductInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.product.categoryName ?? 'Produk UMKM',
            style: const TextStyle(
              color: ProductDetailScreen.emeraldDark,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          widget.product.name,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _formatPrice(widget.product.price),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: ProductDetailScreen.emerald,
          ),
        ),
        const SizedBox(height: 22),
        const Divider(),
        const SizedBox(height: 15),
        _buildInformationRow(
          Icons.storefront_outlined,
          'Penjual',
          widget.product.sellerName ?? 'Penjual UMKM',
        ),
        const SizedBox(height: 16),
        _buildInformationRow(
          Icons.inventory_2_outlined,
          'Stok tersedia',
          '${widget.product.stock} produk',
        ),
        const SizedBox(height: 25),
        const Text(
          'Deskripsi Produk',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.product.description.isNotEmpty
              ? widget.product.description
              : 'Belum ada deskripsi produk.',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 30),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.verified_outlined,
                color: ProductDetailScreen.amber,
                size: 25,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Belanja produk lokal dan dukung perkembangan UMKM Indonesia.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInformationRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: ProductDetailScreen.emerald,
          size: 22,
        ),
        const SizedBox(width: 12),
        Text(
          '$title:',
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final isAvailable = widget.product.stock > 0;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
        ),
        child: SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: isAvailable && !_isAddingToCart
                ? _handleAddToCart
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: ProductDetailScreen.emerald,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isAddingToCart
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.shopping_cart_outlined),
            label: Text(
              _isAddingToCart
                  ? 'Menambahkan...'
                  : isAvailable
                      ? 'Tambah ke Keranjang'
                      : 'Stok Habis',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}