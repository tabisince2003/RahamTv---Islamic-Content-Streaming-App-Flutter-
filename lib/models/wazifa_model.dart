class WazifaModel {
  final int id;
  final String title;
  final String arabicText;
  final String pronunciation;
  final String translation;
  final String category;

  const WazifaModel({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.pronunciation,
    required this.translation,
    required this.category,
  });
}
