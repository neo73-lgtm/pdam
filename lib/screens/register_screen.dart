import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong2;
import 'package:flutter_map/flutter_map.dart';
import '../services/auth_service.dart';
import 'warga_dashboard.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _waController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _gettingLocation = false;

  double? _latitude;
  double? _longitude;
  final _mapController = MapController();

  String? _locationError;

  void _register() async {
    if (_nameController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _waController.text.isEmpty ||
        _addressController.text.isEmpty) {
      _showSnackbar('Semua field harus diisi');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackbar('Password tidak cocok');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showSnackbar('Password minimal 6 karakter');
      return;
    }

    setState(() => _isLoading = true);

    try {
      var result = await AuthService.register({
        'name': _nameController.text.trim(),
        'username': _usernameController.text.trim(),
        'password': _passwordController.text.trim(),
        'role': 'warga',
        'no_wa': _waController.text.trim(),
        'address': _addressController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
      });

      if (!mounted) return;

      if (result['status'] == 'ok') {
        AuthService.currentUser = result['user'];
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WargaDashboard()),
        );
      } else {
        _showSnackbar(result['message']);
      }
    } catch (e) {
      _showSnackbar('Gagal: ${e.toString()}');
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _gettingLocation = true;
      _locationError = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Aktifkan lokasi perangkat';
          _gettingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Izin lokasi ditolak';
            _gettingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Izin lokasi ditolak permanen. Izinkan di pengaturan.';
          _gettingLocation = false;
        });
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      var wasLocated = _latitude != null;
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
        _gettingLocation = false;
        _locationError = null;
      });

      if (wasLocated) {
        _mapController.move(
          latlong2.LatLng(pos.latitude, pos.longitude),
          16.0,
        );
      }
    } catch (e) {
      setState(() {
        _locationError = 'Gagal mendapat lokasi: ${e.toString().length > 50 ? e.toString().substring(0, 50) : e.toString()}';
        _gettingLocation = false;
      });
    }
  }

  void _onMapTap(dynamic tapPosition, latlong2.LatLng point) {
    setState(() {
      _latitude = point.latitude;
      _longitude = point.longitude;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A237E),
              Color(0xFF0D47A1),
              Color(0xFF42A5F5),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daftar Warga',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Isi data diri untuk mendaftar',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 28),
                        _buildLabel('Nama Lengkap'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _nameController,
                          icon: Icons.person_outline,
                          hint: 'Masukkan nama lengkap',
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('Username'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _usernameController,
                          icon: Icons.badge_outlined,
                          hint: 'Masukkan username',
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('Password'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _passwordController,
                          icon: Icons.lock_outline,
                          hint: 'Minimal 6 karakter',
                          obscure: _obscurePassword,
                          toggleObscure: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('Konfirmasi Password'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _confirmPasswordController,
                          icon: Icons.lock_outline,
                          hint: 'Ulangi password',
                          obscure: _obscureConfirm,
                          toggleObscure: () =>
                              setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('No. WhatsApp'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _waController,
                          icon: Icons.phone_android_outlined,
                          hint: 'Contoh: 08123456789',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('Alamat'),
                        const SizedBox(height: 8),
                        _buildField(
                          controller: _addressController,
                          icon: Icons.location_on_outlined,
                          hint: 'Masukkan alamat lengkap',
                          maxLines: 3,
                        ),
                        const SizedBox(height: 18),
                        _buildLabel('Lokasi Rumah (di peta)'),
                        const SizedBox(height: 8),
                        _buildMapPicker(),
                        const SizedBox(height: 28),
                        _buildRegisterButton(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.water_drop, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A237E),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool obscure = false,
    VoidCallback? toggleObscure,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue[600], size: 22),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey[500],
                  size: 22,
                ),
                onPressed: toggleObscure,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
        ),
      ),
    );
  }

  Widget _buildMapPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _gettingLocation ? null : _getCurrentLocation,
                icon: _gettingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location, size: 18),
                label: Text(
                    _latitude != null ? 'Lokasi Didapatkan' : 'Dapatkan Lokasi Saya'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _latitude != null
                      ? const Color(0xFF43A047)
                      : const Color(0xFF1565C0),
                  side: BorderSide(
                    color: _latitude != null
                        ? const Color(0xFF43A047)
                        : const Color(0xFF1565C0),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        if (_locationError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _locationError!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        if (_latitude != null && _longitude != null) ...[
          const SizedBox(height: 8),
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[300]!),
            ),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: latlong2.LatLng(_latitude!, _longitude!),
                initialZoom: 16.0,
                onTap: _onMapTap,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.pdam.pdam1',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: latlong2.LatLng(_latitude!, _longitude!),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Color(0xFFEF5350),
                        size: 36,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${_latitude!.toStringAsFixed(6)}, ${_longitude!.toStringAsFixed(6)}',
              style: TextStyle(color: Colors.grey[500], fontSize: 11),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue[700]!.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _register,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_add, color: Colors.white, size: 22),
                    SizedBox(width: 8),
                    Text('Daftar Sekarang',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _waController.dispose();
    _addressController.dispose();
    _mapController.dispose();
    super.dispose();
  }
}
