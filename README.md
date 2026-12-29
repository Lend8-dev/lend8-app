<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:App - the Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

## 1. Summary

The Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

## 2. Motivation

The Lend8 vertical has separate services for persons, deals, criteria, offers,
amendments and sharing. A single Flutter app gives the operator (console) or
the marketplace user (product app) one place to read and act on that data,
always through the Sentin8:BFF proxy.

## 3. Architecture & High-Level Design

```mermaid
graph TD
    Browser -->|"session cookie"| BFF[Sentin8:BFF<br/>/proxy/lend8-{service}/*]
    BFF -->|"user token"| ACC[lend8-accounts]
    BFF -->|"user token"| MTG[lend8-mortgages]
    BFF -->|"user token"| CRT[lend8-criteria]
    BFF -->|"user token"| OFF[lend8-offers]
    BFF -->|"user token"| AMD[lend8-amendments]
    BFF -->|"user token"| SHR[lend8-sharing]
    App[Lend8:App] --> Browser
```

The app bootstraps `GET /v1/app/runtime/context` on its own origin, builds the
app context (auth session + per-service BFF clients), then renders the shell.

## 4. Key Traits and Data Structures

- A broker browses mortgage deals, criteria, offers, amendments, shares, licences and their own profile.
- Every page loads its rows through the BFF proxy; the app carries no access token.
- A new sign-in without a person record renders the empty state with the message to complete registration.

## 5. Operations & Service Contracts

- Built with `make build` (Flutter web bundle); served through Sentin8:BFF.
- `service-registration.json` carries the app listing; enrollment reads it.
- The app never holds an access token; the BFF attaches the tenant-resolved
  user token server-side.

## 6. Development

- `make pub-get`, `make lint`, `make test`, `make build`.
- `flutter analyze` at the peer baseline (the shared `material.dart`
  deprecation info is the baseline).

## 7. Unresolved Questions / Future Designs

- The exact page set beyond the read surfaces follows the service SDUI pages.
