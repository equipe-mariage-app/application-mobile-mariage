import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/core/widgets/sallio_bottom_navigation.dart';

void main() {
  testWidgets('Un client voit Explorer et Profil', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SallioBottomNavigation(
            explorerLabel: 'Explorer',
            mesSallesLabel: 'Mes salles',
            profilLabel: 'Profil',
            selectedTab: SallioTab.explorer,
            onTabSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Mes salles'), findsNothing);
  });

  testWidgets('Un propriétaire voit Mes salles', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SallioBottomNavigation(
            explorerLabel: 'Explorer',
            mesSallesLabel: 'Mes salles',
            profilLabel: 'Profil',
            selectedTab: SallioTab.explorer,
            isOwner: true,
            onTabSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Mes salles'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('Cliquer sur Profil transmet le bon onglet', (tester) async {
    SallioTab? selectedTab;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SallioBottomNavigation(
            explorerLabel: 'Explorer',
            mesSallesLabel: 'Mes salles',
            profilLabel: 'Profil',
            selectedTab: SallioTab.explorer,
            onTabSelected: (tab) {
              selectedTab = tab;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Profil'));

    expect(selectedTab, SallioTab.profil);
  });
}
