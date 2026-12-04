import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../config/api_config.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../services/category_service.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({
    super.key,
    this.product,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  final CategoryService _categoryService = CategoryService();
  final ImagePicker _imagePicker = ImagePicker();

  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;

  Uint8List? _imageBytes;
  String? _imageName;

  bool _isLoadingCategories = true;
  bool _isSubmitting = false;
  String? _categoryError;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    _initializeForm();
    _loadCategories();
  }

  void _initializeForm() {
    final product = widget.product;

    if (product == null) return;

    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toStringAsFixed(0);
    _stockController.text = product.stock.toString();

    _selectedCategoryId = product.categoryId;
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryService.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
        _categoryError = null;

        if (_selectedCategoryId != null &&
            !_categories.any(
              (category) => category.id == _selectedCategoryId,
            )) {
          _selectedCategoryId = null;
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingCategories = false;
        _categoryError = error.toString();
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (image == null) return;

      final fileSize = await image.length();

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Ukuran gambar maksimal 5 MB.');
        return;
      }

      final extension = image.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        _showMessage('Format gambar harus JPG, JPEG, PNG, atau WEBP.');
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    } catch (error) {
      _showMessage('Gagal memilih gambar: $error');
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      _showMessage('Silakan pilih kategori produk.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final provider = context.read<ProductProvider>();

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;

    bool success = false;

    try {
      if (_isEditing) {
        success = await provider.updateProduct(
          id: widget.product!.id,
          categoryId: _selectedCategoryId!,
          name: name,
          description: description,
          price: price,
          stock: stock,
          imageBytes: _imageBytes,
          imageName: _imageName,
        );
      } else {
        success = await provider.createProduct(
          categoryId: _selectedCategoryId!,
          name: name,
          description: description,
          price: price,
          stock: stock,
          imageBytes: _imageBytes,
          imageName: _imageName,
        );
      }

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Produk berhasil diperbarui.'
                  : 'Produk berhasil ditambahkan.',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        final error = provider.sellerErrorMessage ??
            'Terjadi kesalahan saat menyimpan produk.';

        _showMessage(error);
      }
    } catch (error) {
      if (mounted) {
        _showMessage('Gagal menyimpan produk: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String? _existingImageUrl() {
    final image = widget.product?.image;

    if (image == null || image.isEmpty) return null;

    if (image.startsWith('http')) return image;

    final serverUrl = ApiConfig.baseUrl.replaceFirst('/api', '');

    return '$serverUrl/uploads/$image';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF047857);
    const amber = Color(0xFFF59E0B);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2937),
        elevation: 0,
        title: Text(
          _isEditing ? 'Edit Produk' : 'Tambah Produk',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildSectionTitle(
                    'Informasi Produk',
                    'Lengkapi informasi produk yang ingin dijual.',
                  ),
                  const SizedBox(height: 20),

                  _buildImagePicker(emerald, amber),

                  const SizedBox(height: 26),

                  _buildLabel('Nama Produk'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration(
                      'Contoh: Keyboard Mechanical RGB',
                      Icons.shopping_bag_outlined,
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama produk wajib diisi.';
                      }

                      if (value.trim().length < 3) {
                        return 'Nama produk minimal 3 karakter.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Kategori Produk'),
                  const SizedBox(height: 8),
                  _buildCategoryDropdown(),

                  const SizedBox(height: 20),

                  _buildLabel('Deskripsi Produk'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: _inputDecoration(
                      'Jelaskan detail dan keunggulan produk...',
                      Icons.description_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Deskripsi produk wajib diisi.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Harga Produk'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _inputDecoration(
                      'Contoh: 150000',
                      Icons.payments_outlined,
                      prefixText: 'Rp ',
                    ),
                    validator: (value) {
                      final price = double.tryParse(
                        value?.trim() ?? '',
                      );

                      if (price == null || price <= 0) {
                        return 'Masukkan harga yang valid.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Stok Produk'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      'Contoh: 25',
                      Icons.inventory_2_outlined,
                    ),
                    validator: (value) {
                      final stock = int.tryParse(value?.trim() ?? '');

                      if (stock == null || stock < 0) {
                        return 'Masukkan jumlah stok yang valid.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: emerald,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: emerald.withValues(
                          alpha: 0.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 23,
                              width: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              _isEditing
                                  ? 'Simpan Perubahan'
                                  : 'Tambah Produk',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Pastikan informasi produk sudah benar sebelum disimpan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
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
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon, {
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF047857),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    if (_isLoadingCategories) {
      return const Padding(
        padding: EdgeInsets.all(15),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_categoryError != null) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.red.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Gagal mengambil kategori produk.',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _isLoadingCategories = true;
                });
                _loadCategories();
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Belum ada kategori. Tambahkan kategori terlebih dahulu.',
          style: TextStyle(color: Colors.deepOrange),
        ),
      );
    }

    return DropdownButtonFormField<int>(
      initialValue: _selectedCategoryId,
      isExpanded: true,
      decoration: _inputDecoration(
        'Pilih kategori produk',
        Icons.category_outlined,
      ),
      items: _categories.map((category) {
        return DropdownMenuItem<int>(
          value: category.id,
          child: Text(category.name),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCategoryId = value;
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Silakan pilih kategori produk.';
        }

        return null;
      },
    );
  }

  Widget _buildImagePicker(Color emerald, Color amber) {
    final existingImage = _existingImageUrl();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Foto Produk'),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            height: 210,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: emerald.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _imageBytes != null
                ? Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                  )
                : existingImage != null
                    ? Image.network(
                        existingImage,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder(emerald, amber);
                        },
                      )
                    : _imagePlaceholder(emerald, amber),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Format JPG, JPEG, PNG, atau WEBP. Maksimal 5 MB.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder(Color emerald, Color amber) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: emerald.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.add_photo_alternate_outlined,
            size: 30,
            color: emerald,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Pilih Foto Produk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Klik untuk mengambil gambar',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: amber.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Upload Foto',
            style: TextStyle(
              color: Color(0xFFB45309),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}