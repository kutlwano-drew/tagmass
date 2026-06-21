import 'package:flutter/material.dart';
import 'package:tagmass/providers/track_queue_provider.dart';
// FIXED: Replace 'your_project_name' with the actual name from your pubspec.yaml
import 'package:tagmass/ui/workbench_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  final queueManager = TrackQueueManager();
  
  runApp(
    TagMassApp(manager: queueManager),
  );
}

class TagMassApp extends StatefulWidget {
  // FIXED: Explicit matching constructor parameter typing
  final TrackQueueManager manager;
  
  const TagMassApp({Key? key, required this.manager}) : super(key: key);

  @override
  State<TagMassApp> createState() => _TagMassAppState();
}

class _TagMassAppState extends State<TagMassApp> {
  late final TrackQueueManager _manager;

  @override
  void initState() {
    super.initState();
    _manager = widget.manager;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TagMass',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF6366F1),
        scaffoldBackgroundColor: const Color(0xFF121214),
        fontFamily: 'Roboto',
      ),
      home: ListenableBuilder(
        listenable: _manager,
        builder: (context, _) {
          return WorkbenchScreen(
            manager: _manager,
          );
        },
      ),
    );
  }
}