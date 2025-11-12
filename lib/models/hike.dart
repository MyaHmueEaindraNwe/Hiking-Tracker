class Hike {
  final int? id;
  final String name;
  final String location;
  final DateTime date;
  final bool parkingAvailable;
  final double length; 
  final String difficulty; 
  final String? description;
  final String? imagePath; 
  final String? weatherCondition; 
  final String? recommendedGear; 

  Hike({
    this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.parkingAvailable,
    required this.length,
    required this.difficulty,
    this.description,
    this.imagePath,
    this.weatherCondition,
    this.recommendedGear,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date.toIso8601String(),
      'parkingAvailable': parkingAvailable ? 1 : 0,
      'length': length,
      'difficulty': difficulty,
      'description': description,
      'imagePath': imagePath,
      'weatherCondition': weatherCondition,
      'recommendedGear': recommendedGear,
    };
  }

  factory Hike.fromMap(Map<String, dynamic> map) {
    return Hike(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: DateTime.parse(map['date']),
      parkingAvailable: map['parkingAvailable'] == 1,
      length: map['length'],
      difficulty: map['difficulty'],
      description: map['description'],
      imagePath: map['imagePath'],
      weatherCondition: map['weatherCondition'],
      recommendedGear: map['recommendedGear'],
    );
  }
}