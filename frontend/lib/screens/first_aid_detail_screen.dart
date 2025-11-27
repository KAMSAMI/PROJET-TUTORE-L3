import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/first_aid_provider.dart';
import '../models/first_aid_instruction.dart';

class FirstAidDetailScreen extends StatelessWidget {
  final FirstAidInstruction instruction;
  
  const FirstAidDetailScreen({super.key, required this.instruction});

  /// Formate la description pour séparer les étapes numérotées
  String _formatDescription(String description) {
    if (description.isEmpty) return 'Aucune description disponible';
    
    // Remplace les patterns "numéro." par "numéro." + saut de ligne
    // Regex pour détecter : 1. 2. 3. etc.
    return description.replaceAllMapped(
      RegExp(r'(\d+\.\s)'),
      (match) => '\n${match.group(0)}',
    ).trim();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<FirstAidProvider>().logInteraction(resourceId: instruction.id);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (instruction.title.isNotEmpty ? instruction.title : 'Instruction sans titre'),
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
              colors: [Colors.green.shade700, Colors.green.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        color: Colors.grey.shade100,
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (instruction.title.isNotEmpty ? instruction.title : 'Instruction sans titre'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 16),
              if (instruction.imageUrl != null && instruction.imageUrl!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    instruction.imageUrl!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Column(
                        children: [
                          Icon(Icons.error, size: 50, color: Colors.red),
                          Text(
                            'Impossible de charger l\'image',
                            style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
                          ),
                        ],
                      );
                    },
                  ),
                )
              else
                const Text(
                  'Aucune image disponible',
                  style: TextStyle(fontFamily: 'Poppins', color: Colors.grey),
                ),
              const SizedBox(height: 16),
              Text(
                _formatDescription(instruction.description),
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'Poppins',
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}