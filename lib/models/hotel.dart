class Hotel {
  final int? id;
  final String title;
  final String city;
  final String country;
  final String mainPhoto;

  Hotel({
    this.id,
    required this.title,
    required this.city,
    required this.country,
    required this.mainPhoto,
  });

  factory Hotel.fromMap(Map<String, dynamic> map) {
    return Hotel(
      id: map['id'] as int?,
      title: map['title'] as String,
      city: map['city'] as String,
      country: map['country'] as String,
      mainPhoto: map['main_photo'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'city': city,
      'country': country,
      'main_photo': mainPhoto,
    };
  }
}
