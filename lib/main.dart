import 'package:catcher/catcher.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import 'src/app.dart';

void main() async {
  await GetStorage.init();

  CatcherOptions debugOptions = CatcherOptions(
    DialogReportMode(),
    [ConsoleHandler(handleWhenRejected: true), GithubEmailHandler()],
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

class GithubEmailHandler extends EmailManualHandler {
  GithubEmailHandler()
      : super(
          ['equitare@fire.fundersclub.com'],
          sendHtml: true,
          printLogs: false,
          emailTitle: 'From Catcher',
          emailHeader: 'Описание бага: все сломалось!',
          enableDeviceParameters: false,
          enableApplicationParameters: false,
          enableStackTrace: true,
          enableCustomParameters: false,
        );

  @override
  Future<bool> handle(Report report, BuildContext? context) async {
    // Need escape special characters for GitHub, e.g. #1 is a reference to issue #1
    final stackTrace = report.stackTrace.toString().replaceAll('#', '=');
    var _report = Report(
        report.error,
        stackTrace,
        report.dateTime,
        report.deviceParameters,
        report.applicationParameters,
        report.customParameters,
        report.errorDetails,
        report.platformType,
        report.screenshot);
    return super.handle(_report, context);
  }
}
