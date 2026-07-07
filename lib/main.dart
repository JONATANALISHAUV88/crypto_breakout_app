import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'main_layout.dart'; 
import 'paywall_screen.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: FirebaseConfig.apiKey,
      authDomain: FirebaseConfig.authDomain,
      databaseURL: FirebaseConfig.databaseURL,
      projectId: FirebaseConfig.projectId,
      storageBucket: FirebaseConfig.storageBucket,
      messagingSenderId: FirebaseConfig.messagingSenderId,
      appId: FirebaseConfig.appId,
    ),
  );
  
  runApp(
    // חובה לעטוף את האפליקציה כדי ש-Riverpod יעבוד
    const ProviderScope(
      child: QuantumBreakoutApp(),
    ),
  );
}

class QuantumBreakoutApp extends ConsumerWidget {
  const QuantumBreakoutApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Quantum Breakout Terminal',
      debugShowCheckedModeBanner: false,
      
      // === העיצוב החדש והמתוקן של הטרמינל ===
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF09090B),
        
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF10B981),
          surface: Color(0xFF18181B),
          secondary: Color(0xFF27272A),
          error: Color(0xFFEF4444),
        ),
        
        // התיקון שהכנסנו - CardThemeData
        cardTheme: CardThemeData(
          color: const Color(0xFF18181B),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF27272A), width: 1.5),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      // ==================================

      home: authState.when(
        data: (user) {
          if (user == null) {
            return const LoginScreen();
          }
          // אם המשתמש מחובר, בודקים את סטטוס תקופת הניסיון
          return const TrialRouter();
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
        ),
        error: (e, trace) => Scaffold(body: Center(child: Text('שגיאה: $e'))),
      ),
    );
  }
}

// ראוטר חכם שמחליט אם להציג את המעטפת הראשית או חומת תשלום
class TrialRouter extends ConsumerWidget {
  const TrialRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trialStatus = ref.watch(trialStatusProvider);

    return trialStatus.when(
      data: (isTrialActive) {
        if (isTrialActive) {
          return const MainLayout(); // טוענים את מעטפת הניווט
        } else {
          return PaywallScreen(onPaymentSuccess: () {});
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
      ),
      error: (e, trace) => const Scaffold(body: Center(child: Text('שגיאה בטעינת המנוי'))),
    );
  }
}