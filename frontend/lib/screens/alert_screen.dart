import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/alert_provider.dart';
import '../models/emergency_alert.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  String? _selectedType;
  Position? _currentPosition;
  String? _locationError;
  bool _isSending = false;
  String? _alertId;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  Future<void> _checkLocationPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Les services de localisation sont désactivés.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Permission refusée définitivement.';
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
        _locationError = 'Erreur localisation: $e';
      });
    }
  }

  Future<void> _sendAlert() async {
    if (_selectedType == null || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sélectionnez un type et activez la localisation')),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await context.read<AlertProvider>().sendAlert(
            _selectedType!,
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          );
      _alertId = context.read<AlertProvider>().currentAlert?.id;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alerte envoyée ! Suivez le statut.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }

    setState(() {
      _isSending = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlertProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Alerter les Urgences',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade700, Colors.orange.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedType,
              hint: const Text('Type d\'urgence'),
              items: [
                const DropdownMenuItem(value: 'cardiac', child: Text('Arrêt cardiaque')),
                const DropdownMenuItem(value: 'bleeding', child: Text('Saignement grave')),
                const DropdownMenuItem(value: 'accident', child: Text('Accident')),
                // Ajouter plus
              ],
              onChanged: (value) => setState(() => _selectedType = value),
            ),
            const SizedBox(height: 16),
            if (_locationError != null)
              Text(_locationError!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isSending ? null : _sendAlert,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700),
              child: _isSending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Envoyer Alerte'),
            ),
            if (_alertId != null) ...[
              const SizedBox(height: 32),
              const Text('Statut de l\'alerte :'),
              StreamBuilder<EmergencyAlert>(
                stream: provider.getAlertStatusStream(_alertId!),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Text('Erreur: ${snapshot.error}');
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return Text(
                    snapshot.data!.status.toUpperCase(),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}