import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/facility_provider.dart';
import '../widgets/facility_card.dart';
import '../models/medical_facility.dart';
import 'facility_detail_screen.dart';

class FacilityListScreen extends StatefulWidget {
  const FacilityListScreen({super.key});

  @override
  State<FacilityListScreen> createState() => _FacilityListScreenState();
}

class _FacilityListScreenState extends State<FacilityListScreen> with TickerProviderStateMixin {
  String? _permissionError;
  String? _locationError;
  Position? _currentPosition;
  String? _selectedCategory = 'all';
  bool _filterBy5km = false;
  bool _filterOpenNow = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _drawerIconController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
    _animationController.forward();

    _drawerIconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndRequestPermissions();
      _checkLocationPermission();
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _drawerIconController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkAndRequestPermissions() async {
    try {
      var locationStatus = await Permission.location.status;
      if (locationStatus.isDenied) {
        locationStatus = await Permission.location.request();
      }

      if (locationStatus.isPermanentlyDenied) {
        setState(() {
          _permissionError = 'La permission de localisation est définitivement refusée. Veuillez l\'activer dans les paramètres.';
        });
        return;
      }

      if (!locationStatus.isGranted) {
        setState(() {
          _permissionError = 'La permission de localisation est requise pour afficher les établissements.';
        });
        return;
      }

      var phoneStatus = await Permission.phone.status;
      if (phoneStatus.isDenied) {
        phoneStatus = await Permission.phone.request();
      }

      if (phoneStatus.isPermanentlyDenied) {
        setState(() {
          _permissionError = 'La permission d\'appels est définitivement refusée. Veuillez l\'activer dans les paramètres.';
        });
        return;
      }

      if (!phoneStatus.isGranted) {
        setState(() {
          _permissionError = 'La permission d\'appels est requise pour contacter les établissements.';
        });
        return;
      }

      final provider = context.read<FacilityProvider>();
      if (!provider.isLoading && provider.facilities.isEmpty) {
        provider.fetchFacilities();
      }
    } catch (e) {
      setState(() {
        _permissionError = 'Erreur lors de la gestion des permissions : $e';
      });
    }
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

  bool _isOpenNow(String hours) {
    // Logique simple pour check si ouvert (améliorer avec package comme opening_hours_parser)
    final now = DateTime.now();
    final day = now.weekday;
    // Assume hours format "Lun-Ven 8h-20h; Sam 9h-12h"
    // Implémenter parsing ici ou dans backend pour précision
    return true; // Placeholder, adapter
  }

  List<MedicalFacility> _filterFacilities(List<MedicalFacility> facilities) {
    List<MedicalFacility> filtered = facilities.where((fac) {
      if (_searchQuery.isNotEmpty) {
        return fac.name.toLowerCase().contains(_searchQuery) ||
            fac.address.toLowerCase().contains(_searchQuery);
      }
      return true;
    }).toList();

    if (_filterBy5km && _currentPosition != null) {
      filtered = filtered.where((fac) {
        final distance = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          fac.latitude,
          fac.longitude,
        );
        return distance <= 5000;
      }).toList();
    }

    if (_filterOpenNow) {
      filtered = filtered.where((fac) => _isOpenNow(fac.hours)).toList();
    }

    if (_currentPosition != null) {
      filtered.sort((a, b) {
        final distanceA = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          a.latitude,
          a.longitude,
        );
        final distanceB = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          b.latitude,
          b.longitude,
        );
        return distanceA.compareTo(distanceB);
      });
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FacilityProvider>();
    final filteredFacilities = _filterFacilities(provider.facilities);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text(
          'Établissements Médicaux',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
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
        leading: Builder(
          builder: (context) => IconButton(
            icon: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _drawerIconController,
              color: Colors.white,
            ),
            onPressed: () {
              if (_scaffoldKey.currentState!.isDrawerOpen) {
                _scaffoldKey.currentState!.closeDrawer();
                _drawerIconController.reverse();
              } else {
                _scaffoldKey.currentState!.openDrawer();
                _drawerIconController.forward();
              }
            },
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade700, Colors.red.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Filtrer les établissements',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choisissez un type ou un rayon',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(
              context,
              title: 'Tous',
              value: 'all',
              icon: Icons.all_inclusive,
              isSelected: _selectedCategory == 'all',
              onTap: () {
                setState(() {
                  _selectedCategory = 'all';
                  provider.filterByType(null);
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            _buildDrawerItem(
              context,
              title: 'Hôpitaux',
              value: 'hospital',
              icon: Icons.local_hospital,
              isSelected: _selectedCategory == 'hospital',
              onTap: () {
                setState(() {
                  _selectedCategory = 'hospital';
                  provider.filterByType('hospital');
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            _buildDrawerItem(
              context,
              title: 'Cliniques',
              value: 'clinic',
              icon: Icons.medical_services,
              isSelected: _selectedCategory == 'clinic',
              onTap: () {
                setState(() {
                  _selectedCategory = 'clinic';
                  provider.filterByType('clinic');
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            _buildDrawerItem(
              context,
              title: 'Pharmacies',
              value: 'pharmacy',
              icon: Icons.local_pharmacy,
              isSelected: _selectedCategory == 'pharmacy',
              onTap: () {
                setState(() {
                  _selectedCategory = 'pharmacy';
                  provider.filterByType('pharmacy');
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'À moins de 5 km',
                    style: TextStyle(fontSize: 16),
                  ),
                  Switch(
                    value: _filterBy5km,
                    onChanged: (value) {
                      setState(() {
                        _filterBy5km = value;
                      });
                      Navigator.pop(context);
                      _drawerIconController.reverse();
                    },
                    activeColor: Colors.red.shade700,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ouvert maintenant',
                    style: TextStyle(fontSize: 16),
                  ),
                  Switch(
                    value: _filterOpenNow,
                    onChanged: (value) {
                      setState(() {
                        _filterOpenNow = value;
                      });
                      Navigator.pop(context);
                      _drawerIconController.reverse();
                    },
                    activeColor: Colors.red.shade700,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AnimatedScale(
        scale: _fadeAnimation.value > 0.8 ? 1.0 : 1.1,
        duration: const Duration(milliseconds: 500),
        child: FloatingActionButton(
          onPressed: () {
            provider.fetchFacilities();
            _checkLocationPermission();
            _animationController.forward(from: 0);
          },
          backgroundColor: Colors.red.shade700,
          child: const Icon(Icons.refresh, color: Colors.white),
        ),
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher un établissement...',
                  prefixIcon: const Icon(Icons.search, color: Colors.red),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.red),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: _permissionError != null || _locationError != null
                  ? Center(
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _permissionError ?? _locationError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => openAppSettings(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Ouvrir les paramètres'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : provider.isLoading
                      ? Center(
                          child: SpinKitWave(
                            color: Colors.red.shade700,
                            size: 50.0,
                          ),
                        )
                      : provider.error != null
                          ? Center(
                              child: FadeTransition(
                                opacity: _fadeAnimation,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      provider.error!,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.red,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: provider.fetchFacilities,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red.shade700,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text('Réessayer'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : filteredFacilities.isEmpty
                              ? Center(
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: const Text(
                                      'Aucun établissement trouvé',
                                      style: TextStyle(fontSize: 16, color: Colors.grey),
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: filteredFacilities.length,
                                  itemBuilder: (context, index) {
                                    final fac = filteredFacilities[index];
                                    final distance = _currentPosition != null
                                        ? Geolocator.distanceBetween(
                                            _currentPosition!.latitude,
                                            _currentPosition!.longitude,
                                            fac.latitude,
                                            fac.longitude,
                                          ) / 1000
                                        : double.infinity;
                                    return FadeTransition(
                                      opacity: _fadeAnimation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.5),
                                          end: Offset.zero,
                                        ).animate(
                                          CurvedAnimation(
                                            parent: _animationController,
                                            curve: Curves.easeOut,
                                          ),
                                        ),
                                        child: FacilityCard(
                                          facility: fac,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => FacilityDetailScreen(facility: fac),
                                              ),
                                            );
                                          },
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                distance.isFinite ? '${distance.toStringAsFixed(1)} km' : 'N/A',
                                                style: TextStyle(color: Colors.grey.shade600),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                icon: const Icon(Icons.directions, color: Colors.green),
                                                onPressed: _currentPosition != null
                                                    ? () async {
                                                        final url = 'https://www.google.com/maps/dir/?api=1'
                                                            '&origin=${_currentPosition!.latitude},${_currentPosition!.longitude}'
                                                            '&destination=${fac.latitude},${fac.longitude}';
                                                        if (await canLaunchUrl(Uri.parse(url))) {
                                                          await launchUrl(Uri.parse(url));
                                                        } else {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(content: Text('Impossible d\'ouvrir Google Maps')),
                                                          );
                                                        }
                                                      }
                                                    : null,
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.phone, color: Colors.red),
                                                onPressed: () async {
                                                  final url = 'tel:${fac.phone}';
                                                  if (await canLaunchUrl(Uri.parse(url))) {
                                                    await launchUrl(Uri.parse(url));
                                                  } else {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text('Impossible d\'initier l\'appel')),
                                                    );
                                                  }
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isSelected ? Colors.red.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Icon(
            icon,
            color: isSelected ? Colors.red.shade700 : Colors.grey,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.red.shade700 : Colors.black,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}