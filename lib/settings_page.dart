import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {

  final int focusTime;
  final int breakTime;
  final int longBreakTime;

  const SettingsPage({
    super.key,
    required this.focusTime,
    required this.breakTime,
    required this.longBreakTime,
  });

  @override
  State<SettingsPage> createState() =>
      _SettingsPageState();
}

class _SettingsPageState
    extends State<SettingsPage> {

  late TextEditingController
  focusController;

  late TextEditingController
  breakController;

  late TextEditingController
  longBreakController;

  @override
  void initState() {
    super.initState();

    focusController =
        TextEditingController(
          text:
          widget.focusTime.toString(),
        );

    breakController =
        TextEditingController(
          text:
          widget.breakTime.toString(),
        );

    longBreakController =
        TextEditingController(
          text: widget.longBreakTime
              .toString(),
        );
  }

  void saveSettings() {

    Navigator.pop(
      context,
      {
        "focus":
        int.tryParse(
            focusController
                .text) ??
            5,

        "break":
        int.tryParse(
            breakController
                .text) ??
            5,

        "longBreak":
        int.tryParse(
            longBreakController
                .text) ??
            15,
      },
    );
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
        const Text("Settings"),
      ),
      body: Padding(
        padding:
        const EdgeInsets.all(
            20),
        child: Column(
          children: [

            TextField(
              controller:
              focusController,
              keyboardType:
              TextInputType
                  .number,
              decoration:
              const InputDecoration(
                labelText:
                "Focus Time",
              ),
            ),

            const SizedBox(
                height: 20),

            TextField(
              controller:
              breakController,
              keyboardType:
              TextInputType
                  .number,
              decoration:
              const InputDecoration(
                labelText:
                "Break Time",
              ),
            ),

            const SizedBox(
                height: 20),

            TextField(
              controller:
              longBreakController,
              keyboardType:
              TextInputType
                  .number,
              decoration:
              const InputDecoration(
                labelText:
                "Long Break Time",
              ),
            ),

            const SizedBox(
                height: 30),

            SizedBox(
              width:
              double.infinity,
              child:
              ElevatedButton(
                onPressed:
                saveSettings,
                child:
                const Text(
                    "Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {

    focusController.dispose();
    breakController.dispose();
    longBreakController.dispose();

    super.dispose();
  }
}