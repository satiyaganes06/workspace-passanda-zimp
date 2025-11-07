import 'package:flutter/material.dart';

class NonceInputAlert extends StatefulWidget {
  const NonceInputAlert({super.key});

  @override
  State<StatefulWidget> createState() => _NonceInputAlertState();
}

class _NonceInputAlertState extends State<NonceInputAlert> {
  TextEditingController textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, children: [
              Text("Enter Text", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(controller: textEditingController),
              const SizedBox(height: 32),
              Row(children: [
                const Spacer(),
                TextButton(onPressed: () => Navigator.pop(context, textEditingController.text), child: const Text("OK"))
              ]),
            ])));
  }
}
