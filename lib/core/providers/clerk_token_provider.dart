import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart'; // For StateProvider in Riverpod 3.0+
import 'package:clerk_flutter/clerk_flutter.dart';

/// Provider that exposes the current Clerk session token
/// This gets updated whenever the auth state changes
final clerkTokenProvider = StateProvider<String?>((ref) => null);

/// Helper function to extract and update the token from ClerkAuthState
/// Call this from ClerkAuthBuilder when auth state changes
String? extractTokenFromAuthState(ClerkAuthState authState) {
  // Get the last active token from the session
  // The Session object has a lastActiveToken property
  return authState.session?.lastActiveToken?.jwt;
}

/// Helper to update the token provider
/// Usage: updateClerkToken(ref, authState) inside ClerkAuthBuilder
Future<void> updateClerkToken(WidgetRef ref, ClerkAuthState authState) async {
  String? token = extractTokenFromAuthState(authState);

  if (kDebugMode) {
    print(
      '🔐 Clerk Token Update (Sync): ${token != null ? "Found" : "Missing"}',
    );
  }

  // If token is missing but we have a session, we rely on the session to update itself
  // and trigger a rebuild. We don't manually call getToken() as it's not available
  // or reliable in this context.
  if (token == null && authState.session != null) {
    if (kDebugMode) {
      print('⚠️ Token missing but session exists. Waiting for auto-update.');
    }
  }

  ref.read(clerkTokenProvider.notifier).state = token;
}
