import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationActions {
  static List<Widget> buildAppBarActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.home),
        onPressed: () => GoRouter.of(context).go('/home'),
        tooltip: 'Home',
      ),
    ];
  }

  static Widget? buildLeading(BuildContext context, {bool showBack = true}) {
    if (!showBack) return null;
    
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          GoRouter.of(context).go('/home');
        }
      },
      tooltip: 'Back',
    );
  }
}


