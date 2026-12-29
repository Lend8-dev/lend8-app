// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
// SPDX-License-Identifier: Apache-2.0

// The deal detail page - one mortgage deal with its applicant, property and
// financing summaries.
//
// The page reads one deal through the BFF proxy and shows the lifecycle
// status, the amount and LTV, and the applicant and property summaries.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// Deal detail page.
class DealDetailPage extends StatefulWidget {
  /// The deal identifier.
  final String mortgageId;

  /// Build the page.
  const DealDetailPage({super.key, required this.mortgageId});

  @override
  State<DealDetailPage> createState() => _DealDetailPageState();
}

class _DealDetailPageState extends State<DealDetailPage> {
  Map<String, dynamic>? _deal;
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
    final response =
        await services.mortgages.get('/v1/mortgages/${widget.mortgageId}');
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (response.isSuccess) {
        final data = response.data?['data'] ?? response.data;
        if (data is Map<String, dynamic>) {
          _deal = data;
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
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const Text('Deal', style: Sentin8Text.headlineLarge),
            ],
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
          else if (_deal != null)
            GlassPanel(
              child: Padding(
                padding: const EdgeInsets.all(Sentin8Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_deal!['municipality'] ?? '-'}, ${_deal!['province'] ?? '-'}',
                      style: Sentin8Text.headlineMedium,
                    ),
                    const SizedBox(height: Sentin8Spacing.sm),
                    Text(
                      'Status: ${_deal!['status'] ?? '-'}',
                      style: Sentin8Text.bodyMedium,
                    ),
                    Text(
                      'Amount: ${_deal!['amount'] ?? '-'}',
                      style: Sentin8Text.bodyMedium,
                    ),
                    Text(
                      'LTV: ${_deal!['ltv'] ?? '-'}',
                      style: Sentin8Text.bodyMedium,
                    ),
                    Text(
                      'Offers: ${_deal!['offer_count'] ?? 0}',
                      style: Sentin8Text.bodyMedium,
                    ),
                    Text(
                      'Matches: ${_deal!['match_count'] ?? 0}',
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
