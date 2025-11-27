import 'package:flutter/material.dart';
import '../models/medical_facility.dart';

class FacilityCard extends StatelessWidget {
  final MedicalFacility facility;
  final VoidCallback? onTap;
  final Widget? trailing;

  const FacilityCard({
    super.key,
    required this.facility,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Icon(
          facility.type == 'hospital'
              ? Icons.local_hospital
              : facility.type == 'clinic'
                  ? Icons.medical_services
                  : Icons.local_pharmacy,
          color: Colors.red.shade700,
          size: 30,
        ),
        title: Text(
          facility.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          facility.address,
          style: TextStyle(color: Colors.grey.shade600),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
} 