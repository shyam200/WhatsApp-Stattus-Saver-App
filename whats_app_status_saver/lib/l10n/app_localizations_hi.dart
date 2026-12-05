// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get imagesTab => 'फ़ोटो';

  @override
  String get videosTab => 'वीडियो';

  @override
  String get appSubtitle => 'स्टेटस सेव और शेयर करें';

  @override
  String get recentStatuses => 'हाल के स्टेटस';

  @override
  String get statusGridHint =>
      'देखने, सेव या शेयर करने के लिए किसी स्टेटस पर टैप करें';

  @override
  String get noImagesTitle => 'अभी कोई फ़ोटो स्टेटस नहीं है';

  @override
  String get noVideosTitle => 'अभी कोई वीडियो स्टेटस नहीं है';

  @override
  String get noStatusesText =>
      'WhatsApp में कोई स्टेटस देखें, फिर उसे सेव या शेयर करने के लिए यहाँ वापस आएँ।';

  @override
  String get openWhatsApp => 'WhatsApp खोलें';

  @override
  String get whatsAppNotInstalled => 'इस डिवाइस पर WhatsApp इंस्टॉल नहीं है';

  @override
  String get permissionTitle => 'स्टेटस तक पहुँच की अनुमति दें';

  @override
  String get permissionCardText =>
      'स्टेटस दिखाने के लिए WS Saver को WhatsApp के स्टेटस फ़ोल्डर तक पहुँच चाहिए। आपकी फ़ाइलें आपके डिवाइस पर ही रहती हैं।';

  @override
  String get allowPermission => 'अनुमति दें';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get permissionDialogHeading => 'सभी स्टेटस पाने के लिए';

  @override
  String get permissionDialogSubHeading =>
      '\'.Statuses\' फ़ोल्डर तक पहुँच की अनुमति दें';

  @override
  String get permissionDialogOlderAndroid =>
      'सभी स्टेटस पाने के लिए आपको \'Media\' फ़ोल्डर तक पहुँच की अनुमति देनी होगी।';

  @override
  String get save => 'सेव करें';

  @override
  String get saveAgain => 'फिर से सेव करें';

  @override
  String get share => 'शेयर करें';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get imageSaved => 'फ़ोटो सफलतापूर्वक सेव हो गई!';

  @override
  String get videoSaved => 'वीडियो सफलतापूर्वक सेव हो गया!';

  @override
  String get preferencesSection => 'पसंद';

  @override
  String get generalSection => 'सामान्य';

  @override
  String get theme => 'थीम';

  @override
  String get themeSubtitle => 'चुनें कि ऐप कैसा दिखे';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get howToUse => 'इस्तेमाल कैसे करें';

  @override
  String get howToUseSubtitle => 'सेव करने के 3 आसान स्टेप';

  @override
  String get howToUseStep1 => 'WhatsApp खोलें';

  @override
  String get howToUseStep2 => 'पूरा स्टेटस देखें';

  @override
  String get howToUseStep3 => 'WS Saver खोलें';

  @override
  String get shareApp => 'ऐप शेयर करें';

  @override
  String get shareAppSubtitle => 'दोस्तों को बताएँ';

  @override
  String get shareAppMessage =>
      'अब आप इस ऐप से अपने दोस्तों के स्टेटस डाउनलोड और शेयर कर सकते हैं। यहाँ से मुफ़्त में डाउनलोड करें';

  @override
  String get shareAppSubject => 'WS Saver से स्टेटस डाउनलोड और शेयर करें';

  @override
  String version(String version) {
    return 'वर्ज़न $version';
  }

  @override
  String get errorTitle => 'त्रुटि';

  @override
  String get whatsAppNotSetUp =>
      'अनुमति देने में त्रुटि हुई। अगर आपने अभी तक WhatsApp सेट अप नहीं किया है, तो कृपया पक्का करें कि वह सही तरीके से इंस्टॉल और सेट अप है।';

  @override
  String get techErrorTitle => 'तकनीकी त्रुटि';

  @override
  String get techErrorText =>
      'एक तकनीकी त्रुटि हुई है। कृपया बाद में फिर से कोशिश करें।';
}
