   import 'dart:io';

class PhotoMeta {
  final File file;
  final String title;
  final String yearMonth;

  PhotoMeta({required this.file, required this.title, required this.yearMonth});

  PhotoMeta copyWith({File? file, String? title, String? yearMonth}) {
    return PhotoMeta(
      file: file ?? this.file,
      title: title ?? this.title,
      yearMonth: yearMonth ?? this.yearMonth,
    );
  }
}
