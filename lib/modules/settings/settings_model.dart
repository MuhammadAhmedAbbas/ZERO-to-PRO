class SettingsModel {
  final bool notificationsEnabled;
  final bool darkMode;
  final String language;

  SettingsModel({
    this.notificationsEnabled = true,
    this.darkMode = false,
    this.language = 'en',
  });

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'darkMode': darkMode,
      'language': language,
    };
  }

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      darkMode: map['darkMode'] ?? false,
      language: map['language'] ?? 'en',
    );
  }

  SettingsModel copyWith({
    bool? notificationsEnabled,
    bool? darkMode,
    String? language,
  }) {
    return SettingsModel(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
    );
  }
}






