import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_telemetry.dart';

class ConsentService {
  static const String _key18Plus = 'kinekt_18_plus_confirmed';
  static const String _keyKinematicSync = 'kinekt_kinematic_sync';
  static const String _keyVoiceProcessing = 'kinekt_voice_processing';
  static const String _keyLanguage = 'kinekt_preferred_language';
  static const String _keyCoachCode = 'kinekt_linked_coach_code';
  static const String _keyUserId = 'kinekt_anon_user_id';

  Future<UserConsent> loadConsent() async {
    final prefs = await SharedPreferences.getInstance();
    return UserConsent(
      is18PlusConfirmed: prefs.getBool(_key18Plus) ?? false,
      kinematicJsonSyncGranted: prefs.getBool(_keyKinematicSync) ?? true,
      vernacularVoiceGranted: prefs.getBool(_keyVoiceProcessing) ?? true,
      preferredLanguage: prefs.getString(_keyLanguage) ?? 'en',
      linkedCoachCode: prefs.getString(_keyCoachCode),
    );
  }

  Future<void> saveConsent(UserConsent consent) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key18Plus, consent.is18PlusConfirmed);
    await prefs.setBool(_keyKinematicSync, consent.kinematicJsonSyncGranted);
    await prefs.setBool(_keyVoiceProcessing, consent.vernacularVoiceGranted);
    await prefs.setString(_keyLanguage, consent.preferredLanguage);
    if (consent.linkedCoachCode != null && consent.linkedCoachCode!.isNotEmpty) {
      await prefs.setString(_keyCoachCode, consent.linkedCoachCode!.trim().toUpperCase());
    } else {
      await prefs.remove(_keyCoachCode);
    }
  }

  Future<String> getOrCreateUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? uid = prefs.getString(_keyUserId);
    if (uid == null || uid.isEmpty) {
      uid = 'usr_in_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
      await prefs.setString(_keyUserId, uid);
    }
    return uid;
  }
}
