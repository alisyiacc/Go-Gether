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

  /// Foto banner di detail GO. Kosong = ilustrasi bawaan.
  final ImageProvider? image;

  String get description =>
      'Grup untuk berbagi info dan mengikuti GO $category dari$country. Diskusikan detail '
      'barang, biaya, dan pembayaran langsung dengan admin. Kamu bebas '
      'memutuskan sebelum bergabung.';

  factory GoGroup.fromJson(Map<String, dynamic> json, {int rank = 1}) {
    final name = (json['name'] ?? 'GO Group').toString();
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();

    final palette = [
      AppColors.lime,
      AppColors.salmon,
      AppColors.lavenderChip,
    ];
    final color = palette[(rank - 1) % palette.length];

    // Ambil nama seller dari relasi user/seller jika tersedia
    String sellerName = 'Seller';
    if (json['seller'] is Map && json['seller']['name'] != null) {
      sellerName = json['seller']['name'].toString();
    } else if (json['user'] is Map && json['user']['name'] != null) {
      sellerName = json['user']['name'].toString();
    } else if (json['seller_name'] != null) {
      sellerName = json['seller_name'].toString();
    }

    // Konversi path gambar dari Laravel storage jika ada
    ImageProvider? bannerImage;
    final rawImage = json['banner_url'] ?? json['image_url'] ?? json['image'];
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
      initials: json['initials']?.toString() ?? initials,
      avatarColor: color,
      name: name,
      category: (json['category'] ?? 'Umum').toString(),
      country: (json['country'] ?? 'Jepang').toString(),
      members: int.tryParse('${json['members_count'] ?? json['members'] ?? 0}') ?? 0,
      rating: double.tryParse('${json['rating'] ?? json['average_rating'] ?? 5.0}') ?? 5.0,
      reviews: int.tryParse('${json['reviews_count'] ?? json['reviews'] ?? 0}') ?? 0,
      seller: sellerName,
      image: bannerImage,
    );
  }
}