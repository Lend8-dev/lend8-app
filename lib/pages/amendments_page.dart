// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// The amendments page - Deal amendments recorded against the marketplace deals.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../widgets/json_list.dart';

/// Amendments page.
class AmendmentsPage extends StatefulWidget {
  /// Build the page.
  const AmendmentsPage({super.key});

  @override
  State<AmendmentsPage> createState() => _AmendmentsPageState();
}

class _AmendmentsPageState extends State<AmendmentsPage> {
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
    final response = await services.amendments.get('/v1/amendments');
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
          const Text('Amendments', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.sm),
          const Text(
            'Deal amendments recorded against the marketplace deals.',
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
              titleKeys: const <String>['mortgage_id'],
              subtitleKeys: const <String>['status', 'notes'],
              emptyMessage: 'No amendments recorded yet.',
            ),
        ],
      ),
    );
  }
}
