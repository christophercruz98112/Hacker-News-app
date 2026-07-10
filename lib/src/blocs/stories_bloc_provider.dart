import 'package:flutter/material.dart';
import 'stories_bloc.dart';
export 'stories_bloc.dart';

/// Possède le StoriesBloc : créé une seule fois, disposé avec le widget.
/// Un InheritedWidget seul recréait un bloc neuf à chaque rebuild du parent
/// (changement de thème/langue) sans jamais fermer l'ancien.
class StoriesProvider extends StatefulWidget {
  final Widget child;

  const StoriesProvider({super.key, required this.child});

  static StoriesBloc of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_StoriesInherited>();
    assert(inherited != null, 'StoriesProvider absent du contexte');
    return inherited!.bloc;
  }

  @override
  State<StoriesProvider> createState() => _StoriesProviderState();
}

class _StoriesProviderState extends State<StoriesProvider> {
  late final StoriesBloc bloc = StoriesBloc();

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _StoriesInherited(bloc: bloc, child: widget.child);
}

class _StoriesInherited extends InheritedWidget {
  final StoriesBloc bloc;

  const _StoriesInherited({required this.bloc, required super.child});

  @override
  bool updateShouldNotify(_StoriesInherited oldWidget) =>
      bloc != oldWidget.bloc;
}
