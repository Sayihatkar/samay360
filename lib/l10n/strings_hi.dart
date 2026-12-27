import 'app_strings.dart';

class StringsHi extends AppStrings {
  const StringsHi();

  @override
  String get repeat => 'दोहराएँ';
  @override
  String get repeatNone => 'नहीं';
  @override
  String get repeatDaily => 'हर दिन';
  @override
  String get repeatWeekly => 'हर हफ़्ते';
  @override
  String get repeatMonthly => 'हर महीने';
  @override
  String get repeatYearly => 'हर साल';
  @override
  String get repeatNote =>
      'पूरा करने पर अगला काम बन जाता है। बाकी वाले काम को हटाने पर दोहराना रुक जाता है।';
  @override
  String get search => 'खोजें';
  @override
  String get searchHint => 'शीर्षक और नोट्स में खोजें';
  @override
  String get noResults => 'कोई मिलता-जुलता काम नहीं';
  @override
  String get sortBy => 'क्रम बदलें';
  @override
  String get sortDate => 'तारीख';
  @override
  String get sortTitle => 'शीर्षक';
  @override
  String get sortNewest => 'नए पहले';
  @override
  String get recycleBin => 'रीसायकल बिन';
  @override
  String get recycleBinEmpty => 'रीसायकल बिन खाली है';
  @override
  String get recycleBinNote =>
      'हटाए गए काम तब तक यहाँ रहते हैं जब तक आप उन्हें न मिटाएँ।';
  @override
  String get restore => 'वापस लाएँ';
  @override
  String get deleteForever => 'हमेशा के लिए मिटाएँ';
  @override
  String get deleteForeverBody => 'इसे वापस नहीं लाया जा सकता।';
  @override
  String get emptyBin => 'बिन खाली करें';
  @override
  String get emptyBinBody =>
      'रीसायकल बिन के सभी काम मिट जाएँगे। इन्हें वापस नहीं लाया जा सकता।';
  @override
  String get reminders => 'रिमाइंडर';
  @override
  String get reminder => 'याद';
  @override
  String get channelDescription => 'समय वाले कामों की सूचना';
  @override
  String get reminderNeedsTime => 'रिमाइंडर के लिए समय जोड़ें।';
  @override
  String get reminderWillRing => 'इस समय के लिए रिमाइंडर लगाया जाएगा।';
  @override
  String get reminderPast => 'यह समय निकल चुका है, इसलिए रिमाइंडर नहीं आएगा।';
  @override
  String get remindersOff => 'रिमाइंडर बंद हैं';
  @override
  String get remindersOffBody => 'सूचनाओं की अनुमति देने के लिए टैप करें।';
  @override
  String get allowNotificationsTitle => 'सूचनाओं की अनुमति दें?';
  @override
  String get allowNotificationsBody =>
      'काम याद दिलाने के लिए SAMAY360 को यह अनुमति चाहिए। रिमाइंडर आपके फ़ोन पर ही बनते हैं, इंटरनेट नहीं चाहिए।';
  @override
  String get openSettingsBody =>
      'Android सेटिंग्स में SAMAY360 की सूचनाएँ चालू करें।';
  @override
  String get exactTitle => 'ठीक समय पर याद दिलाएँ?';
  @override
  String get exactBody =>
      'SAMAY360 के लिए "अलार्म और रिमाइंडर" की अनुमति दें। इसके बिना रिमाइंडर देर से आ सकता है।';
  @override
  String get allow => 'अनुमति दें';
  @override
  String get notNow => 'अभी नहीं';
  @override
  String get openSettings => 'सेटिंग्स खोलें';
  @override
  String get notifications => 'सूचनाएँ';
  @override
  String get onTimeAlarms => 'समय पर अलार्म';
  @override
  String get allowed => 'अनुमति है';
  @override
  String get notAllowed => 'अनुमति नहीं है';
  @override
  String get soundSettings => 'आवाज़ और कंपन';
  @override
  String get soundNote =>
      'आपके जवाब देने तक अलार्म की तरह, अलार्म वॉल्यूम पर बजता है। डू नॉट डिस्टर्ब की सेटिंग्स लागू रहती हैं।';
  @override
  String get testReminder => 'रिमाइंडर जाँचें';
  @override
  String get testReminderHint =>
      'लगभग 30 सेकंड में बजेगा। आप ऐप बंद कर सकते हैं।';
  @override
  String get testScheduled => 'जाँच रिमाइंडर लगाया गया';
  @override
  String get testReminderTitle => 'SAMAY360 जाँच';
  @override
  String get testReminderBody => 'इस फ़ोन पर रिमाइंडर काम कर रहे हैं।';
  @override
  String get batteryTitle => 'अगर रिमाइंडर देर से आएँ या न आएँ';
  @override
  String get batteryNote =>
      'फ़ोन की बैटरी सेटिंग्स में SAMAY360 को बैकग्राउंड में चलने दें। फ़ोर्स स्टॉप के बाद ऐप एक बार खोलें।';
  @override
  String get reminderFailed => 'इस फ़ोन पर रिमाइंडर नहीं लग सके';
  @override
  String get goodMorning => 'सुप्रभात';
  @override
  String get goodAfternoon => 'नमस्कार';
  @override
  String get goodEvening => 'शुभ संध्या';
  @override
  String get todaysProgress => 'आज की प्रगति';
  @override
  String get progressNone => 'दिन शुरू करने के लिए एक काम जोड़ें।';
  @override
  String get progressGoing => 'एक-एक करके काम पूरे करते रहें।';
  @override
  String get progressDone => 'आज के सभी काम पूरे!';
  @override
  String get todaysTasks => 'आज के काम';
  @override
  String get noTasks => 'अभी कोई काम नहीं है। आज का पहला काम जोड़ें।';
  @override
  String get upcoming => 'आने वाले काम';
  @override
  String get noUpcoming => 'आने वाले दिनों के लिए कुछ तय नहीं है।';
  @override
  String get openPlanner => 'प्लानर खोलें';
  @override
  String get noTasksOnDay => 'इस दिन कोई काम नहीं है।';
  @override
  String get navHome => 'होम';
  @override
  String get navPlanner => 'प्लानर';
  @override
  String get navAdd => 'जोड़ें';
  @override
  String get navReports => 'रिपोर्ट';
  @override
  String get navProfile => 'प्रोफ़ाइल';
  @override
  String get addTask => 'काम जोड़ें';
  @override
  String get editTask => 'काम बदलें';
  @override
  String get taskTitle => 'आपको क्या करना है?';
  @override
  String get titleRequired => 'कृपया काम लिखें';
  @override
  String get date => 'तारीख';
  @override
  String get today => 'आज';
  @override
  String get tomorrow => 'कल';
  @override
  String get pickDate => 'तारीख चुनें';
  @override
  String get time => 'समय';
  @override
  String get addTime => 'समय जोड़ें';
  @override
  String get removeTime => 'समय हटाएँ';
  @override
  String get category => 'श्रेणी';
  @override
  String get categoryPersonal => 'निजी';
  @override
  String get categoryWork => 'दफ़्तर';
  @override
  String get categoryHome => 'घर';
  @override
  String get categoryHealth => 'सेहत';
  @override
  String get categoryMoney => 'पैसे';
  @override
  String get important => 'ज़रूरी';
  @override
  String get notes => 'नोट (वैकल्पिक)';
  @override
  String get save => 'सहेजें';
  @override
  String get cancel => 'रद्द करें';
  @override
  String get delete => 'हटाएँ';
  @override
  String get undo => 'वापस लाएँ';
  @override
  String get taskSaved => 'काम सहेजा गया';
  @override
  String get taskDeleted => 'काम हटा दिया गया';
  @override
  String get overdue => 'समय बीत चुका';
  @override
  String get overdueNow => 'अभी बकाया';
  @override
  String get all => 'सभी';
  @override
  String get pending => 'बाकी';
  @override
  String get completed => 'पूरे';
  @override
  String get previousWeek => 'पिछला सप्ताह';
  @override
  String get nextWeek => 'अगला सप्ताह';
  @override
  String get last7Days => 'पिछले 7 दिन';
  @override
  String get last30Days => 'पिछले 30 दिन';
  @override
  String get completionRate => 'पूरा करने की दर';
  @override
  String get completedChart => 'पिछले 7 दिनों में पूरे हुए';
  @override
  String get byCategory => 'श्रेणी के अनुसार काम';
  @override
  String get noReportData => 'इस अवधि में अभी कोई काम नहीं है।';
  @override
  String get settings => 'सेटिंग्स';
  @override
  String get yourName => 'आपका नाम';
  @override
  String get addYourName => 'अपना नाम जोड़ें';
  @override
  String get nameHint => 'केवल अभिवादन में दिखेगा';
  @override
  String get language => 'भाषा';
  @override
  String get theme => 'थीम';
  @override
  String get systemDefault => 'फ़ोन के अनुसार';
  @override
  String get lightTheme => 'हल्की';
  @override
  String get darkTheme => 'गहरी';
  @override
  String get about => 'ऐप के बारे में';
  @override
  String get privacyTitle => 'आपका डेटा इसी फ़ोन में रहता है';
  @override
  String get privacyText =>
      'बिना इंटरनेट चलता है। डेटाबेस एन्क्रिप्टेड है; आने वाले रिमाइंडर का पाठ दिखाने के लिए ऐप अलग से भी रखता है। ऐप हटाने पर डेटा मिट जाता है।';
  @override
  String get licences => 'ओपन-सोर्स लाइसेंस';
  @override
  String get version => 'संस्करण';
  @override
  String get startupError =>
      'SAMAY360 आपका डेटा नहीं खोल सका। कुछ भी हटाया नहीं गया है।';
  @override
  String get retry => 'फिर कोशिश करें';
}
