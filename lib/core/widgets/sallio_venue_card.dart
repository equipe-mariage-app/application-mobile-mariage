import 'package:flutter/material.dart';

class SallioVenueCard extends StatelessWidget {
  final String name;
  final String city;
  final double pricePerDay;
  final int? capacity;
  final String? imageUrl;
  final VoidCallback onTap;

  // Libellés fournis par l'écran parent.
  final String? priceLabel;
  final String? capacityLabel;
  final String? imageSemanticLabel;
  final String? unavailableImageLabel;

  // false : carte classique de la feature #28.
  // true : carte de la maquette Draw.io pour la #29.
  final bool compact;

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
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: compact
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(vertical: 8),
      elevation: compact ? 2 : null,
      color: Colors.white,
      shape: compact
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PHOTO DE LA SALLE
            //
            // Dans le catalogue, elle est carrée
            // comme sur la maquette Draw.io.
            if (compact)
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _image(),

                    // Cœur décoratif de la maquette.
                    // Le système de favoris sera
                    // développé séparément.
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                            size: 19,
                            color: Color(0xFF0F2942),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              AspectRatio(aspectRatio: 16 / 9, child: _image()),

            // INFORMATIONS
            Padding(
              padding: EdgeInsets.all(compact ? 9 : 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NOM DE LA SALLE
                  Text(
                    name,
                    maxLines: compact ? 2 : null,
                    overflow: compact ? TextOverflow.ellipsis : null,
                    style: compact
                        ? theme.textTheme.titleSmall?.copyWith(
                            color: const Color(0xFF0F2942),
                            fontWeight: FontWeight.bold,
                          )
                        : theme.textTheme.titleLarge,
                  ),

                  SizedBox(height: compact ? 5 : 8),

                  // VILLE
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: compact ? 15 : 24,
                        color: const Color(0xFF0F2942),
                      ),
                      SizedBox(width: compact ? 3 : 6),
                      Expanded(
                        child: Text(
                          city,
                          maxLines: compact ? 1 : null,
                          overflow: compact ? TextOverflow.ellipsis : null,
                          style: compact ? theme.textTheme.bodySmall : null,
                        ),
                      ),
                    ],
                  ),

                  // La capacité reste affichée
                  // sur les cartes classiques de la #28.
                  //
                  // Elle est masquée dans le catalogue
                  // compact pour respecter Draw.io.
                  if (!compact && capacity != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 24,
                          color: Color(0xFF0F2942),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(capacityLabel ?? capacity.toString()),
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: compact ? 8 : 12),

                  // PRIX
                  Text(
                    priceLabel ?? pricePerDay.toStringAsFixed(0),
                    maxLines: compact ? 2 : null,
                    overflow: compact ? TextOverflow.ellipsis : null,
                    style:
                        (compact
                                ? theme.textTheme.titleSmall
                                : theme.textTheme.titleMedium)
                            ?.copyWith(
                              // Orange foncé accessible.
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

  // Image réelle ou image de remplacement.
  Widget _image() {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _placeholder();
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      semanticLabel: imageSemanticLabel ?? name,
      errorBuilder: (context, error, stackTrace) {
        return _placeholder();
      },
    );
  }

  // Image affichée lorsqu'aucune photo
  // n'est encore disponible.
  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE9EDF2),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: compact ? 42 : 48,
        color: const Color(0xFF0F2942),
        semanticLabel: unavailableImageLabel,
      ),
    );
  }
}
