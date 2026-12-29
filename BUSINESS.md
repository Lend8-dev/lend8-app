<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:App
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:App - Business Requirements & Functionality

> Audience: product owners and business analysts. See [architecture](README.md)
> and [detailed design](DESIGN.md).

## 1. Business Purpose

The Lend8 product app: a reading surface over the Lend8 services through the BFF proxy.

## 2. Business Scope

- A broker browses mortgage deals, criteria, offers, amendments, shares, messages, licences and their own profile.
- Every page loads its rows through the BFF proxy; the app carries no access token.
- A new sign-in without a person record renders the empty state with the message to complete registration.

## 3. Business Rules & Invariants

- The app never calls a backend directly; every call goes through the BFF proxy.
- The app holds no access token.
- Every page isolates to the tenant in the runtime context.

## 4. Target-User Roles & Use Cases

| Role | Use case |
|---|---|
| Operator | Uses the console pages |
| Marketplace user | Uses the product surfaces |

## 5. Dependencies & Reliance on Other Services

| Dependency | Purpose |
|---|---|
| Sentin8:BFF | Proxy, session custody, token attach |
| Sentin8:Auth | Sign-in |
| Lend8 services | Data and SDUI pages |

## 6. Acceptance Criteria

- A signed-in user can open every page and read its data through the BFF.
- A failed request shows the service message rather than a blank panel.
- Every page isolates to the tenant in the runtime context.
