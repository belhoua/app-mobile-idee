import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/app_logo.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _dailyReminders = true;
  bool _weeklyReports = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _selectedTheme = 'Système';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      _notificationsEnabled = themeProvider.notificationsEnabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Paramètres'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Logo de l'application
            Container(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Column(
                children: [
                  AnimatedAppLogo(size: 80),
                  SizedBox(height: AppConstants.paddingMedium),
                  Text(
                    'Paramètres',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Personnalisez votre expérience',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            
            // Section Notifications
            _buildSection(
              title: 'Notifications',
              icon: Icons.notifications,
              children: [
                _buildSwitchTile(
                  title: 'Activer les notifications',
                  subtitle: 'Recevoir des rappels et des idées',
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                    themeProvider.toggleNotifications();
                  },
                ),
                _buildSwitchTile(
                  title: 'Rappels quotidiens',
                  subtitle: 'Une nouvelle idée chaque jour',
                  value: _dailyReminders,
                  onChanged: (value) {
                    setState(() {
                      _dailyReminders = value;
                    });
                  },
                ),
                _buildSwitchTile(
                  title: 'Rapports hebdomadaires',
                  subtitle: 'Résumé de vos activités',
                  value: _weeklyReports,
                  onChanged: (value) {
                    setState(() {
                      _weeklyReports = value;
                    });
                  },
                ),
              ],
            ),

            // Section Apparence
            _buildSection(
              title: 'Apparence',
              icon: Icons.palette,
              children: [
                _buildListTile(
                  title: 'Thème',
                  subtitle: _selectedTheme,
                  icon: Icons.brightness_6,
                  onTap: _showThemeDialog,
                ),
                _buildListTile(
                  title: 'Langue',
                  subtitle: Provider.of<LanguageProvider>(context, listen: false).getCurrentLanguageName(),
                  icon: Icons.language,
                  onTap: _showLanguageDialog,
                ),
              ],
            ),

            // Section Son et Vibration
            _buildSection(
              title: 'Son et Vibration',
              icon: Icons.volume_up,
              children: [
                _buildSwitchTile(
                  title: 'Sons',
                  subtitle: 'Effets sonores dans l\'app',
                  value: _soundEnabled,
                  onChanged: (value) {
                    setState(() {
                      _soundEnabled = value;
                    });
                  },
                ),
                _buildSwitchTile(
                  title: 'Vibration',
                  subtitle: 'Retour haptique',
                  value: _vibrationEnabled,
                  onChanged: (value) {
                    setState(() {
                      _vibrationEnabled = value;
                    });
                  },
                ),
              ],
            ),

            // Section Données
            _buildSection(
              title: 'Données',
              icon: Icons.storage,
              children: [
                _buildListTile(
                  title: 'Exporter mes données',
                  subtitle: 'Sauvegarder vos idées',
                  icon: Icons.download,
                  onTap: _exportData,
                ),
                _buildListTile(
                  title: 'Importer des données',
                  subtitle: 'Restaurer une sauvegarde',
                  icon: Icons.upload,
                  onTap: _importData,
                ),
                _buildListTile(
                  title: 'Effacer toutes les données',
                  subtitle: 'Supprimer définitivement',
                  icon: Icons.delete_forever,
                  onTap: _clearData,
                  isDestructive: true,
                ),
              ],
            ),

            // Section À propos
            _buildSection(
              title: 'À propos',
              icon: Icons.info,
              children: [
                _buildListTile(
                  title: 'Version de l\'app',
                  subtitle: '1.0.0',
                  icon: Icons.app_settings_alt,
                  onTap: () {},
                ),
                _buildListTile(
                  title: 'Politique de confidentialité',
                  subtitle: 'Lire nos conditions',
                  icon: Icons.privacy_tip,
                  onTap: _openPrivacyPolicy,
                ),
                _buildListTile(
                  title: 'Conditions d\'utilisation',
                  subtitle: 'Lire nos conditions',
                  icon: Icons.description,
                  onTap: _openTermsOfService,
                ),
                _buildListTile(
                  title: 'Nous contacter',
                  subtitle: 'Support et feedback',
                  icon: Icons.contact_support,
                  onTap: _contactSupport,
                ),
              ],
            ),

            SizedBox(height: AppConstants.paddingXLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppConstants.paddingLarge,
              vertical: AppConstants.paddingMedium,
            ),
            child: Row(
              children: [
                Icon(icon, color: AppConstants.primaryColor, size: 20),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppConstants.primaryColor,
      ),
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : AppConstants.primaryColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : null,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showThemeDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Choisir le thème'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption('Système', 'Suivre les paramètres système', ThemeMode.system),
            _buildThemeOption('Clair', 'Thème clair', ThemeMode.light),
            _buildThemeOption('Sombre', 'Thème sombre', ThemeMode.dark),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(String title, String subtitle, ThemeMode themeMode) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isSelected = themeProvider.themeMode == themeMode;
    
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: isSelected ? Icon(Icons.check, color: AppConstants.primaryColor) : null,
      onTap: () {
        themeProvider.setThemeMode(themeMode);
        Navigator.pop(context);
      },
    );
  }

  void _showLanguageDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Choisir la langue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('Français', 'Langue française', 'fr'),
            _buildLanguageOption('English', 'English language', 'en'),
            _buildLanguageOption('Español', 'Idioma español', 'es'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String title, String subtitle, String languageCode) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isSelected = languageProvider.getCurrentLanguageCode() == languageCode;
    
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: isSelected ? Icon(Icons.check, color: AppConstants.primaryColor) : null,
      onTap: () {
        languageProvider.changeLanguage(languageCode);
        Navigator.pop(context);
      },
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Export des données...'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }

  void _importData() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Import des données...'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }

  void _clearData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Effacer toutes les données'),
        content: Text('Êtes-vous sûr de vouloir supprimer définitivement toutes vos données ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Données supprimées'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openPrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ouverture de la politique de confidentialité...'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }

  void _openTermsOfService() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ouverture des conditions d\'utilisation...'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }

  void _contactSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ouverture du support...'),
        backgroundColor: AppConstants.primaryColor,
      ),
    );
  }
} 