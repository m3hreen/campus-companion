import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

// Stores the information and optional map coordinates for a campus location.
class CampusLocation {
  final String name;
  final String description;
  final String address;
  final String category;
  final IconData icon;
  final LatLng? point;

  // Creates a campus location with its details and optional map coordinates.
  const CampusLocation({
    required this.name,
    required this.description,
    required this.address,
    required this.category,
    required this.icon,
    this.point,
  });
}