import 'package:flutter/material.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_page.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';

/// Fiche d'offre immersive. Si [ids] contient l'offre [id] (le fil, les
/// résultats de Découvrir…), on glisse vers le haut pour l'offre suivante et
/// vers le bas pour la précédente. Sinon, une seule offre.
class OfferScreen extends StatefulWidget {
  const OfferScreen({super.key, required this.id, this.ids = const []});

  final String id;
  final List<String> ids;

  @override
  State<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends State<OfferScreen> {
  late final List<String> _ids;
  late final PageController _pager;

  @override
  void initState() {
    super.initState();
    _ids = widget.ids.contains(widget.id) ? widget.ids : [widget.id];
    _pager = PageController(initialPage: _ids.indexOf(widget.id));
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: PageView.builder(
          controller: _pager,
          scrollDirection: Axis.vertical,
          physics: _ids.length > 1
              ? const PageScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          itemCount: _ids.length,
          itemBuilder: (_, i) => OfferPage(key: ValueKey(_ids[i]), id: _ids[i]),
        ),
      ),
    );
  }
}
