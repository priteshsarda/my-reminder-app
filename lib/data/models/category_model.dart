import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isDefault = true,
  });

  static const List<CategoryModel> defaults = [
    CategoryModel(
      id: 'work',
      name: 'Work',
      icon: Icons.work_outline_rounded,
      color: AppColors.catWork,
    ),
    CategoryModel(
      id: 'personal',
      name: 'Personal',
      icon: Icons.person_outline_rounded,
      color: AppColors.catPersonal,
    ),
    CategoryModel(
      id: 'health',
      name: 'Health',
      icon: Icons.favorite_outline_rounded,
      color: AppColors.catHealth,
    ),
    CategoryModel(
      id: 'study',
      name: 'Study',
      icon: Icons.school_outlined,
      color: AppColors.catStudy,
    ),
    CategoryModel(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: AppColors.catShopping,
    ),
    CategoryModel(
      id: 'finance',
      name: 'Finance',
      icon: Icons.account_balance_wallet_outlined,
      color: AppColors.catFinance,
    ),
    CategoryModel(
      id: 'home',
      name: 'Home',
      icon: Icons.home_outlined,
      color: AppColors.catHome,
    ),
    CategoryModel(
      id: 'travel',
      name: 'Travel',
      icon: Icons.flight_takeoff_rounded,
      color: AppColors.catTravel,
    ),
    CategoryModel(
      id: 'birthdays',
      name: 'Birthdays',
      icon: Icons.cake_outlined,
      color: AppColors.catBirthdays,
    ),
    CategoryModel(
      id: 'custom',
      name: 'Custom',
      icon: Icons.bookmark_border_rounded,
      color: AppColors.catCustom,
    ),
  ];

  static CategoryModel getById(String id) {
    return defaults.firstWhere(
      (c) => c.id.toLowerCase() == id.toLowerCase(),
      orElse: () => defaults.first,
    );
  }
}
