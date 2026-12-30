import 'package:flutter/material.dart';

enum MemoryCategoryId {
  verbal,
  numeric,
  audio,
  spatial,
  executive,
  episodic,
}

class MemoryCategory {
  final MemoryCategoryId id;
  final String title;
  final String description;
  final String imagePath;
  final Color color;
  final IconData icon;

  const MemoryCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.color,
    required this.icon,
  });
}

class MemoryGameInfo {
  final String id;
  final String title;
  final String subtitle;
  final MemoryCategoryId categoryId;
  final IconData icon;
  final String objective;
  final String rules;
  final String scoreUnit;
  final int defaultGridSize;
  final List<int> gridSizeOptions;

  const MemoryGameInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryId,
    required this.icon,
    required this.objective,
    required this.rules,
    required this.scoreUnit,
    this.defaultGridSize = 4,
    this.gridSizeOptions = const [],
  });
}
