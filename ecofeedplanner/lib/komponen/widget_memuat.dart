import 'package:flutter/material.dart';

class WidgetMemuat extends StatelessWidget {
  final String label;

  const WidgetMemuat({super.key, this.label = 'Memuat data...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label),
        ],
      ),
    );
  }
}

typedef LoadingWidget = WidgetMemuat;
