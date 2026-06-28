import 'dart:convert';

class AppSettings {
  final String appName;
  final String copyright;
  final String email;
  final String phone;
  final String address;
  final String favicon;
  final String lightLogo;
  final String darkLogo;
  final String defaultLanguage;
  final String currency;

  AppSettings({
    required this.appName,
    required this.copyright,
    required this.email,
    required this.phone,
    required this.address,
    required this.favicon,
    required this.lightLogo,
    required this.darkLogo,
    required this.defaultLanguage,
    required this.currency,
  });

  factory AppSettings.fromRawJson(String str) => AppSettings.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        appName: json["app_name"],
        copyright: json["copyright"],
        email: json["email"],
        phone: json["phone"],
        address: json["address"],
        favicon: json["favicon"],
        lightLogo: json["light_logo"],
        darkLogo: json["dark_logo"],
        defaultLanguage: json["default_language"],
        currency: json["currency"],
      );

  Map<String, dynamic> toJson() => {
        "app_name": appName,
        "copyright": copyright,
        "email": email,
        "phone": phone,
        "address": address,
        "favicon": favicon,
        "light_logo": lightLogo,
        "dark_logo": darkLogo,
        "default_language": defaultLanguage,
        "currency": currency,
      };
}
