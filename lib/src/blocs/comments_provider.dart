import 'package:flutter/material.dart';
import 'comments_bloc.dart';
export 'comments_bloc.dart';

/// Possède le CommentsBloc : créé une seule fois, disposé avec le widget.
/// Même raison que StoriesProvider : l'InheritedWidget seul recréait le bloc
/// à chaque rebuild du parent sans fermer les streams de l'ancien.
class CommentsProvider extends StatefulWidget {
  final Widget child;

  const CommentsProvider({super.key, required this.child});

  static CommentsBloc of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_CommentsInherited>();
    assert(inherited != null, 'CommentsProvider absent du contexte');
    return inherited!.bloc;
  }

  @override
  State<CommentsProvider> createState() => _CommentsProviderState();
}

class _CommentsProviderState extends State<CommentsProvider> {
  late final CommentsBloc bloc = CommentsBloc();

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _CommentsInherited(bloc: bloc, child: widget.child);
}

class _CommentsInherited extends InheritedWidget {
  final CommentsBloc bloc;

  const _CommentsInherited({required this.bloc, required super.child});

  @override
  bool updateShouldNotify(_CommentsInherited oldWidget) =>
      bloc != oldWidget.bloc;
}
