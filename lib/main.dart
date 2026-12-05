import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';

import 'screens/shell.dart';
import 'services/auth_service.dart';
import 'services/converter_service.dart';
import 'services/library_service.dart';
import 'services/lyrics_service.dart';
import 'services/player_service.dart';
import 'services/playlist_service.dart';
import 'services/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sonoria.sonoria.audio',
    androidNotificationChannelName: 'Lecture Sonoria',
    androidNotificationOngoing: true,
  );

  // Firebase est optionnel : sans google-services.json, l'appli marche sans comptes.
  var firebaseOk = false;
  try {
    await Firebase.initializeApp();
    firebaseOk = true;
  } catch (_) {}

  final store = LocalStore();
  await store.load();

  runApp(SonoriaApp(store: store, firebaseOk: firebaseOk));
}

class SonoriaApp extends StatelessWidget {
  const SonoriaApp({super.key, required this.store, required this.firebaseOk});
  final LocalStore store;
  final bool firebaseOk;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocalStore>.value(value: store),
        ChangeNotifierProvider(create: (_) => LibraryService()),
        ChangeNotifierProvider(create: (_) => LyricsService(store)),
        ChangeNotifierProvider(create: (c) => PlayerService(store, c.read<LibraryService>())),
        ChangeNotifierProvider(create: (_) => AuthService(firebaseOk)),
        Provider<PlaylistService?>(create: (_) => firebaseOk ? PlaylistService() : null),
        ChangeNotifierProxyProvider2<LibraryService, LyricsService, ConverterService>(
          create: (c) => ConverterService(store, c.read<LibraryService>(), c.read<LyricsService>()),
          update: (c, lib, lyr, prev) => prev ?? ConverterService(store, lib, lyr),
        ),
      ],
      child: MaterialApp(
        title: 'Sonoria',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Gate(),
      ),
    );
  }
}
