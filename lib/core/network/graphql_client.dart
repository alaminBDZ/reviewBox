import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// GraphQL Client Service for ReviewBox.
/// Connects to /graphql to execute queries & mutations over HTTP POST/GET.
class GraphQLClientService {
  static const String _endpoint = 'https://reviewbox.onrender.com/graphql';

  /// Execute a GraphQL Query
  static Future<Map<String, dynamic>?> query({
    required String query,
    Map<String, dynamic>? variables,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'query': query,
              'variables': variables ?? {},
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('GraphQL Query error: $e');
    }
    return null;
  }

  /// Execute a GraphQL Mutation
  static Future<Map<String, dynamic>?> mutate({
    required String mutation,
    Map<String, dynamic>? variables,
  }) async {
    return query(query: mutation, variables: variables);
  }
}
