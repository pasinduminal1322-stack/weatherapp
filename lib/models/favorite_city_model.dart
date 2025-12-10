class FavoriteCityModel {
  final String id;
  final String cityName;
  final String country;
  final double latitude;
  final double longitude;
  final DateTime addedDate;
  final bool isFavorite;

  FavoriteCityModel({
    required this.id,
    required this.cityName,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.addedDate,
    this.isFavorite = true,
  });

  factory FavoriteCityModel.fromJson(Map<String, dynamic> json) {
    return FavoriteCityModel(
      id: json['id'] ?? '',
      cityName: json['cityName'] ?? 'Unknown',
      country: json['country'] ?? 'Unknown',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      addedDate: DateTime.parse(
        json['addedDate'] ?? DateTime.now().toIso8601String(),
      ),
      isFavorite: json['isFavorite'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'addedDate': addedDate.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  FavoriteCityModel copyWith({
    String? id,
    String? cityName,
    String? country,
    double? latitude,
    double? longitude,
    DateTime? addedDate,
    bool? isFavorite,
  }) {
    return FavoriteCityModel(
      id: id ?? this.id,
      cityName: cityName ?? this.cityName,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      addedDate: addedDate ?? this.addedDate,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  String toString() => 'FavoriteCityModel($cityName, $country)';
}
