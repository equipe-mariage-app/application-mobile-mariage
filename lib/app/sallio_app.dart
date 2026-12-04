import 'package:flutter/material.dart';

import '../features/catalogue/presentation/catalogue_page.dart';

class SallioApp extends StatelessWidget {
  const SallioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Sallio', home: CataloguePage());
  }
}
