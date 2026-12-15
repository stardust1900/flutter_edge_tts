/// UI 层统一使用的发音人模型, 可从内置 JSON 或 dart_edge_tts 模型映射。
class VoiceOption {
  const VoiceOption({
    required this.shortName,
    required this.friendlyName,
    required this.gender,
    required this.locale,
    required this.language,
  });

  final String shortName;
  final String friendlyName;
  final String gender;
  final String locale;
  final String language;

  String get displayName => friendlyName.isEmpty ? shortName : friendlyName;
  String get label => '$displayName（$shortName）';

  factory VoiceOption.fromJson(Map<String, dynamic> json) {
    final shortName = (json['shortName'] ?? json['ShortName'] ?? '').toString();
    final locale = (json['locale'] ?? json['Locale'] ?? '').toString();
    final language = (json['language'] ?? json['Language'] ?? '').toString().isEmpty
        ? locale.split('-').first
        : (json['language'] ?? json['Language']).toString();
    return VoiceOption(
      shortName: shortName,
      friendlyName: (json['friendlyName'] ?? json['FriendlyName'] ?? shortName).toString(),
      gender: (json['gender'] ?? json['Gender'] ?? 'Unknown').toString(),
      locale: locale,
      language: language,
    );
  }

  /// 兼容 dart_edge_tts 的 Voice / VoicesManagerVoice。
  factory VoiceOption.fromLibraryVoice(Object voice) {
    final dynamic source = voice;
    final locale = (source.locale as String?) ?? '';
    final shortName = (source.shortName as String?) ?? '';
    return VoiceOption(
      shortName: shortName,
      friendlyName: (source.friendlyName as String?)?.isNotEmpty == true
          ? source.friendlyName as String
          : shortName,
      gender: (source.gender as String?) ?? 'Unknown',
      locale: locale,
      language: locale.split('-').first,
    );
  }

  Map<String, dynamic> toJson() => {
        'shortName': shortName,
        'friendlyName': friendlyName,
        'gender': gender,
        'locale': locale,
        'language': language,
      };
}
