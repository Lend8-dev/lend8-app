// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
// SPDX-License-Identifier: Apache-2.0

// The messages page - the deal chat between the signed-in user and the other
// participants.
//
// The message center reads received messages through the BFF proxy and shows
// the moderation status of each message.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../widgets/json_list.dart';

/// Messages page.
class MessagesPage extends StatefulWidget {
  /// Build the page.
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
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
    final services = Lend8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final response = await services.messaging.get('/v1/messages/received');
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (response.isSuccess) {
        _rows = JsonList.rowsOf(response.data?['data'] ?? response.data);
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
          const Text('Messages', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.sm),
          const Text(
            'Deal chat: messages received and their moderation status.',
            style: Sentin8Text.bodyMedium,
          ),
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
          else
            JsonList(
              rows: _rows,
              titleKeys: const <String>['message'],
              subtitleKeys: const <String>['status', 'topic_id'],
              emptyMessage: 'No messages yet.',
            ),
        ],
      ),
    );
  }
}
