// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// Lend8:App services - one BFF proxy client per Lend8 service.
//
// Every call goes through Sentin8:BFF: {bff}/proxy/{service}/{path}. The app
// holds no access token; the browser session cookie is the credential and the
// BFF attaches the tenant-resolved user token server-side (DESIGN.md §2).

export 'package:sentin8/sentin8.dart' show BffApiClient, generateCorrelationId;

import 'package:sentin8/sentin8.dart';

/// The Lend8 service proxy clients the product app drives.
class Lend8Services {
  final BffApiClient accounts;
  final BffApiClient mortgages;
  final BffApiClient offers;
  final BffApiClient criteria;
  final BffApiClient amendments;
  final BffApiClient sharing;
  final BffApiClient messaging;

  Lend8Services._({
    required this.accounts,
    required this.mortgages,
    required this.offers,
    required this.criteria,
    required this.amendments,
    required this.sharing,
    required this.messaging,
  });

  /// Build the per-service BFF clients for one tenant session.
  factory Lend8Services({
    required String bffBaseUrl,
    String? csrfToken,
    String? correlationId,
  }) {
    final base = bffBaseUrl.replaceAll(RegExp(r'/+$'), '');
    BffApiClient client(String service) => BffApiClient(
          bffBaseUrl: base,
          serviceName: service,
          csrfToken: csrfToken,
          correlationId: correlationId,
        );
    return Lend8Services._(
      accounts: client('lend8-accounts'),
      mortgages: client('lend8-mortgages'),
      offers: client('lend8-offers'),
      criteria: client('lend8-criteria'),
      amendments: client('lend8-amendments'),
      sharing: client('lend8-sharing'),
      messaging: client('lend8-messaging'),
    );
  }
}
