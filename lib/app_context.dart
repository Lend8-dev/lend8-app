// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Lend8:App
// SPDX-License-Identifier: Apache-2.0

// Lend8:App app context - central runtime state.
//
// Holds the AppRuntimeContext, the BFF auth provider and the per-service
// clients, and provides them to the widget tree through an InheritedNotifier
// so the shell follows sign-in and sign-out without any polling.

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'auth_provider.dart';
import 'bootstrap.dart';
import 'services.dart';

/// Central app context tying runtime context, auth and services together.
class Lend8AppContext extends ChangeNotifier {
  /// Singleton instance for the one app window.
  static Lend8AppContext? instance;

  final AppRuntimeContext runtimeContext;
  final AuthProvider auth;
  final String correlationId;

  Lend8AppContext._({
    required this.runtimeContext,
    required this.auth,
    required this.correlationId,
  }) {
    Lend8AppContext.instance = this;
    auth.addListener(_onAuthChanged);
    _updateServices();
  }

  /// Create the app context after bootstrap.
  static Future<Lend8AppContext> create(AppRuntimeContext runtimeContext) async {
    final correlationId = generateCorrelationId(prefix: 'lend8-app');
    final auth = AuthProvider(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      authDomain: runtimeContext.authDomain,
    );
    auth.onRedirect = (String url) {
      web.window.location.href = url;
    };
    await auth.init();
    return Lend8AppContext._(
      runtimeContext: runtimeContext,
      auth: auth,
      correlationId: correlationId,
    );
  }

  Lend8Services? _services;

  /// Typed per-service clients, rebuilt when the session changes.
  Lend8Services? get services => _services;

  void _onAuthChanged() {
    _updateServices();
    notifyListeners();
  }

  void _updateServices() {
    _services = Lend8Services(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      csrfToken: auth.csrfToken,
      correlationId: correlationId,
    );
  }

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    auth.dispose();
    Lend8AppContext.instance = null;
    super.dispose();
  }
}

/// Provides the [Lend8AppContext] to the widget tree.
class Lend8AppContextProvider extends StatefulWidget {
  /// The resolved runtime context.
  final AppRuntimeContext runtimeContext;

  /// The subtree that reads the context.
  final Widget child;

  /// Build the provider around [child].
  const Lend8AppContextProvider({
    super.key,
    required this.runtimeContext,
    required this.child,
  });

  /// Read the context from the nearest provider, or null outside one.
  static Lend8AppContext? of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<Lend8AppContextInherited>();
    return inherited?.context;
  }

  @override
  State<Lend8AppContextProvider> createState() =>
      _Lend8AppContextProviderState();
}

class _Lend8AppContextProviderState extends State<Lend8AppContextProvider> {
  Lend8AppContext? _context;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final created = await Lend8AppContext.create(widget.runtimeContext);
    if (mounted) {
      setState(() {
        _context = created;
      });
    }
  }

  @override
  void dispose() {
    _context?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_context == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Lend8AppContextInherited(
      context: _context!,
      child: widget.child,
    );
  }
}

/// The inherited holder for [Lend8AppContext].
class Lend8AppContextInherited extends InheritedNotifier<Lend8AppContext> {
  /// Wrap [child] with the app [context].
  const Lend8AppContextInherited({
    super.key,
    required Lend8AppContext context,
    required super.child,
  }) : super(notifier: context);

  /// The app context value.
  Lend8AppContext get context => notifier!;
}
