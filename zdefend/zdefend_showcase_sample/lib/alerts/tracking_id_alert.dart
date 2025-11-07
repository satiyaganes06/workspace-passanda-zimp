import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:zdefend_flutter/zdefend.dart';

class TrackingIDAlert extends StatefulWidget {
  const TrackingIDAlert({super.key});

  @override
  State<TrackingIDAlert> createState() => _TrackingIDAlertState();
}

class _TrackingIDAlertState extends State<TrackingIDAlert> {
  final id1FieldController = TextEditingController();
  final id2FieldController = TextEditingController();

  @override
  void dispose() {
    id1FieldController.dispose();
    id2FieldController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(spacing: 8, children: [
            Text('Set Tracking IDs',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            TextField(
              controller: id1FieldController,
              decoration: const InputDecoration(hintText: 'ID 1'),
            ),
            const SizedBox(height: 16),
            TextField(controller: id2FieldController, decoration: const InputDecoration(hintText: 'ID 2')),
            const SizedBox(height: 32),
            Row(children: [const Spacer(), TextButton(onPressed: () => _onSubmit(context), child: const Text("OK"))]),
          ])),
      //actions: [)],
    );
  }

  void _onSubmit(BuildContext context) {
    ZDefend.setTrackingIds(id1FieldController.text, id2FieldController.text)
        .then((value) => Navigator.pop(context, {
              "ids": [id1FieldController.text, id2FieldController.text]
            }))
        .onError((error, stackTrace) {
      log(error.toString());
      Navigator.pop(context, {"error": error});
    });
  }
}
