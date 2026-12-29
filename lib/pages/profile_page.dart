// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// The profile page - the signed-in person's record from the accounts service.
//
// The person record is keyed by the Auth subject; a new sign-in without a
// record renders the empty state with the message to complete registration.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// Person profile page.
class ProfilePage extends StatefulWidget {
  /// Build the page.
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _person;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final app = Lend8AppContextProvider.of(context);
    final services = app?.services;
    final subject = app?.auth.state.user?.id ?? '';
    if (services == null) return;
    final response = subject.isEmpty
        ? await services.accounts.get('/v1/persons')
        : await services.accounts.get('/v1/persons/$subject');
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (response.isSuccess) {
        final data = response.data?['data'] ?? response.data;
        if (data is Map<String, dynamic> && data.containsKey('full_name')) {
          _person = data;
        }
      } else {
        _error = response.error ?? 'Request failed (${response.statusCode})';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profile', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.lg),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            GlassPanel(
              child: Padding(
                padding: const EdgeInsets.all(Sentin8Spacing.md),
                child: Text(_error!, style: Sentin8Text.bodyMedium),
              ),
            )
          else if (_person == null)
            const GlassPanel(
              child: Padding(
                padding: EdgeInsets.all(Sentin8Spacing.md),
                child: Text(
                  'No person record yet. Complete registration to create one.',
                  style: Sentin8Text.bodyMedium,
                ),
              ),
            )
          else
            GlassPanel(
              child: Padding(
                padding: const EdgeInsets.all(Sentin8Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_person!['full_name'] ?? '-'}',
                      style: Sentin8Text.headlineMedium,
                    ),
                    const SizedBox(height: Sentin8Spacing.sm),
                    Text(
                      '${_person!['email'] ?? '-'}',
                      style: Sentin8Text.bodyMedium,
                    ),
                    Text(
                      'Roles: ${_person!['role_keys'] ?? '-'}',
                      style: Sentin8Text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
