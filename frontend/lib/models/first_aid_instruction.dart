class FirstAidInstruction {
  final String id;
  final String title;
  final String description;
  final String category; // e.g., "cardiac", "bleeding"
  final String? imageUrl; // peut être null

  FirstAidInstruction({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.imageUrl,
  });

  factory FirstAidInstruction.fromMap(Map<String, dynamic> map) {
    return FirstAidInstruction(
      id: map['id']?.toString() ?? '', // évite null
      title: map['title'] ?? 'Sans titre',
      description: map['description'] ?? 'Pas de description',
      category: map['category'] ?? 'general',
      imageUrl: map['image_url'], // peut rester null
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'image_url': imageUrl,
    };
  }
}