import 'package:flutter/material.dart';

class PurchaseProvider extends ChangeNotifier {
  // Simplified provider - all features are now standard
  
  bool get isPremium => true; // All users have full access
  int get forecastLimit => 365; // 365 days as standard for all users
  
  PurchaseProvider() {
    // No initialization needed - all features are standard
  }
  
  // Removed all purchase-related methods as they are no longer needed
}