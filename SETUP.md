# PlayShop — mise en place du squelette

Copier `lib/`, `assets/`, `test/`, `l10n.yaml` à la racine de `playshop_app/`
(remplace `lib/main.dart` et `test/widget_test.dart` : supprimez-les).

## 1. Dépendances
```
flutter pub add flutter_riverpod go_router dio flutter_secure_storage shared_preferences flutter_svg intl
flutter pub add flutter_localizations --sdk=flutter
```
(`pub add` choisit les versions compatibles avec votre SDK.)

## 2. pubspec.yaml — section `flutter:`
```yaml
flutter:
  uses-material-design: true
  generate: true          # génération des localisations
  assets:
    - assets/icons/filled/
    - assets/icons/outline/
  # fonts:                # Inter (à confirmer par la charte)
  #   - family: Inter
  #     fonts:
  #       - asset: assets/fonts/Inter-Regular.ttf
  #       - asset: assets/fonts/Inter-SemiBold.ttf
  #         weight: 600
```

## 3. Générer les localisations puis lancer
```
flutter gen-l10n
flutter run -t lib/main_dev.dart
flutter run -t lib/main_staging.dart
flutter run -t lib/main_prod.dart --release
```
`flutter gen-l10n` crée `lib/app/l10n/generated/app_localizations.dart`
(importé par le thème d'erreurs, les widgets d'état et `app.dart`).

## 4. Vérifier
```
flutter analyze
flutter test
```

## À faire côté natif (pas fait ici)
- Flavors Android/iOS (applicationId/bundle id distincts par environnement).
- Android : `minSdk` exigé par flutter_secure_storage.
