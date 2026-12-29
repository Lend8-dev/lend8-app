// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// The mortgages page - Mortgage deals across the marketplace, through the BFF proxy.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../widgets/json_list.dart';
import 'deal_detail_page.dart';

/// Mortgages page.
class MortgagesPage extends StatefulWidget {
  /// Build the page.
  const MortgagesPage({super.key});

  @override
  State<MortgagesPage> createState() => _MortgagesPageState();
}

class _MortgagesPageState extends State<MortgagesPage> {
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
    final response = await services.mortgages.get('/v1/mortgages');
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
          const Text('Mortgages', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.sm),
          const Text(
            'Mortgage deals across the marketplace, through the BFF proxy.',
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final row in _rows)
                  ListTile(
                    title: Text(
                      '${row['municipality'] ?? '-'}, ${row['province'] ?? '-'}',
                    ),
                    subtitle: Text(
                      '${row['status'] ?? '-'}  ${row['amount'] ?? '-'}  LTV ${row['ltv'] ?? '-'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      final id = '${row['id'] ?? ''}';
                      if (id.isEmpty) return;
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DealDetailPage(mortgageId: id),
                        ),
                      );
                    },
                  ),
                if (_rows.isEmpty)
                  const GlassPanel(
                    child: Padding(
                      padding: EdgeInsets.all(Sentin8Spacing.lg),
                      child: Text(
                        'No deals recorded yet.',
                        style: Sentin8Text.bodyMedium,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
