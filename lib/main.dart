import 'package:catcher/catcher.dart';

import 'src/app.dart';

void main() {
  CatcherOptions debugOptions = CatcherOptions(
    DialogReportMode(),
    [
      ConsoleHandler(),
      EmailManualHandler(
        ['equitare@fire.fundersclub.com'],
        enableStackTrace: false,
        enableCustomParameters: false,
        enableDeviceParameters: false,
        enableApplicationParameters: false,
        printLogs: false,
        sendHtml: true,
        emailTitle: 'From Catcher',
        emailHeader: 'Описание бага',
      )
    ],
    screenshotsPath: '/data/user/0/com.ivlev.equitare/cache',
  );

  Catcher(
      rootWidget: App(),
      debugConfig: debugOptions,
      releaseConfig: debugOptions);
}
