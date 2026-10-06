import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../utils/cumbre_promo_gate.dart';
import '../widgets/pushed_screen_back_overlay.dart';
import 'cumbre.dart';

/// Video de presentación al abrir la Cumbre. Se reproduce solo.
/// A los 3 segundos se puede omitir. Al terminar, o al omitir, abre la Cumbre.
class CumbrePromoSplash extends StatefulWidget {
  const CumbrePromoSplash({super.key});

  @override
  State<CumbrePromoSplash> createState() => _CumbrePromoSplashState();
}

class _CumbrePromoSplashState extends State<CumbrePromoSplash> {
  static const _asset = 'assets/videos/promo_cumbre.mp4';

  VideoPlayerController? _controller;
  Timer? _skipTimer;
  bool _canSkip = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final controller = VideoPlayerController.asset(_asset);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || _left) return;
      controller.addListener(_onTick);
      await controller.play();
      await CumbrePromoGate.markShown();
      if (!mounted || _left) return;
      setState(() {});
      _skipTimer = Timer(const Duration(seconds: 3), () {
        if (mounted && !_left) setState(() => _canSkip = true);
      });
    } catch (_) {
      if (mounted && !_left) _goToCumbre();
    }
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || _left || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    if (duration <= const Duration(seconds: 1)) return;
    final end = duration - const Duration(milliseconds: 250);
    if (controller.value.position >= end) {
      _goToCumbre();
    }
  }

  void _goToCumbre() {
    if (_left || !mounted) return;
    _left = true;
    _skipTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            const PushedScreenBackOverlay(child: Cumbre()),
        transitionDuration: const Duration(milliseconds: 350),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _left = true;
    _skipTimer?.cancel();
    final controller = _controller;
    controller?.removeListener(_onTick);
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final ready = controller != null &&
        controller.value.isInitialized &&
        controller.value.size.width > 0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (ready)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Cumbre.naranja),
              ),
            ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 16),
                child: AnimatedOpacity(
                  opacity: _canSkip ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: IgnorePointer(
                    ignoring: !_canSkip,
                    child: TextButton(
                      onPressed: _goToCumbre,
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0x99000000),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Omitir',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
