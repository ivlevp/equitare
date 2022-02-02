import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class RideDetails extends StatefulWidget {
  RideDetails(this.appBloc, {Key? key})
      : _min = DateTime.now().hour * 60 + DateTime.now().minute,
        super(key: key) {
    Globals().userRide = appBloc.buildRide(
        fromTime: DateTime.now().millisecondsSinceEpoch,
        toTime: DateTime.now()
            .add(const Duration(minutes: 30))
            .millisecondsSinceEpoch,
        price: 100);
  }
  final ApplicationBloc appBloc;
  final textController = TextEditingController(text: '100');
  final int _min;

  @override
  createState() => RideDetailsState();

  static String getTimeString(int millisecondsSinceEpoch) {
    final d = DateTime.fromMillisecondsSinceEpoch(millisecondsSinceEpoch);
    int minutes = d.hour * 60 + d.minute;
    return getTimeStringMinutes(minutes);
  }

  static String getTimeStringMinutes(int value) {
    final int hour = value ~/ 60;
    final int minutes = value % 60;
    return '${hour.toString().padLeft(2, "0")}:${minutes.toString().padLeft(2, "0")}';
  }

  static String getRideTimeString(UserRide ride) =>
      'Выезд с ${RideDetails.getTimeString(ride.fromTime)} по ${RideDetails.getTimeString(ride.toTime)}';
}

class RideDetailsState extends State<RideDetails> {
  @override
  void dispose() {
    widget.textController.dispose();
    super.dispose();
  }

  RangeValues get _rideTime {
    final s = DateTime.fromMillisecondsSinceEpoch(Globals().userRide!.fromTime);
    final e = DateTime.fromMillisecondsSinceEpoch(Globals().userRide!.toTime);
    var res = RangeValues((s.hour * 60 + s.minute).toDouble(),
        (e.hour * 60 + e.minute).toDouble());
    if (res.end < res.start) {
      res = RangeValues((s.hour * 60 + s.minute).toDouble(),
          (s.hour * 60 + s.minute).toDouble());
    }
    return res;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      height: 200,
      child: Column(children: [
        RangeSlider(
          values: _rideTime,
          min: widget._min.toDouble(),
          max: 1440,
          divisions: 96,
          labels: RangeLabels(
            RideDetails.getTimeStringMinutes(_rideTime.start.round()),
            RideDetails.getTimeStringMinutes(_rideTime.end.round()),
          ),
          onChanged: (values) {
            setState(() {
              final ApplicationBloc appBloc = widget.appBloc;
              final d = DateTime.now();
              final start = DateTime(d.year, d.month, d.day, values.start ~/ 60,
                  values.start.toInt() % 60);
              final end = DateTime(d.year, d.month, d.day, values.end ~/ 60,
                  values.end.toInt() % 60);
              Globals().userRide = appBloc.buildRide(
                  fromTime: start.millisecondsSinceEpoch,
                  toTime: end.millisecondsSinceEpoch);
            });
          },
        ),
        Text(RideDetails.getRideTimeString(Globals().userRide!)),
        const SizedBox(height: 10),
        const Divider(),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Row(children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () {
                final ApplicationBloc appBloc = widget.appBloc;
                if (Globals().userRide!.price > 50) {
                  setState(() {
                    Globals().userRide = appBloc.buildRide(
                        price: Globals().userRide!.price - 25);
                    widget.textController.text =
                        Globals().userRide!.price.toStringAsFixed(0);
                  });
                }
              },
            ),
            TextField(
              controller: widget.textController,
              keyboardType: TextInputType.number,
              onChanged: (String v) {
                Globals().userRide =
                    widget.appBloc.buildRide(price: double.tryParse(v));
              },
              decoration: InputDecoration(
                  constraints: const BoxConstraints.tightFor(width: 80.0),
                  border: const OutlineInputBorder(),
                  labelText: 'Price'.tr,
                  suffixText: 'r.'.tr),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  final ApplicationBloc appBloc = widget.appBloc;
                  Globals().userRide =
                      appBloc.buildRide(price: Globals().userRide!.price + 25);
                  widget.textController.text =
                      Globals().userRide!.price.toStringAsFixed(0);
                });
              },
            )
          ])
        ]),
      ]));
}
