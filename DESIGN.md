<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:App - Detailed Design Document

## 1. Scope & Context

The Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

## 2. Runtime Architecture

- `main.dart` bootstraps the runtime context and renders the shell.
- `app_context.dart` holds the runtime context, the BFF auth provider and the
  per-service BFF clients; it is provided through an `InheritedNotifier` so
  the shell follows sign-in and sign-out.
- `services.dart` builds one `BffApiClient` per service subdomain.

## 3. Data Model

The app holds no data of its own: every read and write goes through a service
behind the BFF proxy.

## 4. API Surface

- `sentin8-bff` proxy for each of `lend8-accounts`, `lend8-mortgages`,
  `lend8-criteria`, `lend8-offers`, `lend8-amendments`, `lend8-sharing`.

## 5. Cross-Cutting Concerns

- Auth: the browser session cookie is the credential; the BFF attaches the
  user token server-side.
- Tenant: the runtime context carries the org, env and hostname.

## 6. Failure Modes & Recovery

| Situation | Behavior |
|---|---|
| Bootstrap failure | The app shows an explicit bootstrap error (fail closed) |
| Service error | The page shows the service message rather than a blank panel |

## 7. Testing Strategy

- Widget tests pin the shared theme and the list widget.
- The end-to-end suite drives the browser through the BFF proxy only.

## 8. Open Questions

- The page set follows the service SDUI pages and the product read surfaces.
