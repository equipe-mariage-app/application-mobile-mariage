import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';

class CentreAidePage extends StatelessWidget {
  const CentreAidePage({super.key, required this.onRetour});

  final VoidCallback onRetour;

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    final questions = <({String question, String reponse})>[
      (question: textes.helpQuestionBooking, reponse: textes.helpAnswerBooking),
      (question: textes.helpQuestionVenue, reponse: textes.helpAnswerVenue),
      (question: textes.helpQuestionAccount, reponse: textes.helpAnswerAccount),
      (question: textes.helpQuestionContact, reponse: textes.helpAnswerContact),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onRetour,
                icon: const Icon(Icons.arrow_back),
                color: SallioColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  textes.settingsHelpCenter,
                  style: const TextStyle(
                    color: SallioColors.primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            textes.helpIntroduction,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Text(
            textes.helpFrequentlyAsked,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var index = 0; index < questions.length; index++) ...[
                  ExpansionTile(
                    key: PageStorageKey<String>('faq-question-$index'),
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    iconColor: SallioColors.accent,
                    collapsedIconColor: SallioColors.primary,
                    title: Text(
                      questions[index].question,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: SallioColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          questions[index].reponse,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  if (index < questions.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            textes.helpDemoNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
