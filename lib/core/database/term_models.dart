import 'dart:convert';
import 'package:flutter/foundation.dart';

class RootPart {
  const RootPart({
    required this.part,
    required this.type,
    required this.meaningEn,
    required this.meaningAr,
  });

  final String part;
  final String type; // prefix, root, suffix, combining_form
  final String meaningEn;
  final String meaningAr;

  factory RootPart.fromJson(Map<String, dynamic> json) => RootPart(
        part: json['part'] as String,
        type: json['type'] as String,
        meaningEn: json['meaningEn'] as String,
        meaningAr: json['meaningAr'] as String,
      );

  static List<RootPart> parseList(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RootPart.fromJson)
          .toList();
    } catch (e) {
      debugPrint('Failed to parse rootsJson: $e');
      return const [];
    }
  }
}

List<int> parseConfusableIds(String rawJson) {
  try {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded.map((e) => (e as num).toInt()).toList();
  } catch (_) {
    return const [];
  }
}
