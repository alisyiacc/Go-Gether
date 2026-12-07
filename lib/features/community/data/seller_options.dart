import '../../../core/constants/country_options.dart';

/// Pilihan pada formulir pendaftaran calon seller.
/// Tambah / ubah pilihan cukup di dua list ini.
class SellerOptions {
  SellerOptions._();

  static const List<String> categories = [
    'Manhwa',
    'Manhua',
    'Manga',
    'Anime',
    'Lakorn',
    'Donghua',
  ];

  /// Negara: lihat lib/core/constants/country_options.dart.
  static const List<String> countries = kCountryOptions;

  /// Usia minimal calon seller.
  static const int minAge = 18;
}
