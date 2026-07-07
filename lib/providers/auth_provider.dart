import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Stream המאזין לסטטוס ההתחברות של המשתמש בזמן אמת
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Future המחשב האם המשתמש עדיין בתקופת ניסיון של 3 ימים
final trialStatusProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return false;

  final creationTime = user.metadata.creationTime;
  if (creationTime == null) return false;

  final now = DateTime.now();
  final difference = now.difference(creationTime).inDays;
  
  // מחזיר true אם עברו פחות מ-3 ימים מרגע יצירת המשתמש
  return difference <= 3;
});