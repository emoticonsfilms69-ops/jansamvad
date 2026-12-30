import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/case_record.dart';

class SupabaseService {
  SupabaseService(this._client);

  final SupabaseClient _client;

  Future<void> signIn({
    required String volunteerId,
    required String pin,
  }) async {
    final response = await _client.functions.invoke(
      'volunteer-login',
      body: {'volunteer_id': volunteerId, 'pin': pin},
    );
    final payload = response.data;
    if (response.status < 200 || response.status >= 300 || payload is! Map) {
      throw const AuthException('Volunteer ID or PIN is incorrect.');
    }

    final refreshToken = payload['refresh_token'];
    if (refreshToken is! String || refreshToken.isEmpty) {
      throw const AuthException('The login service returned an invalid session.');
    }
    await _client.auth.setSession(refreshToken);
  }

  Future<List<CaseRecord>> fetchCases() async {
    final rows = await _client
        .from('cases')
        .select('id,citizen_name,village,issue,category,status,created_at')
        .order('created_at', ascending: false);
    return rows.map((row) => CaseRecord.fromJson(row)).toList();
  }

  Future<void> submitCase({
    required String citizenName,
    required String village,
    required String issue,
    required String category,
  }) async {
    await _client.rpc(
      'submit_case',
      params: {
        'p_citizen_name': citizenName,
        'p_village': village,
        'p_issue': issue,
        'p_category': category,
      },
    );
  }
}
