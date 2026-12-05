// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get imagesTab => 'Images';

  @override
  String get videosTab => 'Videos';

  @override
  String get appSubtitle => 'Save & share statuses';

  @override
  String get recentStatuses => 'Recent statuses';

  @override
  String get statusGridHint => 'Tap a status to view, save or share';

  @override
  String get noImagesTitle => 'No image statuses yet';

  @override
  String get noVideosTitle => 'No video statuses yet';

  @override
  String get noStatusesText =>
      'Watch a status in WhatsApp, then come back here to save or share it.';

  @override
  String get openWhatsApp => 'Open WhatsApp';

  @override
  String get whatsAppNotInstalled => 'WhatsApp isn\'t installed on this device';

  @override
  String get permissionTitle => 'Allow access to statuses';

  @override
  String get permissionCardText =>
      'To show statuses, WS Saver needs access to WhatsApp\'s status folder. Your files stay on your device.';

  @override
  String get allowPermission => 'Allow Permission';

  @override
  String get allow => 'Allow';

  @override
  String get permissionDialogHeading => 'To Get All Status';

  @override
  String get permissionDialogSubHeading =>
      'Allow access to \'.Statuses\' folder';

  @override
  String get permissionDialogOlderAndroid =>
      'To get all status, you need to allow access to the \'Media\' folder.';

  @override
  String get save => 'Save';

  @override
  String get saveAgain => 'Save again';

  @override
  String get share => 'Share';

  @override
  String get saved => 'Saved';

  @override
  String get imageSaved => 'Image saved successfully!';

  @override
  String get videoSaved => 'Video saved successfully!';

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get generalSection => 'General';

  @override
  String get theme => 'Theme';

  @override
  String get themeSubtitle => 'Choose how the app looks';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get howToUse => 'How to use';

  @override
  String get howToUseSubtitle => '3 quick steps to save';

  @override
  String get howToUseStep1 => 'Open WhatsApp';

  @override
  String get howToUseStep2 => 'Watch the full status';

  @override
  String get howToUseStep3 => 'Open WS Saver';

  @override
  String get shareApp => 'Share App';

  @override
  String get shareAppSubtitle => 'Tell your friends';

  @override
  String get shareAppMessage =>
      'Now you can download and share your friends\' statuses with this app. Download it here for free';

  @override
  String get shareAppSubject => 'Download and share statuses with WS Saver';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get errorTitle => 'Error';

  @override
  String get whatsAppNotSetUp =>
      'There was an error granting permission. If you haven\'t set up WhatsApp yet, please make sure you have installed and configured it properly.';

  @override
  String get techErrorTitle => 'Technical Error';

  @override
  String get techErrorText =>
      'A technical error has occurred. Please try again later.';
}
