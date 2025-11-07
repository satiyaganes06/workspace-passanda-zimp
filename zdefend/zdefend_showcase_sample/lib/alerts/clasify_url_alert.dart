import 'package:flutter/material.dart';

class ClassifyURLAlert extends StatefulWidget {
  const ClassifyURLAlert({super.key});

  @override
  State<StatefulWidget> createState() => _ClassifyURLAertState();
}

class _ClassifyURLAertState extends State<ClassifyURLAlert> {
  TextEditingController urlFieldCotroller = TextEditingController(text: 'http://');

  @override
  Widget build(BuildContext context) {
    return Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(spacing: 8, children: [
              Text('Classify URL',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: urlFieldCotroller,
                decoration: const InputDecoration(hintText: 'URL Address'),
              ),
              const SizedBox(height: 32),
              Row(children: [
                const Spacer(),
                TextButton(onPressed: () => Navigator.pop(context, urlFieldCotroller.text), child: const Text("OK"))
              ]),
            ])));
  }
}
