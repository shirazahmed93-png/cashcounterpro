import 'package:flutter/material.dart';

class AppConstants {
  // App Information
  static const String appName = 'Cash Counter Pro';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'Professional cash denomination counter for Indian currency';

  // Brand Colors (matching the green theme from the logo)
  static const Color primaryGreen = Color(0xFF1E5631);
  static const Color lightGreen = Color(0xFF2D7A3E);
  static const Color darkGreen = Color(0xFF0F2B17);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color lightGold = Color(0xFFE6C547);

  // Indian Currency Denominations
  static const List<int> noteDenominations = [2000, 500, 200, 100, 50, 20, 10];
  static const List<int> coinDenominations = [10, 5, 2, 1];
  static const List<int> allDenominations = [
    2000,
    500,
    200,
    100,
    50,
    20,
    10,
    5,
    2,
    1
  ];

  // Denomination Colors (Based on actual Indian currency colors)
  static const Map<int, Color> denominationColors = {
    2000: Color(0xFFE91E63), // Magenta
    500: Color(0xFF9C27B0), // Purple
    200: Color(0xFFFF9800), // Orange
    100: Color(0xFF4CAF50), // Green
    50: Color(0xFF2196F3), // Blue
    20: Color(0xFFFF5722), // Deep Orange
    10: Color(0xFF795548), // Brown
    5: Color(0xFF607D8B), // Blue Grey
    2: Color(0xFF9E9E9E), // Grey
    1: Color(0xFF757575), // Dark Grey
  };

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);

  // Confetti Threshold
  static const double confettiThreshold = 100000.0; // ₹1 Lakh

  // AdMob Settings
  static const int adDisplayFrequency = 3; // Show ad after every 3 calculations
  static const int rewardedAdReward = 24; // Hours of ad-free experience

  // Export Settings
  static const String exportFileName = 'cash_counter_export';
  static const String pdfTitle = 'Cash Counter Report';

  // App Store URLs
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.example.cash_counter_pro';
  static const String appStoreUrl =
      'https://apps.apple.com/app/cash-counter-pro/id123456789';

  // Support & Contact
  static const String supportEmail = 'support@cashcounterpro.com';
  static const String privacyPolicyUrl = 'https://cashcounterpro.com/privacy';
  static const String termsOfServiceUrl = 'https://cashcounterpro.com/terms';

  // Database Keys
  static const String isDarkModeKey = 'is_dark_mode';
  static const String isPremiumKey = 'is_premium';
  static const String adCountKey = 'ad_count';
  static const String lastAdShownKey = 'last_ad_shown';
  static const String appLaunchCountKey = 'app_launch_count';
  static const String ratingPromptShownKey = 'rating_prompt_shown';

  // Premium Features
  static const String premiumProductId = 'cash_counter_pro_premium';
  static const double premiumPrice = 99.0; // ₹99 one-time purchase

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;

  // Text Styles
  static const double headingFontSize = 24.0;
  static const double subHeadingFontSize = 18.0;
  static const double bodyFontSize = 16.0;
  static const double captionFontSize = 14.0;
  static const double smallFontSize = 12.0;

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF1E5631), // Primary Green
    Color(0xFFD4AF37), // Gold
    Color(0xFF2D7A3E), // Light Green
    Color(0xFFE6C547), // Light Gold
    Color(0xFF0F2B17), // Dark Green
    Color(0xFFB8860B), // Dark Gold
    Color(0xFF4A7C59), // Medium Green
    Color(0xFFF0D342), // Bright Gold
    Color(0xFF355D3E), // Forest Green
    Color(0xFFDAA520), // Goldenrod
  ];

  // Success Messages
  static const String saveSuccessMessage = 'Cash count saved successfully!';
  static const String deleteSuccessMessage = 'Entry deleted successfully!';
  static const String exportSuccessMessage = 'Data exported successfully!';
  static const String premiumActivatedMessage =
      'Premium activated! Enjoy ad-free experience!';

  // Error Messages
  static const String saveErrorMessage =
      'Failed to save cash count. Please try again.';
  static const String deleteErrorMessage =
      'Failed to delete entry. Please try again.';
  static const String exportErrorMessage =
      'Failed to export data. Please try again.';
  static const String networkErrorMessage =
      'No internet connection. Please check your network.';
  static const String adLoadErrorMessage =
      'Failed to load ad. Please try again later.';

  // Validation Messages
  static const String emptyFieldMessage = 'Please enter a valid number';
  static const String invalidNumberMessage =
      'Please enter a number greater than 0';
  static const String maxLimitMessage =
      'Maximum 999,999 notes/coins allowed per denomination';

  // Tutorial/Onboarding
  static const List<String> tutorialSteps = [
    'Welcome to Cash Counter Pro! Let\'s count your cash efficiently.',
    'Enter the number of notes and coins for each denomination.',
    'View real-time calculations and beautiful statistics.',
    'Save your counts and access them anytime in History.',
    'Export your data as PDF or CSV for record keeping.',
  ];
}
