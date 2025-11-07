import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SimulateThreatAlert extends StatefulWidget {
  const SimulateThreatAlert({super.key});

  @override
  State<StatefulWidget> createState() => _SimulateThreatAlertState();
}

class _SimulateThreatAlertState extends State<SimulateThreatAlert> {
  TextEditingController threatIDFieldController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, children: [
              Text('Simulate Threat',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                  controller: threatIDFieldController,
                  decoration: const InputDecoration(hintText: 'Threat ID'),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]),
              const SizedBox(height: 32),
              Row(children: [
                const Spacer(),
                TextButton(
                    onPressed: () => Navigator.pop(context, int.parse(threatIDFieldController.text)),
                    child: const Text("OK"))
              ]),
            ])));
  }
}
