import 'package:flutter/material.dart';

class AppColors {
  // Primary & Accents
  static const Color orange      = Color(0xFFFF7A00); // Super vibrant orange
  static const Color orangeLight = Color(0xFFFFF3E0);
  static const Color green       = Color(0xFF05B570); // Modern fresh emerald green
  static const Color greenLight  = Color(0xFFE6F9F1);
  
  // Neutrals
  static const Color white       = Color(0xFFFFFFFF);
  static const Color slateDark   = Color(0xFF0F172A); // High contrast dark slate
  static const Color darkText    = Color(0xFF1E293B); 
  static const Color greyText    = Color(0xFF64748B); // Soft slate gray
  static const Color bgGrey      = Color(0xFFF8FAFC); // Luxury white-gray
  static const Color borderGrey  = Color(0xFFE2E8F0);

  // Status Colors
  static const Color statusNormal    = Color(0xFF05B570);
  static const Color statusViolation = Color(0xFFEF4444);
  static const Color statusIdle      = Color(0xFFF59E0B);
  static const Color statusOffline   = Color(0xFF94A3B8);
  
  // Premium Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF7A00), Color(0xFFFF9F1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF05B570), Color(0xFF22C55E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sosGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
