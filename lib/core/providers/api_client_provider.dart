import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';
import 'clerk_token_provider.dart';
import 'clerk_auth_state_provider.dart';

/// Provider for ApiClient that watches the Clerk token and updates automatically
final apiClientProvider = Provider<ApiClient>((ref) {
  final token = ref.watch(clerkTokenProvider);

  return ApiClient(
    token: token,
    tokenProvider: () async {
      final authState = ref.read(clerkAuthStateProvider);
      final session = authState?.session;

      if (session != null) {
        try {
          // Force refresh the token
          // Using dynamic to access getToken if it's not exposed in the type definition
          // but available in the underlying JS object or implementation
          final dynamic dynamicSession = session;
          final token = await dynamicSession.getToken();
          return token as String?;
        } catch (e) {
          print('⚠️ Failed to refresh token via session.getToken(): $e');
        }
      }

      return authState?.session?.lastActiveToken?.jwt;
    },
  );
});
