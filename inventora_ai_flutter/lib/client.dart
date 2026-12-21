import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:inventora_ai_client/inventora_ai_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

final serverUrl = getServerUrl();

late final Client client;

Future<void> initializeClient() async {
  client = Client(await serverUrl)
    ..cookieAuth = kIsWeb
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();

  await client.auth.initialize();

  await client.auth.initializeGitHubSignIn(
    clientId: 'Iv23libqvVxXFMYPfMeX',
    redirectUri: 'https://inventora-ai-saurya.serverpod.space/auth/callback',
  );

  if (kIsWeb) {
    client.auth.initializeGoogleSignIn(
      clientId:
          '526506663079-oj1q5b0rbsbtpol4bl36va2g7q8dcs3m.apps.googleusercontent.com',
      redirectUri: 'https://inventora-ai-saurya.serverpod.space/auth/callback',
    );
  } else {
    client.auth.initializeGoogleSignIn(
      serverClientId:
          '526506663079-oj1q5b0rbsbtpol4bl36va2g7q8dcs3m.apps.googleusercontent.com',
    );
  }
}
