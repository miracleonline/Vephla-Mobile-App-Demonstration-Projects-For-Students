import 'package:flutter/material.dart'; 
import 'core/di/injection_container.dart'; 
import 'app.dart'; 
Future<void> main() async { 
WidgetsFlutterBinding.ensureInitialized(); 
await setupDependencies(); 
runApp(const TaskFlowApp()); 
} 