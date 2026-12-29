// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// App widget tests - the shared theme applies and the list widget renders.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentin8/sentin8.dart';
import 'package:lend8_app/widgets/json_list.dart';

void main() {
  test('sentin8Theme builds a Material 3 theme', () {
    final theme = sentin8Theme();
    expect(theme.useMaterial3, isTrue);
  });

  testWidgets('JsonList renders a row and its empty state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: sentin8Theme(),
        home: const Scaffold(
          body: JsonList(
            rows: <Map<String, dynamic>>[
              <String, dynamic>{
                'municipality': 'Toronto',
                'province': 'ON',
                'status': 'posted',
              },
            ],
            titleKeys: <String>['municipality', 'province'],
          ),
        ),
      ),
    );
    expect(find.text('Toronto - ON'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: sentin8Theme(),
        home: const Scaffold(
          body: JsonList(
            rows: <Map<String, dynamic>>[],
            titleKeys: <String>['id'],
          ),
        ),
      ),
    );
    expect(find.text('Nothing to show yet.'), findsOneWidget);
  });
}
