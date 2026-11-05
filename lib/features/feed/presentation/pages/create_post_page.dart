import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

/// Squelette de « Nouvelle publication » (maquette 21-studio).
class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navCreate)),
      body: const Center(child: Text('TODO: studio')),
    );
  }
}
