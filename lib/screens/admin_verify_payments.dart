import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/photo_service.dart';
import '../services/supabase_service.dart';
import '../models/payment_model.dart';

class AdminVerifyPayments extends StatefulWidget {
  const AdminVerifyPayments({super.key});

  @override
  State<AdminVerifyPayments> createState() => _AdminVerifyPaymentsState();
}

class _AdminVerifyPaymentsState extends State<AdminVerifyPayments> {
  List<PaymentModel>? _payments;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    try {
      _payments = await SupabaseService.getPendingPayments();
    } catch (e) {
      _payments = [];
      if (mounted) _showSnackbar('Gagal memuat pembayaran: ${e.toString().length > 100 ? e.toString().substring(0, 100) : e.toString()}');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1565C0)))
          : RefreshIndicator(
              onRefresh: _loadPayments,
              color: const Color(0xFF1565C0),
              child: _buildContent(),
            ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        _buildHeader(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),
              if (_payments == null || _payments!.isEmpty) _buildEmpty(),
              ...(_payments ?? []).map((p) => _buildPaymentCard(p)),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: const Color(0xFF1565C0),
      leading: const SizedBox.shrink(),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A237E),
                Color(0xFF0D47A1),
                Color(0xFF1565C0),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.verified_outlined,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Verifikasi Pembayaran',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      Text(
                        '${_payments?.length ?? 0} menunggu',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(PaymentModel payment) {
    final monthNames = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(Icons.payment, color: Color(0xFFF57F17), size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.ownerName ?? '—',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        Text(
                          payment.houseNumber ?? '—',
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        if (payment.noWa != null && payment.noWa!.isNotEmpty)
                          Text(
                            'WA: ${payment.noWa}',
                            style: const TextStyle(
                                color: Color(0xFF43A047),
                                fontSize: 11,
                                fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          payment.paymentMethod == 'qris'
                              ? Icons.qr_code
                              : Icons.money,
                          size: 14,
                          color: const Color(0xFFF57F17)),
                      const SizedBox(width: 4),
                      Text(payment.methodLabel,
                          style: const TextStyle(
                              color: Color(0xFFF57F17),
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _infoChip(Icons.water_drop,
                    '${payment.usageM3?.toStringAsFixed(1) ?? '0'} m\u00B3'),
                const SizedBox(width: 12),
                _infoChip(
                    Icons.calendar_today,
                    '${monthNames[payment.periodMonth ?? 1]} ${payment.periodYear ?? ''}'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${_formatRupiah(payment.totalAmount ?? 0)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: Color(0xFF1565C0),
              ),
            ),
            const SizedBox(height: 12),
            if (payment.paymentMethod == 'tunai')
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: () => _verifyTunai(payment),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Verifikasi', style: TextStyle(fontSize: 13)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF43A047),
                          side: const BorderSide(color: Color(0xFF43A047)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: () => _verifyWithPhoto(payment),
                        icon: const Icon(Icons.camera_alt, size: 18),
                        label: const Text('Ambil Foto', style: TextStyle(fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF43A047),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _verifyQris(payment),
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('Verifikasi QRIS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline,
                size: 40, color: Color(0xFF43A047)),
          ),
          const SizedBox(height: 20),
          const Text(
            'Semua Pembayaran Terverifikasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tidak ada pembayaran yang perlu diverifikasi',
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Future<void> _verifyTunai(PaymentModel payment) async {
    _showConfirmDialog(payment, null);
  }

  Future<void> _verifyWithPhoto(PaymentModel payment) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);

    if (picked == null) return;
    if (!mounted) return;

    _showConfirmDialog(payment, picked.path);
  }

  void _showConfirmDialog(PaymentModel payment, String? photoPath) {
    bool isLoading = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                else ...[
                  Icon(
                    photoPath != null ? Icons.camera_alt : Icons.check_circle,
                    color: const Color(0xFF43A047),
                    size: 52,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Verifikasi Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A237E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    photoPath != null
                        ? 'Foto bukti akan dikirim ke server'
                        : 'Verifikasi tanpa foto bukti',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
            actions: isLoading
                ? []
                : [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        setDialogState(() => isLoading = true);
                        String? dbPhotoPath;
                        bool uploadFailed = false;

                        if (photoPath != null) {
                          dbPhotoPath = await PhotoService.compressAndUpload(photoPath);
                          if (dbPhotoPath == null) uploadFailed = true;
                        }

                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);

                        await SupabaseService.verifyPayment(
                          payment.id!,
                          payment.billId,
                          dbPhotoPath,
                          AuthService.currentUser!.id!,
                        );
                        _loadPayments();
                        if (uploadFailed) {
                          _showSnackbar('${payment.ownerName} diverifikasi! (Foto gagal diupload)');
                        } else {
                          _showSnackbar('Pembayaran ${payment.ownerName} diverifikasi!');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Verifikasi'),
                    ),
                  ],
          );
        },
      ),
    );
  }

  Future<void> _verifyQris(PaymentModel payment) async {
    _showConfirmDialog(payment, null);
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatRupiah(double amount) {
    String str = amount.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      count++;
      result = str[i] + result;
      if (count % 3 == 0 && i != 0) result = '.$result';
    }
    return result;
  }
}
