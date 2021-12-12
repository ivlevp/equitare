import 'dart:convert' as convert;

import 'package:equitare/src/models/location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Test Location', (WidgetTester tester) async {
    {
      Location l = Location.empty();
      var j = l.toJson();
      var jsonEnc = convert.jsonEncode(j);
      tester.printToConsole(jsonEnc.toString());
      var jsonDec = convert.jsonDecode(jsonEnc);
      Location lj = Location.fromJson(jsonDec);
      tester.printToConsole(lj.toString());
    }
    {
      Location l = Location(lat: 10, lng: 0);
      var j = l.toJson();
      var jsonEnc = convert.jsonEncode(j);
      tester.printToConsole(jsonEnc.toString());
      var jsonDec = convert.jsonDecode(jsonEnc);
      Location lj = Location.fromJson(jsonDec);
      tester.printToConsole(lj.toString());
    }
  });
}
