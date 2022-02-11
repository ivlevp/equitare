import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class RideDetailsModel with ChangeNotifier {
  RideDetailsModel(this.userRide);
  UserRide userRide;

  void setRide(UserRide ride) {
    userRide = ride;
    notifyListeners();
  }
}

class RideDetails extends StatelessWidget {
  RideDetails(
      {required LatLng start,
      required LatLng finish,
      required int endRadius,
      required int userId,
      required int userType,
      Key? key,
      double price = 100})
      : model = RideDetailsModel(UserRide(
            start: start,
            finish: finish,
            userId: userId,
            userType: userType,
            endRadius: endRadius,
            date: DateTime.now().millisecondsSinceEpoch,
            fromTime: DateTime.now().millisecondsSinceEpoch,
            toTime: DateTime.now()
                .add(const Duration(minutes: 30))
                .millisecondsSinceEpoch,
            price: price)),
        super(key: key);

  final RideDetailsModel model;
  final textController = TextEditingController(text: '100');
  final int _min = DateTime.now().hour * 60 + DateTime.now().minute;

  static String getTimeString(int millisecondsSinceEpoch) {
    final d = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
    final minutes = d.hour * 60 + d.minute;
    return getTimeStringMinutes(minutes);
  }

  UserRide _buildRide({int? fromTime, int? toTime, double? price}) => UserRide(
      start: model.userRide.start,
      finish: model.userRide.finish,
      userId: model.userRide.userId,
      userType: model.userRide.userType,
      endRadius: model.userRide.endRadius,
      date: model.userRide.date,
      fromTime: fromTime ?? model.userRide.fromTime,
      toTime: toTime ?? model.userRide.toTime,
      price: price ?? model.userRide.price);

  static String getTimeStringMinutes(int value) {
    final int hour = value ~/ 60;
    final int minutes = value % 60;
    return '${hour.toString().padLeft(2, "0")}:${minutes.toString().padLeft(2, "0")}';
  }

  static String getRideTimeString(UserRide ride) =>
      'Выезд с ${RideDetails.getTimeString(ride.fromTime)} по ${RideDetails.getTimeString(ride.toTime)}';

  RangeValues _rideTime(UserRide userRide) {
    final s = DateTime.fromMillisecondsSinceEpoch(userRide.fromTime);
    final e = DateTime.fromMillisecondsSinceEpoch(userRide.toTime);
    var res = RangeValues((s.hour * 60 + s.minute).toDouble(),
        (e.hour * 60 + e.minute).toDouble());
    if (res.end < res.start) {
      res = RangeValues((s.hour * 60 + s.minute).toDouble(),
          (s.hour * 60 + s.minute).toDouble());
    }
    return res;
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
      create: (_) => model,
      child: Consumer2<ApplicationBloc, RideDetailsModel>(
          builder: (_, appBloc, model, __) => SizedBox(
              height: 200,
              child: Column(children: [
                RangeSlider(
                  values: _rideTime(model.userRide),
                  min: _min.toDouble(),
                  max: 1440,
                  divisions: 96,
                  labels: RangeLabels(
                    RideDetails.getTimeStringMinutes(
                        _rideTime(model.userRide).start.round()),
                    RideDetails.getTimeStringMinutes(
                        _rideTime(model.userRide).end.round()),
                  ),
                  onChanged: (values) {
                    final d = DateTime.now();
                    final start = DateTime(d.year, d.month, d.day,
                        values.start ~/ 60, values.start.toInt() % 60);
                    final end = DateTime(d.year, d.month, d.day,
                        values.end ~/ 60, values.end.toInt() % 60);
                    model.setRide(_buildRide(
                        fromTime: start.millisecondsSinceEpoch,
                        toTime: end.millisecondsSinceEpoch));
                  },
                ),
                Text(RideDetails.getRideTimeString(model.userRide)),
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (model.userRide.price > 50) {
                              model.userRide =
                                  _buildRide(price: model.userRide.price - 25);
                              textController.text =
                                  model.userRide.price.toStringAsFixed(0);
                            }
                          },
                        ),
                        TextField(
                          controller: textController,
                          keyboardType: TextInputType.number,
                          onChanged: (String v) {
                            model.userRide =
                                _buildRide(price: double.tryParse(v));
                          },
                          decoration: InputDecoration(
                              constraints:
                                  const BoxConstraints.tightFor(width: 80.0),
                              border: const OutlineInputBorder(),
                              labelText: 'Price'.tr,
                              suffixText: 'r.'.tr),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            model.userRide =
                                _buildRide(price: model.userRide.price + 25);
                            textController.text =
                                model.userRide.price.toStringAsFixed(0);
                          },
                        )
                      ])
                    ]),
              ]))));
}
