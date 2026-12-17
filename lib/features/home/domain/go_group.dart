import 'package:flutter/material.dart';
import '../../../core/api_config.dart';
import '../../../core/theme/app_colors.dart';

/// Grup GO (Group Order) yang dikelola seorang seller.
class GoGroup {
  const GoGroup({
    this.id,
    required this.rank,
    required this.initials,
    required this.avatarColor,
    required this.name,
    required this.category,
    required this.country,
    required this.members,
    required this.rating,
    required this.reviews,
    required this.seller,
    this.image,
    this.customDescription,
  });

  final int? id;
  final int rank;
  final String initials;
  final Color avatarColor;
  final String name;
  final String category;
  final String country;
  final int members;
  final double rating;
  final int reviews;
  final String seller;
  final ImageProvider? image;
  final String? customDescription;

  String get description {
    if (customDescription != null && customDescription!.trim().isNotEmpty) {
      return customDescription!;
    }
    return 'Grup untuk berbagi info dan mengikuti GO $category dari $country. Diskusikan detail '
        'barang, biaya, dan pembayaran langsung dengan admin. Kamu bebas '
        'memutuskan sebelum bergabung.';
  }

  static Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }

  factory GoGroup.fromJson(Map<String, dynamic> json, {int rank = 1}) {
    final name = (json['name'] ?? 'GO Group').toString();
    final words = name.trim().split(RegExp(r'\s+'));
    final fallbackInitials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();

    final palette = [
      AppColors.lime,
      AppColors.salmon,
      AppColors.lavenderChip,
    ];
    final defaultColor = palette[(rank - 1) % palette.length];
    final color = _parseHexColor(json['avatar_color']?.toString(), defaultColor);

    // Ekstrak nama seller dari relasi Laravel
    String sellerName = 'Seller';
    if (json['seller'] is Map && json['seller']['name'] != null) {
      sellerName = json['seller']['name'].toString();
    } else if (json['user'] is Map && json['user']['name'] != null) {
      sellerName = json['user']['name'].toString();
    } else if (json['seller_name'] != null) {
      sellerName = json['seller_name'].toString();
    }

    // Ekstrak nama kategori dari object relasi Laravel atau string langsung
    String categoryName = 'Umum';
    if (json['category'] is Map && json['category']['name'] != null) {
      categoryName = json['category']['name'].toString();
    } else if (json['category'] != null) {
      categoryName = json['category'].toString();
    }

    // Ekstrak nama negara dari object relasi Laravel atau string langsung
    String countryName = 'Jepang';
    if (json['country'] is Map && json['country']['name'] != null) {
      countryName = json['country']['name'].toString();
    } else if (json['country'] != null) {
      countryName = json['country'].toString();
    }

    // Konversi path gambar dari Laravel storage jika ada
    ImageProvider? bannerImage;
    final rawImage = json['avatar_url'] ??
        json['banner_url'] ??
        json['image_url'] ??
        json['image'];
    if (rawImage != null && rawImage.toString().isNotEmpty) {
      final path = rawImage.toString();
      final fullUrl = path.startsWith('http')
          ? path
          : '${ApiConfig.baseUrl.replaceFirst('/api', '')}/storage/$path';
      bannerImage = NetworkImage(fullUrl);
    }

    return GoGroup(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      rank: rank,
      initials: (json['initials']?.toString().isNotEmpty ?? false)
          ? json['initials'].toString()
          : fallbackInitials,
      avatarColor: color,
      name: name,
      category: categoryName,
      country: countryName,
      members: int.tryParse('${json['members_count'] ?? json['members'] ?? 0}') ?? 0,
      rating: double.tryParse('${json['rating'] ?? json['average_rating'] ?? 5.0}') ?? 5.0,
      reviews: int.tryParse('${json['reviews_count'] ?? json['reviews'] ?? 0}') ?? 0,
      seller: sellerName,
      image: bannerImage,
      customDescription: json['description']?.toString(),
    );
  }
}