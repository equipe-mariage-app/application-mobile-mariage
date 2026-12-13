import 'package:flutter/material.dart';

class SallioVenueCard extends StatelessWidget {
  final String name;
  final String city;
  final double pricePerDay;
  final int? capacity;
  final String? imageUrl;
  final VoidCallback onTap;

  const SallioVenueCard({
    super.key,
    required this.name,
    required this.city,
    required this.pricePerDay,
    required this.onTap,
    this.capacity,
    this.imageUrl,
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
            // Photo de la salle
            AspectRatio(
              aspectRatio: 16 / 9,
              child: imageUrl == null || imageUrl!.isEmpty
                  ? _placeholder()
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      semanticLabel: 'Photo de $name',
                      errorBuilder: (_, _, _) => _placeholder(),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleLarge),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 6),
                      Expanded(child: Text(city)),
                    ],
                  ),

                  if (capacity != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_outline),
                        const SizedBox(width: 6),
                        Expanded(child: Text('$capacity personnes')),
                      ],
                    ),
                  ],

                  const SizedBox(height: 12),

                  Text(
                    '${pricePerDay.toStringAsFixed(0)} € / jour',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.secondary,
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

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE9EDF2),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 48,
        semanticLabel: 'Photo indisponible',
      ),
    );
  }
}
