import 'package:flutter/material.dart';
import 'package:my_school/main.dart';
import 'package:my_school/utils/alert.dart';

class LanguageSwitcher extends StatefulWidget {
  const LanguageSwitcher({super.key});

  @override
  State<LanguageSwitcher> createState() => _LanguageSwitcherState();
}

class _LanguageSwitcherState extends State<LanguageSwitcher> {
  late Future<List<Map<String, dynamic>>> _languagesFuture;

  @override
  void initState() {
    super.initState();
    _languagesFuture = translationService.fetchAvailableLanguages();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _languagesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
          return const Text('No languages available');
        }

        final langs = snapshot.data!;
        final currentCode = translationService.locale.languageCode;

        return DropdownButton<String>(
          value: currentCode,
          onChanged: (selectedCode) async {
            if (selectedCode == null || selectedCode == currentCode) return;

            await translationService.loadTranslations(selectedCode);
            Alert.info('Language', 'Switched to ${selectedCode.toUpperCase()}');

            setState(() {}); // rebuild to update current selected value
          },
          items: langs.map((lang) {
            final code = lang['code'] as String;
            final name = lang['name'] as String;

            return DropdownMenuItem<String>(
              value: code,
              child: Row(
                children: [
                  const Icon(Icons.language),
                  const SizedBox(width: 8),
                  Text(name),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
