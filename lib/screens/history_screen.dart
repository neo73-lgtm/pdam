import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/bill_model.dart';
import '../models/payment_model.dart';

class HistoryScreen extends StatefulWidget {
  final int houseId;

  const HistoryScreen({super.key, required this.houseId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<BillModel>? _bills;
  List<PaymentModel>? _payments;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      var bills = await SupabaseService.getBillsByHouseId(widget.houseId);
      var payments = await SupabaseService.getPaymentsByHouseId(widget.houseId);
      if (mounted) setState(() { _bills = bills; _payments = payments; _isLoading = false; });
    } catch (e) {
      if (mounted) {
        _showSnackbar('Gagal memuat data');
        setState(() => _isLoading = false);
      }
    }
  }

  PaymentModel? _findPaymentForBill(int billId) {
    return _payments?.where((p) => p.billId == billId).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1565C0)))
          : _bills!.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _loadData,
                  color: const Color(0xFF1565C0),
                  child: _buildList(),
                ),
    );
  }

  Widget _buildAppBar(String title) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF1565C0)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 20),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.receipt_long,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${_bills?.length ?? 0} tagihan',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A237E), Color(0xFF42A5F5)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.receipt_long_outlined,
                    size: 50, color: Colors.white.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Belum Ada Tagihan',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Riwayat tagihan akan muncul di sini',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 80,
          pinned: true,
          backgroundColor: const Color(0xFF1565C0),
          leading: const SizedBox.shrink(),
          flexibleSpace: FlexibleSpaceBar(
            background: _buildAppBar('History Tagihan'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildBillItem(_bills![index], index),
              childCount: _bills!.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBillItem(BillModel bill, int index) {
    final monthNames = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];

    bool isLunas = bill.status == 'lunas';
    bool isLatest = index == 0;
    var payment = _findPaymentForBill(bill.id!);
    bool hasPhoto = payment != null && payment.photoPath != null && payment.photoPath!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isLatest
              ? Border.all(color: const Color(0xFF1565C0), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _showBillDetail(bill, monthNames[bill.periodMonth],
                bill.periodYear, payment),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildDateBadge(
                      bill.periodMonth, monthNames[bill.periodMonth]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${monthNames[bill.periodMonth]} ${bill.periodYear}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Color(0xFF1A237E),
                              ),
                            ),
                            if (isLatest)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1565C0)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Terbaru',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1565C0),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _infoChip(
                                Icons.water_drop,
                                '${bill.usageM3.toStringAsFixed(1)} m\u00B3'),
                            const SizedBox(width: 8),
                            Text(
                              'Rp ${_formatRupiah(bill.totalAmount)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Color(0xFF1565C0),
                              ),
                            ),
                            if (hasPhoto) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.image,
                                  size: 14, color: Colors.grey[400]),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isLunas
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isLunas ? Icons.check_circle : Icons.schedule,
                          size: 14,
                          color: isLunas
                              ? const Color(0xFF43A047)
                              : const Color(0xFFF57F17),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isLunas ? 'LUNAS' : 'BELUM',
                          style: TextStyle(
                            color: isLunas
                                ? const Color(0xFF43A047)
                                : const Color(0xFFF57F17),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateBadge(int monthNum, String monthName) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          monthName.substring(0, 3),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
      ],
    );
  }

  void _showBillDetail(BillModel bill, String monthName, int year, PaymentModel? payment) {
    bool isLunas = bill.status == 'lunas';
    bool hasPhoto = payment != null && payment.photoPath != null && payment.photoPath!.isNotEmpty;
    String payDate = payment?.createdAt ?? '';
    String formattedDate = '';
    if (payDate.isNotEmpty) {
      try {
        var dt = DateTime.parse(payDate);
        formattedDate =
            '${dt.day} ${['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'][dt.month]} ${dt.year}';
      } catch (_) {
        formattedDate = payDate;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A237E), Color(0xFF0D47A1)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.water_drop,
                            color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PDAM',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 1.2)),
                          Text('NOTA PEMBAYARAN',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5)),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isLunas
                              ? const Color(0xFF43A047).withValues(alpha: 0.2)
                              : const Color(0xFFF57F17).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isLunas
                                ? const Color(0xFF43A047).withValues(alpha: 0.5)
                                : const Color(0xFFF57F17).withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLunas
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              size: 14,
                              color: isLunas
                                  ? const Color(0xFF43A047)
                                  : const Color(0xFFF57F17),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isLunas ? 'LUNAS' : 'BELUM',
                              style: TextStyle(
                                color: isLunas
                                    ? const Color(0xFF43A047)
                                    : const Color(0xFFF57F17),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _receiptSection(
                      'PERIODE TAGIHAN',
                      '$monthName $year',
                      Icons.calendar_month,
                    ),
                    const SizedBox(height: 20),
                    _receiptDivider(),
                    const SizedBox(height: 20),
                    _receiptSectionTitle('DATA PELANGGAN'),
                    const SizedBox(height: 12),
                    _receiptInfoRow('Nama', payment?.ownerName ?? '—'),
                    _receiptInfoRow('ID Rumah', payment?.houseNumber ?? '—'),
                    if (payment?.address != null && payment!.address!.isNotEmpty)
                      _receiptInfoRow('Alamat', payment.address!),
                    const SizedBox(height: 20),
                    _receiptDivider(),
                    const SizedBox(height: 20),
                    _receiptSectionTitle('RINCIAN PEMAKAIAN'),
                    const SizedBox(height: 12),
                    _receiptTableRow('Meter Sebelumnya',
                        '${(payment?.prevMeter ?? bill.prevMeter).toStringAsFixed(1)} m\u00B3'),
                    _receiptTableRow('Meter Saat Ini',
                        '${(payment?.currMeter ?? bill.currMeter).toStringAsFixed(1)} m\u00B3'),
                    _receiptTableRow('Total Pemakaian',
                        '${bill.usageM3.toStringAsFixed(1)} m\u00B3',
                        isBold: true),
                    const SizedBox(height: 20),
                    _receiptDivider(),
                    const SizedBox(height: 20),
                    _receiptSectionTitle('PEMBAYARAN'),
                    const SizedBox(height: 12),
                    if (formattedDate.isNotEmpty)
                      _receiptInfoRow('Tanggal Bayar', formattedDate),
                    _receiptInfoRow(
                        'Metode', payment?.methodLabel ?? '—'),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFF43A047)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.receipt,
                                color: Color(0xFF43A047), size: 24),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TOTAL BAYAR',
                                  style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1)),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${_formatRupiah(bill.totalAmount)}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1B5E20),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (hasPhoto) ...[
                      const SizedBox(height: 20),
                      _receiptDivider(),
                      const SizedBox(height: 20),
                      _receiptSectionTitle('BUKTI FOTO'),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _buildPhotoWidget(payment.photoPath!),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Terima kasih atas pembayaran Anda',
                          style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoWidget(String photoPath) {
    if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
      return Image.network(
        photoPath,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            color: Colors.grey[100],
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (_, _, _) => Container(
          color: Colors.grey[100],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image_outlined,
                  size: 36, color: Colors.grey[400]),
              const SizedBox(height: 4),
              Text('Gambar tidak ditemukan',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            ],
          ),
        ),
      );
    }
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Icon(Icons.image, size: 36, color: Colors.grey[400]),
      ),
    );
  }

  Widget _receiptSection(String title, String value, IconData icon) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1)),
            Text(value,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A237E))),
          ],
        ),
      ],
    );
  }

  Widget _receiptSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                color: Colors.grey[600],
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8)),
      ],
    );
  }

  Widget _receiptInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF1A237E))),
          ),
        ],
      ),
    );
  }

  Widget _receiptTableRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              )),
          Text(value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                fontSize: 13,
                color: isBold
                    ? const Color(0xFF1565C0)
                    : const Color(0xFF1A237E),
              )),
        ],
      ),
    );
  }

  Widget _receiptDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: Colors.grey[200])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.water_drop, size: 14, color: Colors.grey[300]),
        ),
        Expanded(child: Container(height: 1, color: Colors.grey[200])),
      ],
    );
  }

  String _formatRupiah(double amount) {
    String str = amount.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      count++;
      result = str[i] + result;
      if (count % 3 == 0 && i != 0) {
        result = '.$result';
      }
    }
    return result;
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
}
