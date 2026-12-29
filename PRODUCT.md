<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:App - the Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

The Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

## Use cases

- A broker browses mortgage deals, criteria, offers, amendments, shares, licences and their own profile.
- Every page loads its rows through the BFF proxy; the app carries no access token.
- A new sign-in without a person record renders the empty state with the message to complete registration.

## Full documentation

See [README.md](README.md), [DESIGN.md](DESIGN.md) and [BUSINESS.md](BUSINESS.md).
