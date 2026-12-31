import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';

class PageInformationPage extends StatelessWidget {
  const PageInformationPage({
    super.key,
    required this.titre,
    required this.introduction,
    required this.details,
    required this.onRetour,
    required this.icone,
  });

  final String titre;
  final String introduction;
  final String details;
  final VoidCallback onRetour;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onRetour,
                icon: const Icon(Icons.arrow_back, color: SallioColors.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titre,
                  style: const TextStyle(
                    color: SallioColors.primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            color: SallioColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icone, color: SallioColors.accent, size: 34),
                  const SizedBox(height: 18),
                  Text(
                    introduction,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 18),
                  Text(details, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
