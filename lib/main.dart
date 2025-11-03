import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'feature/nav/widgets/cash_overflow_dialog.dart';
import 'helper/get_di.dart';
import 'utils/core_export.dart';

/// Global notification plugin
FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
late AndroidNotificationChannel channel1;

/// Background message handler
@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Background message received: ${message.messageId}');
}

/// Notification Helper
class NotificationHelper {
  static Future<void> initialize(
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
  ) async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('notification_icon');

    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  static Future<void> showNotification(
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
    RemoteMessage message,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'notification_icon', // Use your white icon here
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title ?? 'Notification',
      message.notification?.body ??
          message.data['body'] ??
          'You have a new message',
      platformDetails,
      payload: message.data.toString(),
    );
  }

  static NotificationBody convertNotification(Map<String, dynamic> data) {
    // Convert data payload to your NotificationBody model
    return NotificationBody.fromJson(data);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ignore SSL errors for dev/testing only
  if (ResponsiveHelper.isMobilePhone()) {
    HttpOverrides.global = MyHttpOverrides();
  }

  // Initialize Firebase
  try {
    if (Firebase.apps.isEmpty) {
      if (GetPlatform.isAndroid) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: "AIzaSyC2mUsQqp94796LvzJlKSyyBxEmAIpsZlU",
            projectId: "vfix4u-42216",
            storageBucket: "vfix4u-42216.firebasestorage.app",
            messagingSenderId: "125949822411",
            appId: "1:125949822411:web:6f69a97dfb8e2137dea24e",
            measurementId: "G-5CWKM48VHF",
          ),
        );
      } else {
        await Firebase.initializeApp(); // iOS
      }
    }
  } catch (e) {
    debugPrint("Firebase already initialized: $e");
  }

  // Request notification permissions
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Initialize FlutterDownloader
  await FlutterDownloader.initialize(debug: true, ignoreSsl: true);

  // Initialize notification plugin
  await NotificationHelper.initialize(flutterLocalNotificationsPlugin);

  // Create Android notification channel (non-nullable)
  if (defaultTargetPlatform == TargetPlatform.android) {
    channel1 = const AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.high,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel1);
  }

  // Get initial notification if app opened from terminated state
  NotificationBody? body;
  final RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    body = NotificationHelper.convertNotification(initialMessage.data);
  }

  // Foreground message listener
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    NotificationHelper.showNotification(
      flutterLocalNotificationsPlugin,
      message,
    );
  });

  // Background message handler
  FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

  // Initialize languages
  Map<String, Map<String, String>> languages = await init();

  runApp(MyApp(languages: languages, body: body));
}

class MyApp extends StatelessWidget {
  final Map<String, Map<String, String>>? languages;
  final NotificationBody? body;

  const MyApp({super.key, required this.languages, required this.body});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetBuilder<LocalizationController>(
          builder: (localizeController) {
            return GetMaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              navigatorKey: Get.key,
              theme: themeController.darkTheme ? dark : light,
              locale: localizeController.locale,
              translations: Messages(languages: languages),
              initialRoute: RouteHelper.getSplashRoute(body: body),
              getPages: RouteHelper.routes,
              defaultTransition: Transition.fadeIn,
              transitionDuration: const Duration(milliseconds: 300),
              builder:
                  (context, widget) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: const TextScaler.linear(1)),
                    child: Material(
                      child: Stack(
                        children: [
                          widget!,
                          GetBuilder<UserProfileController>(
                            builder: (userProfileController) {
                              double receivableAmount =
                                  double.tryParse(
                                    userProfileController
                                            .providerModel
                                            ?.content
                                            ?.providerInfo
                                            ?.owner
                                            ?.account
                                            ?.accountReceivable ??
                                        "0",
                                  ) ??
                                  0;
                              double payableAmount =
                                  double.tryParse(
                                    userProfileController
                                            .providerModel
                                            ?.content
                                            ?.providerInfo
                                            ?.owner
                                            ?.account
                                            ?.accountPayable ??
                                        "0",
                                  ) ??
                                  0;

                              TransactionType transactionType =
                                  userProfileController.getTransactionType(
                                    payableAmount,
                                    receivableAmount,
                                  );
                              double transactionAmount = userProfileController
                                  .getTransactionAmountAmount(
                                    payableAmount,
                                    receivableAmount,
                                  );

                              double payablePercent =
                                  userProfileController.providerModel != null
                                      ? userProfileController
                                          .getOverflowPercent(
                                            payableAmount,
                                            receivableAmount,
                                            Get.find<SplashController>()
                                                    .configModel
                                                    .content
                                                    ?.maxCashInHandLimit ??
                                                0,
                                          )
                                      : 0;

                              bool overFlowDialogStatus =
                                  userProfileController.showOverflowDialog &&
                                  userProfileController.providerModel != null &&
                                  Get.find<SplashController>()
                                          .configModel
                                          .content
                                          ?.suspendOnCashInHandLimit ==
                                      1 &&
                                  Get.find<SplashController>()
                                          .configModel
                                          .content
                                          ?.digitalPayment ==
                                      1;

                              return SafeArea(
                                child: Align(
                                  alignment: Alignment.bottomRight,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 90),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        (transactionType ==
                                                        TransactionType
                                                            .payable ||
                                                    transactionType ==
                                                        TransactionType
                                                            .adjustAndPayable ||
                                                    transactionType ==
                                                        TransactionType
                                                            .adjust) &&
                                                (payablePercent >= 80 &&
                                                    overFlowDialogStatus) &&
                                                !userProfileController
                                                    .trialWidgetNotShow
                                            ? CashOverflowDialog(
                                              payablePercent: payablePercent,
                                              amount: transactionAmount,
                                            )
                                            : const SizedBox(),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
            );
          },
        );
      },
    );
  }
}

/// HTTP override for ignoring SSL issues (dev only)
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
