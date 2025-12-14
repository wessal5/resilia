import 'dart:convert';

class UserSettings {
  final String name;
  final String? avatarPath; // local path to profile image

  UserSettings({required this.name, this.avatarPath});

  /// Factory to create a UserSettings instance from JSON
  factory UserSettings.fromJson(Map<String, dynamic> json) => UserSettings(
    name: json['name'] as String,
    avatarPath: json['avatarPath'] as String?,
  );

  /// Convert UserSettings instance to JSON
  Map<String, dynamic> toJson() => {'name': name, 'avatarPath': avatarPath};

  /// Optional: convert to JSON string
  String toJsonString() => jsonEncode(toJson());

  /// Optional: create instance from JSON string
  factory UserSettings.fromJsonString(String jsonString) =>
      UserSettings.fromJson(jsonDecode(jsonString));

  /// copyWith to easily create updated instances
  UserSettings copyWith({String? name, String? avatarPath}) {
    return UserSettings(
      name: name ?? this.name,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
