import 'package:flutter/material.dart';
import '../../../core/api_config.dart';
import '../../../core/theme/app_colors.dart';

/// Agenda pop-up store / event di luar negeri.
class PopupEvent {
  const PopupEvent({
    this.id,
    required this.city,
    required this.country,
    required this.category,
    required this.title,
    required this.dateLabel,
    required this.chipColor,
    required this.artSeed,
    this.lanterns = false,
    this.image,
  });

  final int? id;
  final String city;
  final String country;
  final String category;
  final String title;
  final String dateLabel;
  final Color chipColor;

  /// Seed untuk ilustrasi latar bawaan (dipakai bila [image] kosong).
  final int artSeed;
  final bool lanterns;

  /// Foto latar kartu. Isi dengan `AssetImage('assets/...')` atau `NetworkImage(...)`.
  final ImageProvider? image;

  factory PopupEvent.fromJson(Map<String, dynamic> json, {int index = 0}) {
    final palette = [
      AppColors.lime,
      AppColors.salmon,
      AppColors.lavenderChip,
    ];
    final color = palette[index % palette.length];

    ImageProvider? eventImage;
    final rawImage = json['image_url'] ?? json['image'];
    if (rawImage != null && rawImage.toString().isNotEmpty) {
      final path = rawImage.toString();
      final fullUrl = path.startsWith('http')
          ? path
          : '${ApiConfig.baseUrl.replaceFirst('/api', '')}/storage/$path';
      eventImage = NetworkImage(fullUrl);
    }

    return PopupEvent(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      city: (json['city'] ?? 'TOKYO').toString().toUpperCase(),
      country: (json['country'] ?? 'Jepang').toString(),
      category: (json['category'] ?? 'POP-UP STORE').toString().toUpperCase(),
      title: (json['title'] ?? 'Pop-up Event').toString(),
      dateLabel: (json['date_label'] ?? json['date'] ?? 'Coming soon').toString(),
      chipColor: color,
      artSeed: index % 2 == 0 ? 3 : 7,
      lanterns: index % 2 == 1,
      image: eventImage,
    );
  }
}