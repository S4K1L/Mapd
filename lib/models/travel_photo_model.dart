class TravelPhoto {
  final int id;           // photo id
  final int recordId;     // travel record id
  final String country;   // e.g. "bd"
  final String imageUrl;  // absolute URL
  final String title;     // caption
  final int month;
  final int year;

  TravelPhoto({
    required this.id,
    required this.recordId,
    required this.country,
    required this.imageUrl,
    required this.title,
    required this.month,
    required this.year,
  });
}
