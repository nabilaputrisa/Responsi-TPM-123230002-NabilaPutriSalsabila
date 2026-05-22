// Ganti dari 'House' menjadi 'HouseModel'
class HouseModel {
  final String house;
  final String founder;
  final List<String> colors;
  final String animal;
  final String image;

  HouseModel({
    required this.house,
    required this.founder,
    required this.colors,
    required this.animal,
    required this.image,
  });

  factory HouseModel.fromJson(Map<String, dynamic> json) {
    return HouseModel(
      house: json['house'] ?? '',
      founder: json['founder'] ?? '',
      colors: json['colors'] != null ? List<String>.from(json['colors']) : [],
      animal: json['animal'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
