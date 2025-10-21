import 'package:shared_preferences/shared_preferences.dart';

/// A service class for handling local storage using SharedPreferences.
/// This will be used to persist the user's login state, token, location, and FCM token.
class StorageService {
  final SharedPreferences prefs;

  StorageService({required this.prefs});

  // Define keys to prevent typos
  static const _tokenKey = 'authToken';
  static const _userIdKey = 'userId';
  static const _latitudeKey = 'latitude';
  static const _longitudeKey = 'longitude';
  static const _fcmTokenKey = 'fcmToken'; // [NEW] Key for FCM token

  // -------------------- Token --------------------
  Future<void> saveToken(String token) async {
    await prefs.setString(_tokenKey, token);
  }

  String? getToken() {
    return prefs.getString(_tokenKey);
  }

  Future<void> removeToken() async {
    await prefs.remove(_tokenKey);
  }

  // -------------------- User ID --------------------
  Future<void> saveUserId(String userId) async {
    await prefs.setString(_userIdKey, userId);
  }

  String? getUserId() {
    return prefs.getString(_userIdKey);
  }

  Future<void> removeUserId() async {
    await prefs.remove(_userIdKey);
  }

  // -------------------- Location --------------------
  /// Saves the latitude and longitude to storage.
  Future<void> saveLocation({required double latitude, required double longitude}) async {
    await prefs.setDouble(_latitudeKey, latitude);
    await prefs.setDouble(_longitudeKey, longitude);
  }

  /// Retrieves the last saved location.
  /// Returns a map with 'latitude' and 'longitude', or null if not found.
  Map<String, double>? getLocation() {
    final double? latitude = prefs.getDouble(_latitudeKey);
    final double? longitude = prefs.getDouble(_longitudeKey);

    if (latitude != null && longitude != null) {
      return {'latitude': latitude, 'longitude': longitude};
    }
    return null;
  }

  /// Removes the saved location data.
  Future<void> removeLocation() async {
    await prefs.remove(_latitudeKey);
    await prefs.remove(_longitudeKey);
  }

  // -------------------- FCM Token --------------------
  /// **[NEW]** Saves the FCM token to storage.
  Future<void> saveFcmToken(String token) async {
    await prefs.setString(_fcmTokenKey, token);
  }

  /// **[NEW]** Retrieves the FCM token from storage.
  String? getFcmToken() {
    return prefs.getString(_fcmTokenKey);
  }

  /// **[NEW]** Removes the FCM token from storage.
  Future<void> removeFcmToken() async {
    await prefs.remove(_fcmTokenKey);
  }

  // -------------------- Logout --------------------
  /// Clears all user-related data from storage.
  Future<void> clearAll() async {
    await removeToken();
    await removeUserId();
    await removeLocation();
    await removeFcmToken(); // [NEW] Also clear FCM token on logout
  }
}