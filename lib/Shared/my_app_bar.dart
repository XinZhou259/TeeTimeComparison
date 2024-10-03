import 'package:flutter/material.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Center(
        child: Text('Tee Time Price Comparison',
            style: TextStyle(
                fontSize: 30, color: Color.fromARGB(255, 55, 62, 12))),
      ),
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
    );
  }

  @override
  // implement preferredSize
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
