class Place {
  final int? id;
  final String title;
  final String location;
  final String description;
  final String image;
  final String country;

  Place({
    this.id,
    required this.title,
    required this.location,
    required this.description,
    required this.image,
    required this.country,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'location': location,
        'description': description,
        'image': image,
        'country': country,
      };

  factory Place.fromMap(Map<String, dynamic> map) => Place(
        id: map['id'],
        title: map['title'],
        location: map['location'],
        description: map['description'],
        image: map['image'],
        country: map['country'],
      );
}
