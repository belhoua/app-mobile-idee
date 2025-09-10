# Polices de l'application Idée

Ce dossier contient les polices utilisées par l'application.

## Polices requises

L'application utilise la police **Poppins** qui doit être téléchargée et placée dans ce dossier :

### Poppins (Google Fonts)
- **Poppins-Regular.ttf** - Police normale
- **Poppins-Medium.ttf** - Police moyenne (weight: 500)
- **Poppins-SemiBold.ttf** - Police semi-grasse (weight: 600)
- **Poppins-Bold.ttf** - Police grasse (weight: 700)

## Installation des polices

1. **Télécharger Poppins** depuis Google Fonts :
   - Aller sur https://fonts.google.com/specimen/Poppins
   - Télécharger la famille de polices
   - Extraire les fichiers .ttf

2. **Placer les fichiers** dans ce dossier :
   ```
   assets/fonts/
   ├── Poppins-Regular.ttf
   ├── Poppins-Medium.ttf
   ├── Poppins-SemiBold.ttf
   └── Poppins-Bold.ttf
   ```

3. **Vérifier la configuration** dans `pubspec.yaml` :
   ```yaml
   fonts:
     - family: Poppins
       fonts:
         - asset: assets/fonts/Poppins-Regular.ttf
         - asset: assets/fonts/Poppins-Medium.ttf
           weight: 500
         - asset: assets/fonts/Poppins-SemiBold.ttf
           weight: 600
         - asset: assets/fonts/Poppins-Bold.ttf
           weight: 700
   ```

## Alternative temporaire

Si les polices ne sont pas disponibles, l'application utilisera automatiquement la police système par défaut.

## Note

Les polices Poppins sont sous licence Open Font License et peuvent être utilisées librement dans des projets commerciaux. 