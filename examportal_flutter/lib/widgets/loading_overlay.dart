import 'package:flutter/material.dart';

import '../services/locator.dart';

/// Port of <ngx-ui-loader> + NgxUiLoaderHttpModule(showForeground: true):
/// a full-screen "Please Wait.." overlay while any HTTP request is running.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<int>(
          valueListenable: apiClient.pending,
          builder: (context, count, _) {
            if (count <= 0) return const SizedBox.shrink();
            return const Positioned.fill(
              child: Stack(
                children: [
                  ModalBarrier(color: Color(0x99000000), dismissible: false),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFFFF4081)),
                        SizedBox(height: 16),
                        Text(
                          'Please Wait..',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
