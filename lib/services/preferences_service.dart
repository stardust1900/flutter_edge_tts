import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

/// 本地偏好设置: 界面语言、常用参数、上次选择与语音列表缓存时间。
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesService> create() async {
    return PreferencesService(await SharedPreferences.getInstance());
  }

  String? getString(String key) => _prefs.getString(key);
  int? getInt(String key) => _prefs.getInt(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  String get uiLanguage =>
      getString(AppConstants.prefUiLanguage) ?? AppConstants.defaultUiLanguage;
  int get rate => getInt(AppConstants.prefRate) ?? AppConstants.defaultRate;
  int get volume => getInt(AppConstants.prefVolume) ?? AppConstants.defaultVolume;
  int get pitch => getInt(AppConstants.prefPitch) ?? AppConstants.defaultPitch;
  String? get language => getString(AppConstants.prefLanguage);
  String? get gender => getString(AppConstants.prefGender)
      ?? AppConstants.defaultGender;
  String? get voice => getString(AppConstants.prefVoice);
  DateTime? get voicesUpdatedAt {
    final value = getInt(AppConstants.prefVoicesUpdatedAt);
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }
}
