import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/medical_facility.dart';
import '../providers/facility_provider.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';
import '../main.dart';

class FacilityDetailScreen extends StatefulWidget {
  final MedicalFacility facility;
  final Position? currentPosition;

  const FacilityDetailScreen({
    super.key,
    required this.facility,
    this.currentPosition,
  });

  @override
  State<FacilityDetailScreen> createState() => _FacilityDetailScreenState();
}

class _FacilityDetailScreenState extends State<FacilityDetailScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  String? _locationError;
  Position? _currentPosition;
  bool _visitConfirmed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();

    _currentPosition = widget.currentPosition;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<FacilityProvider>().logInteraction(widget.facility.id);
      try {
        await ApiService(userId: userId).logInteraction('map_view', resourceType: 'map');
        await HiveService().logInteraction('map_view');
      } catch (e) {
        await HiveService().logInteraction('map_view');
      }
      if (_currentPosition == null) {
        _checkLocationPermission();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkLocationPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Les services de localisation sont désactivés. Veuillez les activer.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'La permission de localisation est définitivement refusée. Veuillez l\'activer dans les paramètres.';
        });
        return;
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        _currentPosition = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _locationError = null;
        });
      }
    } catch (e) {
      setState(() {
        _locationError = 'Erreur lors de l\'obtention de la localisation : $e';
      });
    }
  }

  Future<void> _openDirections() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_locationError ?? 'Position actuelle non disponible')),
      );
      return;
    }

    final url = 'https://www.google.com/maps/dir/?api=1'
        '&origin=${_currentPosition!.latitude},${_currentPosition!.longitude}'
        '&destination=${widget.facility.latitude},${widget.facility.longitude}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir Google Maps')),
      );
    }
  }

  Future<void> _confirmVisit() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_locationError ?? 'Position actuelle non disponible')),
      );
      return;
    }

    try {
      await context.read<FacilityProvider>().confirmVisit(
            widget.facility.id,
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          );
      setState(() {
        _visitConfirmed = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visite confirmée avec succès')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la confirmation: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final distance = _currentPosition != null
        ? Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            widget.facility.latitude,
            widget.facility.longitude,
          ) / 1000
        : double.infinity;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.facility.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade700, Colors.red.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AnimatedScale(
            scale: _fadeAnimation.value > 0.8 ? 1.0 : 1.1,
            duration: const Duration(milliseconds: 500),
            child: FloatingActionButton(
              onPressed: () async {
                final url = 'tel:${widget.facility.phone}';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Impossible d\'initier l\'appel')),
                  );
                }
              },
              backgroundColor: Colors.red.shade700,
              child: const Icon(Icons.phone, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedScale(
            scale: _fadeAnimation.value > 0.8 ? 1.0 : 1.1,
            duration: const Duration(milliseconds: 500),
            child: FloatingActionButton(
              onPressed: _openDirections,
              backgroundColor: Colors.green.shade700,
              child: const Icon(Icons.directions, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedScale(
            scale: _fadeAnimation.value > 0.8 ? 1.0 : 1.1,
            duration: const Duration(milliseconds: 500),
            child: FloatingActionButton(
              onPressed: _visitConfirmed ? null : _confirmVisit,
              backgroundColor: _visitConfirmed ? Colors.grey : Colors.orange.shade700,
              child: Icon(
                _visitConfirmed ? Icons.check_circle : Icons.verified,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.4,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(widget.facility.latitude, widget.facility.longitude),
                    initialZoom: 15,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(widget.facility.latitude, widget.facility.longitude),
                          width: 40,
                          height: 40,
                          child: SvgPicture.asset(
                            'assets/icons/pin.svg',
                            width: 40,
                            height: 40,
                            colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              widget.facility.type == 'hospital'
                                  ? Icons.local_hospital
                                  : widget.facility.type == 'clinic'
                                      ? Icons.medical_services
                                      : Icons.local_pharmacy,
                              color: Colors.red.shade700,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.facility.type == 'hospital'
                                  ? 'Hôpital'
                                  : widget.facility.type == 'clinic'
                                      ? 'Clinique'
                                      : 'Pharmacie',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          icon: Icons.place,
                          label: 'Adresse',
                          value: widget.facility.address,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          icon: Icons.phone,
                          label: 'Téléphone',
                          value: widget.facility.phone,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          icon: Icons.access_time,
                          label: 'Horaires',
                          value: widget.facility.hours,
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          icon: Icons.directions,
                          label: 'Distance',
                          value: distance.isFinite ? '${distance.toStringAsFixed(1)} km' : 'N/A',
                        ),
                        if (_locationError != null) ...[
                          const SizedBox(height: 16),
                          Column(
                            children: [
                              Text(
                                _locationError!,
                                style: const TextStyle(color: Colors.red, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () => openAppSettings(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Ouvrir les paramètres'),
                              ),
                            ],
                          ),
                        ],
                        if (_visitConfirmed) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Visite confirmée !',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.red.shade700, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Poppins',
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}