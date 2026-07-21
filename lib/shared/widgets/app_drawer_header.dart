import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';

class AppDrawerHeader extends StatelessWidget {
  final String businessName;
  final String subtitle;

  const AppDrawerHeader({
    super.key,
    required this.businessName,
    this.subtitle = "Manage your business",
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryTeal,
            AppTheme.darkTeal,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.store_rounded,
              size: 34,
              color: AppTheme.primaryTeal,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            businessName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.brandFont(
              fontSize: 26,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}