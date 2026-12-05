import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @imagesTab.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get imagesTab;

  /// No description provided for @videosTab.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videosTab;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save & share statuses'**
  String get appSubtitle;

  /// No description provided for @recentStatuses.
  ///
  /// In en, this message translates to:
  /// **'Recent statuses'**
  String get recentStatuses;

  /// No description provided for @statusGridHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a status to view, save or share'**
  String get statusGridHint;

  /// No description provided for @noImagesTitle.
  ///
  /// In en, this message translates to:
  /// **'No image statuses yet'**
  String get noImagesTitle;

  /// No description provided for @noVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'No video statuses yet'**
  String get noVideosTitle;

  /// No description provided for @noStatusesText.
  ///
  /// In en, this message translates to:
  /// **'Watch a status in WhatsApp, then come back here to save or share it.'**
  String get noStatusesText;

  /// No description provided for @openWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get openWhatsApp;

  /// No description provided for @whatsAppNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp isn\'t installed on this device'**
  String get whatsAppNotInstalled;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow access to statuses'**
  String get permissionTitle;

  /// No description provided for @permissionCardText.
  ///
  /// In en, this message translates to:
  /// **'To show statuses, WS Saver needs access to WhatsApp\'s status folder. Your files stay on your device.'**
  String get permissionCardText;

  /// No description provided for @allowPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow Permission'**
  String get allowPermission;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @permissionDialogHeading.
  ///
  /// In en, this message translates to:
  /// **'To Get All Status'**
  String get permissionDialogHeading;

  /// No description provided for @permissionDialogSubHeading.
  ///
  /// In en, this message translates to:
  /// **'Allow access to \'.Statuses\' folder'**
  String get permissionDialogSubHeading;

  /// No description provided for @permissionDialogOlderAndroid.
  ///
  /// In en, this message translates to:
  /// **'To get all status, you need to allow access to the \'Media\' folder.'**
  String get permissionDialogOlderAndroid;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveAgain.
  ///
  /// In en, this message translates to:
  /// **'Save again'**
  String get saveAgain;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @imageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved successfully!'**
  String get imageSaved;

  /// No description provided for @videoSaved.
  ///
  /// In en, this message translates to:
  /// **'Video saved successfully!'**
  String get videoSaved;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app looks'**
  String get themeSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @howToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get howToUse;

  /// No description provided for @howToUseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'3 quick steps to save'**
  String get howToUseSubtitle;

  /// No description provided for @howToUseStep1.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get howToUseStep1;

  /// No description provided for @howToUseStep2.
  ///
  /// In en, this message translates to:
  /// **'Watch the full status'**
  String get howToUseStep2;

  /// No description provided for @howToUseStep3.
  ///
  /// In en, this message translates to:
  /// **'Open WS Saver'**
  String get howToUseStep3;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @shareAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell your friends'**
  String get shareAppSubtitle;

  /// No description provided for @shareAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Now you can download and share your friends\' statuses with this app. Download it here for free'**
  String get shareAppMessage;

  /// No description provided for @shareAppSubject.
  ///
  /// In en, this message translates to:
  /// **'Download and share statuses with WS Saver'**
  String get shareAppSubject;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// No description provided for @whatsAppNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'There was an error granting permission. If you haven\'t set up WhatsApp yet, please make sure you have installed and configured it properly.'**
  String get whatsAppNotSetUp;

  /// No description provided for @techErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical Error'**
  String get techErrorTitle;

  /// No description provided for @techErrorText.
  ///
  /// In en, this message translates to:
  /// **'A technical error has occurred. Please try again later.'**
  String get techErrorText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
