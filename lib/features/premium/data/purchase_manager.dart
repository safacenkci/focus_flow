import '../../../core/services/storage_service.dart';

class PurchaseManager {
  final StorageService _storage;
  
  // Demo Mode: Set to true for UI testing without actual billing
  static const bool isDemoMode = true;

  PurchaseManager(this._storage);

  bool get isPremium => isDemoMode ? true : _storage.isPremium;

  /// Mocks a purchase flow. In a real app, integrate `in_app_purchase` stream here.
  Future<bool> buyPremium() async {
    if (isDemoMode) {
      // Instant success in demo mode for UI testing
      await _storage.setPremium(true);
      return true;
    }
    
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate success
    await _storage.setPremium(true);
    return true;
  }

  Future<bool> restorePurchases() async {
    // In a real app using 'in_app_purchase':
    // 1. await InAppPurchase.instance.restorePurchases();
    // 2. Listen to the purchase stream to update UI.
    
    // Simulating a restore process
    await Future.delayed(const Duration(seconds: 2));
    
    // Logic: Check if user actually bought it in the past (Mocked as always true for demo)
    await _storage.setPremium(true);
    return true;
  }
}
