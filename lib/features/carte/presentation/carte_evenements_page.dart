import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../catalogue/presentation/catalogue_view_model.dart';
import '../../reservation/presentation/reservation_demarrage_page.dart';
import '../../salle_detail/presentation/salle_detail_route.dart';
import '../domain/localisation_service.dart';
import '../domain/position_salle.dart';
import 'carte_providers.dart';
import 'localisation_providers.dart';

class CarteEvenementsPage extends ConsumerStatefulWidget {
  const CarteEvenementsPage({super.key, this.chargerTuiles = true});

  /// False uniquement pour les tests de widgets sans réseau.
  final bool chargerTuiles;

  @override
  ConsumerState<CarteEvenementsPage> createState() =>
      _CarteEvenementsPageState();
}

class _CarteEvenementsPageState extends ConsumerState<CarteEvenementsPage> {
  static const _centreBelgique = LatLng(50.65, 4.65);

  final _controleurCarte = MapController();
  final _rechercheController = TextEditingController();

  String _recherche = '';
  String? _salleSelectionneeId;
  PositionUtilisateur? _maPosition;
  bool _localisationEnCours = false;

  @override
  void dispose() {
    _rechercheController.dispose();
    _controleurCarte.dispose();
    super.dispose();
  }

  bool _correspondRecherche(Salle salle) {
    final recherche = _recherche.trim().toLowerCase();

    if (recherche.isEmpty) return true;

    return salle.nom.toLowerCase().contains(recherche) ||
        salle.ville.toLowerCase().contains(recherche);
  }

  void _selectionnerSalle(Salle salle, PositionSalle position) {
    setState(() {
      _salleSelectionneeId = salle.id;
    });

    _controleurCarte.move(LatLng(position.latitude, position.longitude), 12);
  }

  void _voirTouteLaCarte() {
    setState(() {
      _salleSelectionneeId = null;
      _recherche = '';
      _rechercheController.clear();
    });

    _controleurCarte.move(_centreBelgique, 8);
  }

  Future<void> _meLocaliser() async {
    if (_localisationEnCours) return;

    setState(() {
      _localisationEnCours = true;
    });

    PositionUtilisateur? position;

    try {
      position = await ref.read(localisationServiceProvider).demanderPosition();
    } catch (_) {
      position = null;
    }

    if (!mounted) return;

    setState(() {
      _localisationEnCours = false;

      if (position != null) {
        _maPosition = position;
      }
    });

    final textes = AppLocalizations.of(context);

    if (position == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textes.mapLocationUnavailable)));
      return;
    }

    _controleurCarte.move(LatLng(position.latitude, position.longitude), 12);
  }

  void _ouvrirFicheSalle(Salle salle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SalleDetailRoute(
          salleId: salle.id,
          onReserver: (salleSelectionnee) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ReservationDemarragePage(salle: salleSelectionnee),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _marqueurSalle(Salle salle, PositionSalle position) {
    final selectionne = _salleSelectionneeId == salle.id;

    return Semantics(
      button: true,
      label: '${salle.nom}, ${salle.ville}',
      child: Tooltip(
        message: '${salle.nom} · ${salle.ville}',
        child: GestureDetector(
          onTap: () => _selectionnerSalle(salle, position),
          child: Icon(
            Icons.location_on,
            size: selectionne ? 48 : 40,
            color: selectionne ? SallioColors.accent : SallioColors.primary,
            shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
          ),
        ),
      ),
    );
  }

  Widget _construireCarte(List<Salle> salles, List<PositionSalle> positions) {
    final positionsParSalle = {
      for (final position in positions) position.salleId: position,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        mapController: _controleurCarte,
        options: const MapOptions(
          initialCenter: _centreBelgique,
          initialZoom: 8,
          minZoom: 6,
          maxZoom: 17,
        ),
        children: [
          if (widget.chargerTuiles)
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'application_mobile_mariage',
            ),

          MarkerLayer(
            markers: [
              for (final salle in salles)
                if (positionsParSalle[salle.id]
                    case final PositionSalle position)
                  Marker(
                    point: LatLng(position.latitude, position.longitude),
                    width: 56,
                    height: 56,
                    child: _marqueurSalle(salle, position),
                  ),

              if (_maPosition != null)
                Marker(
                  point: LatLng(_maPosition!.latitude, _maPosition!.longitude),
                  width: 34,
                  height: 34,
                  child: Tooltip(
                    message: AppLocalizations.of(context).mapMyPosition,
                    child: const Icon(
                      Icons.my_location,
                      size: 28,
                      color: Colors.blue,
                    ),
                  ),
                ),
            ],
          ),

          const Align(
            alignment: Alignment.bottomRight,
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listeSalles(List<Salle> salles) {
    final textes = AppLocalizations.of(context);

    final resultats = salles.where((salle) {
      final correspondSelection =
          _salleSelectionneeId == null || salle.id == _salleSelectionneeId;

      return correspondSelection && _correspondRecherche(salle);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _salleSelectionneeId == null
                    ? textes.mapAvailableVenues
                    : textes.mapSelectedVenue,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (_salleSelectionneeId != null)
              TextButton(
                onPressed: _voirTouteLaCarte,
                child: Text(textes.mapShowAll),
              ),
          ],
        ),
        const SizedBox(height: 8),

        if (resultats.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(textes.mapNoResults),
          )
        else
          for (final salle in resultats)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(
                  Icons.location_city,
                  color: SallioColors.primary,
                ),
                title: Text(salle.nom),
                subtitle: Text(salle.ville),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _ouvrirFicheSalle(salle),
              ),
            ),
      ],
    );
  }

  Widget _contenuCarte(List<Salle> salles, List<PositionSalle> positions) {
    final textes = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 310, child: _construireCarte(salles, positions)),

        const SizedBox(height: 12),

        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            key: const Key('map-location-button'),
            onPressed: _localisationEnCours ? null : _meLocaliser,
            icon: _localisationEnCours
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(textes.mapLocateMe),
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SallioColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textes.mapPlanningTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                textes.mapPlanningDescription,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _voirTouteLaCarte,
                style: FilledButton.styleFrom(
                  backgroundColor: SallioColors.accent,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.map_outlined),
                label: Text(textes.mapShowFullMap),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        _listeSalles(salles),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);
    final catalogue = ref.watch(catalogueViewModelProvider);
    final positions = ref.watch(positionsSallesProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Text(
            textes.navEvents,
            style: const TextStyle(
              color: SallioColors.primary,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),

          TextField(
            controller: _rechercheController,
            decoration: InputDecoration(
              hintText: textes.mapSearchHint,
              prefixIcon: const Icon(Icons.search, color: SallioColors.primary),
              suffixIcon: _recherche.isEmpty
                  ? null
                  : IconButton(
                      tooltip: textes.mapClearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _rechercheController.clear();
                        setState(() {
                          _recherche = '';
                          _salleSelectionneeId = null;
                        });
                      },
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onChanged: (valeur) {
              setState(() {
                _recherche = valeur;
                _salleSelectionneeId = null;
              });
            },
          ),

          const SizedBox(height: 20),

          catalogue.when(
            skipLoadingOnRefresh: false,
            loading: () => const SizedBox(
              height: 300,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (erreur, stackTrace) => Column(
              children: [
                Text(textes.catalogueLoadError),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      ref.read(catalogueViewModelProvider.notifier).reessayer(),
                  child: Text(textes.catalogueRetry),
                ),
              ],
            ),
            data: (salles) => positions.when(
              skipLoadingOnRefresh: false,
              loading: () => const SizedBox(
                height: 300,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (erreur, stackTrace) => Column(
                children: [
                  Text(textes.mapPositionsError),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      ref.invalidate(positionsSallesProvider);
                    },
                    child: Text(textes.catalogueRetry),
                  ),
                ],
              ),
              data: (positionsChargees) =>
                  _contenuCarte(salles, positionsChargees),
            ),
          ),
        ],
      ),
    );
  }
}
