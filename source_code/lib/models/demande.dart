import 'dart:ui';

import 'package:flutter/material.dart';

class Demande {
  final int id;
  final String name;
  final String updated;
  final int state;

  Demande({
    required this.id,
    required this.name,
    required this.updated,
    required this.state,
  });

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      updated: json['updated'] ?? '',
      state: json['state'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'updated': updated,
      'state': state,
    };
  }

  // Retourne le statut de la demande
  String get statusText {
    switch (state) {
      case 0:
        return 'En attente';
      case 1:
        return 'Validée';
      case 2:
        return 'Rejetée';
      default:
        return 'Inconnu';
    }
  }

  // Couleur selon le statut
  Color get statusColor {
    switch (state) {
      case 0:
        return const Color(0xFFF59E0B); // Orange
      case 1:
        return const Color(0xFF10B981); // Vert
      case 2:
        return const Color(0xFFEF4444); // Rouge
      default:
        return const Color(0xFF6B7280); // Gris
    }
  }
}

