import 'package:catcher/catcher.dart';

import 'src/app.dart';

void main() {
  CatcherOptions debugOptions = CatcherOptions(
    DialogReportMode(),
    [
      ConsoleHandler(handleWhenRejected: true),
      EmailManualHandler(
        ['equitare@fire.fundersclub.com'],
        enableStackTrace: true,
        enableCustomParameters: false,
        enableDeviceParameters: false,
        enableApplicationParameters: false,
        printLogs: false,
        sendHtml: true,
        emailTitle: 'From Catcher',
        emailHeader: 'Описание бага: все сломалось!',
      )
    ],
    localizationOptions: [
      LocalizationOptions.buildDefaultRussianOptions(),
    ],
    screenshotsPath: '/data/user/0/com.ivlev.equitare/cache',
  );

  Catcher(
      rootWidget: App(),
      debugConfig: debugOptions,
      releaseConfig: debugOptions);
}
