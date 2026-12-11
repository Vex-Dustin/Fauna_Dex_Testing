class Animal {
  final String id;
  final String name;
  final String scientificName;
  final String category;
  final String habitat;
  final String origin;
  final String conservationStatus;
  final String description;
  final String funFact;
  final String image;

  const Animal({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.category,
    required this.habitat,
    required this.origin,
    required this.conservationStatus,
    required this.description,
    required this.funFact,
    required this.image,
  });

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'] as String,
      name: json['name'] as String,
      scientificName: json['scientificName'] as String,
      category: json['category'] as String,
      habitat: json['habitat'] as String,
      origin: json['origin'] as String,
      conservationStatus: json['conservationStatus'] as String,
      description: json['description'] as String,
      funFact: json['funFact'] as String,
      image: json['image'] as String,
    );
  }
}