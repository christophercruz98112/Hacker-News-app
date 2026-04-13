import 'package:flutter/material.dart';
import '../blocs/stories_bloc_provider.dart';

class Refresh extends StatelessWidget {
  final Widget child;
  const Refresh({super.key, required this.child});

  @override
  Widget build(context) {
    final bloc = StoriesProvider.of(context);

    return RefreshIndicator(
      color: const Color(0xFFFF6600),
      backgroundColor: const Color(0xFF161B22),
      child: child,
      onRefresh: () async {
        await bloc.fetchTopStories();
        await bloc.fetchTopIds();
      },
    );
  }
}