import 'package:flutter/material.dart';

class SallioVenueCard extends StatelessWidget {
  final String name;
  final String city;
  final double pricePerDay;
  final int? capacity;
  final String? imageUrl;
  final VoidCallback onTap;

  // Textes fournis par l'écran qui utilise la carte.
  final String? priceLabel;
  final String? capacityLabel;
  final String? imageSemanticLabel;
  final String? unavailableImageLabel;

  const SallioVenueCard({
    super.key,
    required this.name,
    required this.city,
    required this.pricePerDay,
    required this.onTap,
    this.capacity,
    this.imageUrl,
    this.priceLabel,
    this.capacityLabel,
    this.imageSemanticLabel,
    this.unavailableImageLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo ou image de remplacement.
            AspectRatio(
              aspectRatio: 16 / 9,
              child: imageUrl == null || imageUrl!.isEmpty
                  ? _placeholder()
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      semanticLabel: imageSemanticLabel ?? name,
                      errorBuilder: (_, _, _) => _placeholder(),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom de la salle.
                  Text(name, style: theme.textTheme.titleLarge),

                  const SizedBox(height: 8),

                  // Ville.
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 6),
                      Expanded(child: Text(city)),
                    ],
                  ),

                  // Capacité.
                  if (capacity != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_outline),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(capacityLabel ?? capacity.toString()),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),

                  // Prix.
                  Text(
                    priceLabel ?? pricePerDay.toStringAsFixed(0),
                    style: theme.textTheme.titleMedium?.copyWith(
                      // Orange foncé conforme au contraste AA
                      // sur fond blanc.
                      color: const Color(0xFFB84A00),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Image affichée lorsqu'aucune photo n'est disponible.
  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE9EDF2),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: 48,
        semanticLabel: unavailableImageLabel,
      ),
    );
  }
}
