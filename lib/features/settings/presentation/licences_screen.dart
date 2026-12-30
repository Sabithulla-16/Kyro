import 'package:flutter/material.dart';

/// Open-source licences screen using Flutter's LicensePage styled with Warm Titanium.
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LicensePage(
      applicationName: 'LocalMind',
      applicationLegalese:
          'Includes llama.cpp (MIT), Inter (OFL-1.1), JetBrains Mono (OFL-1.1), and Flutter packages.',
    );
  }
}
