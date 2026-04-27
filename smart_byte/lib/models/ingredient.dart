import 'package:cloud_firestore/cloud_firestore.dart';

class Ingredient {
  final String name;
  final String? brand;
  final String? quantity;
  final double? amount;
  final String? units;
  final DateTime addedDate;
  final DateTime expirationDate;
  final String? imageUrl;
  final List<String> tags;

  Ingredient({
    required this.name,
    this.brand,
    this.quantity,
    this.amount,
    this.units,
    required this.addedDate,
    required this.expirationDate,
    this.imageUrl,
    this.tags = const [],
  });

  /// Factory to create an Ingredient from Firestore document data.
  static Ingredient fromMap(Map<String, dynamic> d) {
    final nameEn = d['name_en'] as String?;
    final nameBase = (d['name_pt'] as String?) ??
        (d['name'] as String?) ??
        (d['genericName'] as String?) ??
        (d['productName'] as String?) ??
        'Sem nome';
    
    final displayName =
        (nameEn != null && nameEn.trim().isNotEmpty && nameEn.trim() != nameBase.trim())
            ? '$nameBase ($nameEn)'
            : nameBase;

    final brand = (d['brand'] as String?) ?? (d['brands'] as String?);
    
    final expiryRaw = d['expiryDate'] as String?;
    final expiry = _tryParseExpiry(expiryRaw) ?? DateTime.now();
    
    final addedRaw = d['addedAt'] ?? d['createdAt'];
    DateTime addedDate;
    if (addedRaw is Timestamp) {
      addedDate = addedRaw.toDate();
    } else if (addedRaw is String) {
      addedDate = DateTime.tryParse(addedRaw) ?? DateTime.now();
    } else {
      addedDate = DateTime.now();
    }

    final amountRaw = d['amount'];
    final amount = (amountRaw is num) ? amountRaw.toDouble() : null;
    final units = d['units'] as String?;
    
    final rawTags = d['tags'];
    final List<String> tags = (rawTags is List) 
        ? rawTags.map((e) => e.toString()).toList() 
        : [];

    return Ingredient(
      name: displayName,
      brand: brand,
      amount: amount,
      units: units,
      quantity: _formatQuantity(amount, units, d['quantity']),
      addedDate: addedDate,
      expirationDate: expiry,
      imageUrl: d['imageFrontUrl'] as String?,
      tags: tags,
    );
  }

  double get expirationProgress {
    final now = DateTime.now();
    final totalDuration = expirationDate.difference(addedDate).inSeconds;
    if (totalDuration <= 0) return 1.0;
    final elapsed = now.difference(addedDate).inSeconds;
    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }

  int get daysLeft {
    final now = DateTime.now();
    return DateTime(expirationDate.year, expirationDate.month, expirationDate.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }

  static DateTime? _tryParseExpiry(String? raw) {
    if (raw == null) return null;
    final s = raw.trim();
    if (s.isEmpty) return null;

    final parts = s.split('/');
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        return DateTime(y, m, d);
      }
    }

    return DateTime.tryParse(s);
  }

  static String? _formatQuantity(double? amount, String? units, dynamic rawQuantity) {
    if (amount != null && units != null && units.trim().isNotEmpty) {
      return '${_formatAmount(amount)} ${units.trim()}';
    }
    if (rawQuantity != null) return rawQuantity.toString();
    return null;
  }

  static String _formatAmount(double v) {
    if (v.isNaN || v.isInfinite) return v.toString();
    final i = v.roundToDouble();
    if ((v - i).abs() < 1e-9) return i.toStringAsFixed(0);
    return v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}