// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// Lend8:App shell - sidebar navigation and hash routing.
//
// The app is a reading surface over the Lend8 services: every page loads its
// rows through the BFF proxy and renders them. Hash routes address
// `#/{page}` (e.g. `#/mortgages`, `#/offers`). The sidebar carries the tenant
// brand and the signed-in user menu.

import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../app_context.dart';
import '../auth_provider.dart';
import '../theme.dart';
import 'amendments_page.dart';
import 'criteria_page.dart';
import 'licences_page.dart';
import 'messages_page.dart';
import 'mortgages_page.dart';
import 'offers_page.dart';
import 'profile_page.dart';
import 'shares_page.dart';

/// One navigation entry.
class _NavItem {
  final String label;
  final IconData icon;
  final String route;

  const _NavItem(this.label, this.icon, this.route);
}

/// The page tree of the product app.
class _Lend8Nav {
  /// Landing route for the app.
  static const String defaultRoute = '/mortgages';

  /// The pages in sidebar order.
  static const List<_NavItem> items = [
    _NavItem('Mortgages', Icons.account_balance, '/mortgages'),
    _NavItem('Criteria', Icons.rule, '/criteria'),
    _NavItem('Offers', Icons.handshake, '/offers'),
    _NavItem('Amendments', Icons.edit_document, '/amendments'),
    _NavItem('Shares', Icons.share, '/shares'),
    _NavItem('Messages', Icons.forum, '/messages'),
    _NavItem('Licences', Icons.badge, '/licences'),
    _NavItem('Profile', Icons.person, '/profile'),
  ];
}

/// The Lend8 product app shell.
class Lend8AppShell extends StatefulWidget {
  /// Build the shell.
  const Lend8AppShell({super.key});

  @override
  State<Lend8AppShell> createState() => _Lend8AppShellState();
}

class _Lend8AppShellState extends State<Lend8AppShell> {
  String _route = '/';
  bool _railCollapsed = false;

  @override
  void initState() {
    super.initState();
    final hash = web.window.location.hash;
    final route = hash.replaceFirst('#', '');
    _route = route.isEmpty ? _Lend8Nav.defaultRoute : route;
    web.window.addEventListener(
      'hashchange',
      ((web.Event event) {
        final next = web.window.location.hash.replaceFirst('#', '');
        if (next.isNotEmpty && next != _route) {
          setState(() {
            _route = next;
          });
        }
      }).toJS,
    );
  }

  void _navigate(String route) {
    final target = route.isEmpty ? _Lend8Nav.defaultRoute : route;
    web.window.history.replaceState(null, '', '#$target');
    setState(() {
      _route = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appContext = Lend8AppContextProvider.of(context);
    final auth = appContext?.auth;
    final isSignedIn = auth?.state.isSignedIn ?? false;
    final runtime = appContext?.runtimeContext;
    final appName =
        (runtime?.appName.isNotEmpty ?? false) ? runtime!.appName : 'Lend8';
    final displayName = runtime?.displayName ?? appName;
    final logoUrl = runtime?.brandLogoUrl ?? '';

    if (appContext == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!isSignedIn) {
      return _SignInPage(
        auth: auth,
        displayName: displayName,
        logoUrl: logoUrl,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _railCollapsed ? 72 : 260,
            child: _Sidebar(
              route: _route,
              onNavigate: _navigate,
              appName: appName,
              logoUrl: logoUrl,
              auth: auth,
              collapsed: _railCollapsed,
              onToggleRail: () => setState(() {
                _railCollapsed = !_railCollapsed;
              }),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _PageContent(route: _route)),
        ],
      ),
    );
  }
}

class _SignInPage extends StatelessWidget {
  final BffAuthProvider? auth;
  final String displayName;
  final String logoUrl;

  const _SignInPage({
    required this.auth,
    required this.displayName,
    required this.logoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlassPanel(
          child: Padding(
            padding: const EdgeInsets.all(Sentin8Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoUrl.isNotEmpty)
                  Image.network(
                    logoUrl,
                    height: 96,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.account_balance,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                else
                  Icon(
                    Icons.account_balance,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                const SizedBox(height: Sentin8Spacing.lg),
                Text(displayName, style: Sentin8Text.headlineLarge),
                const SizedBox(height: Sentin8Spacing.sm),
                const Text('The mortgage marketplace', style: Sentin8Text.bodyMedium),
                const SizedBox(height: Sentin8Spacing.xl),
                FilledButton.icon(
                  onPressed: () => auth?.signInWithAuth(),
                  icon: const Icon(Icons.login),
                  label: const Text('Sign In'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String route;
  final void Function(String) onNavigate;
  final String appName;
  final String logoUrl;
  final BffAuthProvider? auth;
  final bool collapsed;
  final VoidCallback onToggleRail;

  const _Sidebar({
    required this.route,
    required this.onNavigate,
    required this.appName,
    required this.logoUrl,
    required this.auth,
    required this.collapsed,
    required this.onToggleRail,
  });

  @override
  Widget build(BuildContext context) {
    final rail = Theme.of(context).colorScheme.surface;
    if (collapsed) {
      return Material(
        color: rail,
        child: Column(
          children: [
            SidebarBrand(
              logoUrl: logoUrl,
              appName: appName,
              fallbackIcon: Icons.account_balance,
              collapsed: true,
              onToggle: onToggleRail,
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.sm),
                children: [
                  for (final item in _Lend8Nav.items)
                    _SimpleNavItem(
                      item: item,
                      route: route,
                      onNavigate: onNavigate,
                      collapsed: true,
                    ),
                ],
              ),
            ),
            if (auth != null) ...[
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.xs),
                child: UserMenu(auth: auth!, collapsed: true),
              ),
            ],
          ],
        ),
      );
    }
    return Material(
      color: rail,
      child: Column(
        children: [
          SidebarBrand(
            logoUrl: logoUrl,
            appName: appName,
            fallbackIcon: Icons.account_balance,
            onToggle: onToggleRail,
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: Sentin8Spacing.lg),
              children: [
                for (final item in _Lend8Nav.items)
                  _SimpleNavItem(
                    item: item,
                    route: route,
                    onNavigate: onNavigate,
                  ),
              ],
            ),
          ),
          const Divider(),
          if (auth != null) UserMenu(auth: auth!),
        ],
      ),
    );
  }
}

class _SimpleNavItem extends StatelessWidget {
  final _NavItem item;
  final String route;
  final void Function(String) onNavigate;
  final bool collapsed;

  const _SimpleNavItem({
    required this.item,
    required this.route,
    required this.onNavigate,
    this.collapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final selected = route == item.route;
    if (collapsed) {
      return Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Center(
          child: IconButton(
            icon: Icon(
              item.icon,
              size: 22,
              color: selected ? Theme.of(context).colorScheme.primary : null,
            ),
            tooltip: item.label,
            onPressed: () => onNavigate(item.route),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: ListTile(
        leading: Icon(
          item.icon,
          size: 20,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: selected,
        onTap: () => onNavigate(item.route),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final String route;

  const _PageContent({required this.route});

  @override
  Widget build(BuildContext context) {
    switch (route) {
      case '/criteria':
        return const CriteriaPage();
      case '/offers':
        return const OffersPage();
      case '/amendments':
        return const AmendmentsPage();
      case '/shares':
        return const SharesPage();
      case '/messages':
        return const MessagesPage();
      case '/licences':
        return const LicencesPage();
      case '/profile':
        return const ProfilePage();
      case '/mortgages':
      default:
        return const MortgagesPage();
    }
  }
}
