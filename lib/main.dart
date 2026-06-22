import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_page.dart';

void main() {
  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pomodoro Timer',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home: const PomodoroPage(),
    );
  }
}

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  Timer? timer;

  bool isRunning = false;
  bool isFocusMode = true;
  bool isLongBreak = false;

  int completedCount = 0;

  int currentFocusSeconds = 5;
  int currentBreakSeconds = 5;
  int currentLongBreakSeconds = 15;

  int remainingSeconds = 5;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      completedCount =
          prefs.getInt("completedCount") ?? 0;

      currentFocusSeconds =
          prefs.getInt("focus") ?? 5;

      currentBreakSeconds =
          prefs.getInt("break") ?? 5;

      currentLongBreakSeconds =
          prefs.getInt("longBreak") ?? 15;

      remainingSeconds = currentFocusSeconds;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
        "completedCount",
        completedCount);

    await prefs.setInt(
        "focus",
        currentFocusSeconds);

    await prefs.setInt(
        "break",
        currentBreakSeconds);

    await prefs.setInt(
        "longBreak",
        currentLongBreakSeconds);
  }

  void startTimer() {
    if (isRunning) return;

    isRunning = true;

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {

        if (remainingSeconds > 0) {

          setState(() {
            remainingSeconds--;
          });

        } else {

          timer.cancel();

          SystemSound.play(
              SystemSoundType.alert);

          switchMode();
        }
      },
    );

    setState(() {});
  }

  void switchMode() {

    setState(() {

      if (isFocusMode) {

        completedCount++;

        saveData();

        if (completedCount % 4 == 0) {

          isLongBreak = true;
          isFocusMode = false;

          remainingSeconds =
              currentLongBreakSeconds;

        } else {

          isLongBreak = false;
          isFocusMode = false;

          remainingSeconds =
              currentBreakSeconds;
        }

      } else {

        isLongBreak = false;
        isFocusMode = true;

        remainingSeconds =
            currentFocusSeconds;
      }

      isRunning = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFocusMode
              ? "Break Finished"
              : isLongBreak
              ? "Long Break Started"
              : "Break Started",
        ),
      ),
    );

    Future.delayed(
      const Duration(milliseconds: 500),
          () {
        startTimer();
      },
    );
  }

  void pauseTimer() {

    timer?.cancel();

    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {

    timer?.cancel();

    setState(() {

      isRunning = false;

      isFocusMode = true;
      isLongBreak = false;

      remainingSeconds =
          currentFocusSeconds;
    });
  }

  void addTenSeconds() {

    setState(() {

      if (isFocusMode) {

        currentFocusSeconds += 10;
        remainingSeconds += 10;

      } else if (isLongBreak) {

        currentLongBreakSeconds += 10;
        remainingSeconds += 10;

      } else {

        currentBreakSeconds += 10;
        remainingSeconds += 10;
      }
    });

    saveData();
  }

  void minusTenSeconds() {

    setState(() {

      if (remainingSeconds <= 10) {
        return;
      }

      if (isFocusMode &&
          currentFocusSeconds > 10) {

        currentFocusSeconds -= 10;
        remainingSeconds -= 10;

      } else if (isLongBreak &&
          currentLongBreakSeconds > 10) {

        currentLongBreakSeconds -= 10;
        remainingSeconds -= 10;

      } else if (currentBreakSeconds > 10) {

        currentBreakSeconds -= 10;
        remainingSeconds -= 10;
      }
    });

    saveData();
  }

  String formatTime(int seconds) {

    int min = seconds ~/ 60;
    int sec = seconds % 60;

    return "${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
  }

  String getModeText() {

    if (isFocusMode) {
      return "🍅 Focus Time";
    }

    if (isLongBreak) {
      return "🌴 Long Break";
    }

    return "☕ Break Time";
  }

  Color getModeColor() {

    if (isFocusMode) {
      return Colors.red;
    }

    if (isLongBreak) {
      return Colors.blue;
    }

    return Colors.green;
  }

  Future<void> openSettings() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          focusTime: currentFocusSeconds,
          breakTime: currentBreakSeconds,
          longBreakTime:
          currentLongBreakSeconds,
        ),
      ),
    );

    if (result != null) {

      setState(() {

        currentFocusSeconds =
        result["focus"];

        currentBreakSeconds =
        result["break"];

        currentLongBreakSeconds =
        result["longBreak"];

        remainingSeconds =
            currentFocusSeconds;
      });

      saveData();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    int totalSeconds;

    if (isFocusMode) {
      totalSeconds =
          currentFocusSeconds;
    } else if (isLongBreak) {
      totalSeconds =
          currentLongBreakSeconds;
    } else {
      totalSeconds =
          currentBreakSeconds;
    }

    final progress =
        remainingSeconds /
            totalSeconds;

    return Scaffold(
        appBar: AppBar(
        title:
        const Text("Pomodoro Timer"),
    centerTitle: true,
    actions: [

    IconButton(
    onPressed: openSettings,
    icon:
    const Icon(Icons.settings),
    )
    ],
    ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [

              Text(
                getModeText(),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight:
                  FontWeight.bold,
                  color: getModeColor(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [

                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      color: getModeColor(),
                    ),

                    Center(
                      child: Text(
                        formatTime(
                            remainingSeconds),
                        style:
                        const TextStyle(
                          fontSize: 48,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Completed: $completedCount",
                style: const TextStyle(
                  fontSize: 22,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Long Break Every 4 Pomodoros",
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly,
                children: [

                  ElevatedButton(
                    onPressed:
                    minusTenSeconds,
                    child:
                    const Text("-10s"),
                  ),

                  ElevatedButton(
                    onPressed:
                    addTenSeconds,
                    child:
                    const Text("+10s"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly,
                children: [

                  ElevatedButton(
                    onPressed:
                    startTimer,
                    child:
                    const Text(
                        "Start"),
                  ),

                  ElevatedButton(
                    onPressed:
                    pauseTimer,
                    child:
                    const Text(
                        "Pause"),
                  ),

                  ElevatedButton(
                    onPressed:
                    resetTimer,
                    child:
                    const Text(
                        "Reset"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}