import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

/// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print("BG Message ID: ${message.messageId}");
  print("BG Data: ${message.data}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MessagingApp());
}

class MessagingApp extends StatelessWidget {
  const MessagingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "In-Class 17",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MessagingHomePage(),
    );
  }
}

class MessagingHomePage extends StatefulWidget {
  const MessagingHomePage({super.key});

  @override
  State<MessagingHomePage> createState() => _MessagingHomePageState();
}

class _MessagingHomePageState extends State<MessagingHomePage> {
  String? lastTitle;
  String? lastBody;
  String lastType = "regular"; // default

  @override
  void initState() {
    super.initState();

    requestPermission();
    setupForegroundListener();
    printFCMToken();
  }

  void requestPermission() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("Notification permission: ${settings.authorizationStatus}");
  }

  void setupForegroundListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("FOREGROUND MESSAGE RECEIVED");
      print("Title: ${message.notification?.title}");
      print("Body: ${message.notification?.body}");
      print("Data: ${message.data}");

      final String type = message.data["type"] ?? "regular";

      setState(() {
        lastTitle = message.notification?.title ?? "No Title";
        lastBody = message.notification?.body ?? "No Body";
        lastType = type;
      });

      showNotificationDialog(message, type);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("USER TAPPED NOTIFICATION");
    });
  }

  void showNotificationDialog(RemoteMessage message, String type) {
    final bool important = type == "important";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: important ? Colors.red[50] : Colors.white,
          title: Text(
            important ? "IMPORTANT ALERT" : "Notification",
            style: TextStyle(
              color: important ? Colors.red : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(message.notification?.body ?? ""),
          actions: [
            TextButton(
              child: const Text("OK"),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      },
    );
  }

  void printFCMToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM TOKEN: $token");
  }

  @override
  Widget build(BuildContext context) {
    final bool important = lastType == "important";

    return Scaffold(
      appBar: AppBar(title: const Text("FCM Demo")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "In-Class Activity 17",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // No notifications yet
              if (lastBody == null)
                const Text(
                  "No notifications received yet.\nSend one from Firebase Console.",
                  textAlign: TextAlign.center,
                ),

              // Display last notification card
              if (lastBody != null)
                Card(
                  color: important ? Colors.red[100] : Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lastType.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: important ? Colors.red : Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          lastTitle ?? "",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(lastBody ?? ""),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
