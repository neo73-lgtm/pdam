import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong2;
import 'package:flutter_map/flutter_map.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _waController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isSaving = false;
  bool _gettingLocation = false;

  double? _latitude;
  double? _longitude;
  final _mapController = MapController();

  String? _locationError;

  UserModel? get _user => AuthService.currentUser;

  @override
  void initState() {
    super.initState();
    if (_user != null) {
      _nameController.text = _user!.name;
      _waController.text = _user!.noWa ?? '';
      _addressController.text = _user!.address ?? '';
      _latitude = _user!.latitude;
      _longitude = _user!.longitude;
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnackbar('Nama harus diisi');
      return;
    }

    setState(() => _isSaving = true);

    try {
      Map<String, dynamic> data = {
        'name': _nameController.text.trim(),
        'no_wa': _waController.text.trim(),
        'address': _addressController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
      };

      var result = await AuthService.updateProfile(_user!.id!, data);

      if (!mounted) return;

      if (result == 'ok') {
        _showSnackbar('Profil berhasil diperbarui');
        Navigator.pop(context, true);
      } else {
        _showSnackbar('Gagal: $result');
      }
    } catch (e) {
      _showSnackbar('Gagal: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e.toString()}');
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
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
        _locationError = 'Gagal mendapat lokasi';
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
      backgroundColor: const Color(0xFFF0F4F8),
      body: SafeArea(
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
                        'Edit Profil',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Perbarui data diri Anda',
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
                      _buildSaveButton(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A237E),
            Color(0xFF0D47A1),
            Color(0xFF42A5F5),
          ],
        ),
      ),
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
            child: const Icon(Icons.person_outline, color: Colors.white, size: 22),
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
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue[600], size: 22),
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

  Widget _buildSaveButton() {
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
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isSaving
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
                    Icon(Icons.save_outlined, color: Colors.white, size: 22),
                    SizedBox(width: 8),
                    Text('Simpan Perubahan',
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
    _waController.dispose();
    _addressController.dispose();
    _mapController.dispose();
    super.dispose();
  }
}
