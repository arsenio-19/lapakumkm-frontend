import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color primaryColor = Color(0xFF059669);
  // ignore: unused_field
  static const Color secondaryColor = Color(0xFFF59E0B);

  final TextEditingController _addressController =
      TextEditingController();

  final OrderService _orderService = OrderService();

  bool _isLoading = false;

  String _selectedPaymentMethod = 'bank_transfer';

  String formatRupiah(double price) {
    final value = price.toInt().toString();

    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  Future<void> createOrder() async {
    final address = _addressController.text.trim();

    if (address.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan alamat pengiriman yang valid.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final order = await _orderService.checkout(
        shippingAddress: address,
        paymentMethod: _selectedPaymentMethod,
      );

      if (!mounted) return;

      await context.read<CartProvider>().fetchCart();

      if (!mounted) return;

      if (_selectedPaymentMethod == 'cod') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OrderSuccessScreen(
              order: order,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentSimulationScreen(
              order: order,
              paymentMethod: _selectedPaymentMethod,
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      final message = error
          .toString()
          .replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) {
            return const Center(
              child: Text('Keranjang belanja kosong.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSectionTitle(
                Icons.location_on_outlined,
                'Alamat Pengiriman',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _addressController,
                  maxLines: 4,
                  minLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Masukkan alamat lengkap penerima...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionTitle(
                Icons.shopping_bag_outlined,
                'Produk yang Dibeli',
              ),

              const SizedBox(height: 12),

              ...cart.items.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${item.quantity} barang',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(item.subtotal),
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildSectionTitle(
                Icons.account_balance_wallet_outlined,
                'Metode Pembayaran',
              ),

              const SizedBox(height: 12),

              _buildPaymentOption(
                value: 'bank_transfer',
                title: 'Transfer Bank',
                subtitle: 'Pembayaran melalui transfer virtual account.',
                icon: Icons.account_balance,
              ),

              const SizedBox(height: 10),

              _buildPaymentOption(
                value: 'e_wallet',
                title: 'E-Wallet',
                subtitle: 'Simulasi pembayaran GoPay, DANA, atau OVO.',
                icon: Icons.account_balance_wallet,
              ),

              const SizedBox(height: 10),

              _buildPaymentOption(
                value: 'cod',
                title: 'Cash on Delivery (COD)',
                subtitle: 'Bayar langsung ketika pesanan diterima.',
                icon: Icons.local_shipping_outlined,
              ),

              const SizedBox(height: 24),

              _buildSectionTitle(
                Icons.receipt_long_outlined,
                'Ringkasan Pembayaran',
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _summaryRow(
                      'Total produk',
                      '${cart.totalItems} barang',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(),
                    ),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total pembayaran',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          formatRupiah(cart.totalPrice),
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : createOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        primaryColor.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Buat Pesanan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Pastikan alamat dan metode pembayaran sudah benar sebelum membuat pesanan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return InkWell(
      onTap: _isLoading
          ? null
          : () {
              setState(() {
                _selectedPaymentMethod = value;
              });
            },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.1)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? primaryColor
                    : Colors.blueGrey,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected ? primaryColor : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    IconData icon,
    String title,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String title, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ======================================================
// HALAMAN SIMULASI PEMBAYARAN
// ======================================================

class PaymentSimulationScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  final String paymentMethod;

  const PaymentSimulationScreen({
    super.key,
    required this.order,
    required this.paymentMethod,
  });

  @override
  State<PaymentSimulationScreen> createState() =>
      _PaymentSimulationScreenState();
}

class _PaymentSimulationScreenState
    extends State<PaymentSimulationScreen> {
  static const Color primaryColor = Color(0xFF059669);
  static const Color secondaryColor = Color(0xFFF59E0B);

  final OrderService _orderService = OrderService();

  bool _isLoading = false;

  String formatRupiah(dynamic price) {
    final value = double.tryParse(price.toString()) ?? 0;

    final formatted = value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  Future<void> completePayment() async {
    final orderId = int.tryParse(widget.order['id'].toString());

    if (orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pesanan tidak valid.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final paidOrder = await _orderService.payOrder(orderId);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            order: paidOrder,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error
          .toString()
          .replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBankTransfer =
        widget.paymentMethod == 'bank_transfer';

    final orderId = widget.order['id'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: secondaryColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isBankTransfer
                        ? Icons.account_balance
                        : Icons.account_balance_wallet,
                    color: secondaryColor,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isBankTransfer
                      ? 'Transfer Bank'
                      : 'E-Wallet',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selesaikan pembayaran simulasi untuk menyelesaikan pesananmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(widget.order['total_price']),
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _buildSectionTitle(
            Icons.receipt_long_outlined,
            'Informasi Pembayaran',
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _detailRow(
                  'ID Pesanan',
                  '#$orderId',
                ),
                const SizedBox(height: 18),
                _detailRow(
                  'Metode Pembayaran',
                  isBankTransfer ? 'Transfer Bank' : 'E-Wallet',
                ),
                const SizedBox(height: 18),
                if (isBankTransfer) ...[
                  _detailRow(
                    'Bank',
                    'Bank LapakUMKM',
                  ),
                  const SizedBox(height: 18),
                  _detailRow(
                    'Nomor Virtual Account',
                    '8800$orderId',
                  ),
                ] else ...[
                  _detailRow(
                    'Penyedia',
                    'GoPay / DANA / OVO',
                  ),
                  const SizedBox(height: 18),
                  _detailRow(
                    'ID Pembayaran',
                    'EWALLET$orderId',
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFFDE68A),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Color(0xFFD97706),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ini adalah halaman simulasi pembayaran untuk keperluan demonstrasi aplikasi. Tidak ada uang yang benar-benar ditransfer.',
                    style: TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : completePayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    primaryColor.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 23,
                      height: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Bayar Sekarang',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    IconData icon,
    String title,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryColor,
          size: 21,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String title, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

// ======================================================
// HALAMAN PESANAN BERHASIL
// ======================================================

class OrderSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderSuccessScreen({
    super.key,
    required this.order,
  });

  static const Color primaryColor = Color(0xFF059669);

  String formatRupiah(dynamic price) {
    final value = double.tryParse(price.toString()) ?? 0;

    final formatted = value.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  String getPaymentMethod() {
    switch (order['payment_method']?.toString()) {
      case 'bank_transfer':
        return 'Transfer Bank';
      case 'e_wallet':
        return 'E-Wallet';
      case 'cod':
        return 'Cash on Delivery';
      default:
        return '-';
    }
  }

  String getPaymentStatus() {
    switch (order['payment_status']?.toString()) {
      case 'paid':
        return 'LUNAS';
      case 'failed':
        return 'GAGAL';
      case 'pending':
        return order['payment_method']?.toString() == 'cod'
            ? 'BAYAR SAAT DITERIMA'
            : 'MENUNGGU PEMBAYARAN';
      default:
        return 'MENUNGGU';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = order['payment_status']?.toString() == 'paid';
    final isCod = order['payment_method']?.toString() == 'cod';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: primaryColor,
                    size: 58,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Pesanan Berhasil!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  isPaid
                      ? 'Pembayaran berhasil diproses. Terima kasih telah berbelanja di LapakUMKM.'
                      : isCod
                          ? 'Pesanan berhasil dibuat. Silakan lakukan pembayaran ketika barang diterima.'
                          : 'Pesanan berhasil dibuat. Silakan selesaikan pembayaranmu.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 28),

                _detailRow(
                  'ID Pesanan',
                  '#${order['id']}',
                ),

                const SizedBox(height: 14),

                _detailRow(
                  'Total Pembayaran',
                  formatRupiah(order['total_price']),
                ),

                const SizedBox(height: 14),

                _detailRow(
                  'Metode Pembayaran',
                  getPaymentMethod(),
                ),

                const SizedBox(height: 14),

                _detailRow(
                  'Status Pembayaran',
                  getPaymentStatus(),
                ),

                const SizedBox(height: 14),

                _detailRow(
                  'Status Pesanan',
                  (order['status'] ?? 'pending')
                      .toString()
                      .toUpperCase(),
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? primaryColor.withValues(alpha: 0.08)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isPaid
                        ? 'Pembayaran telah dikonfirmasi oleh sistem.'
                        : isCod
                            ? 'Pembayaran dilakukan ketika pesanan sampai.'
                            : 'Pembayaran masih menunggu konfirmasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isPaid
                          ? primaryColor
                          : const Color(0xFF92400E),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil(
                        (route) => route.isFirst,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Kembali ke Beranda',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}