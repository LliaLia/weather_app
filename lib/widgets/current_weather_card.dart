import 'package:flutter/material.dart';

class AnimatedWeatherIcon extends StatefulWidget {
  final String weather; // misal "rainy", "cloudy", "clear", "thunder"
  final double size;
  const AnimatedWeatherIcon({required this.weather, this.size = 56, Key? key}) : super(key: key);

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _moveAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);
    _moveAnim = Tween<double>(begin: 0, end: 10).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    switch (widget.weather) {
      case "rainy":
        return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _moveAnim,
              builder: (_, __) => Transform.translate(
                offset: Offset(_moveAnim.value, 0),
                child: Icon(Icons.cloud, color: Colors.grey, size: widget.size),
              ),
            ),
            ...List.generate(3, (i) => Positioned(
              left: widget.size/2 - 22 + i*12,
              top: widget.size-10,
              child: RainDropAnim(delay: i * 0.5),
            )),
          ],
        );
      case "cloudy":
        return AnimatedBuilder(
          animation: _moveAnim,
          builder: (_, __) => Transform.translate(
            offset: Offset(_moveAnim.value, 0),
            child: Icon(Icons.cloud, color: Colors.grey.shade400, size: widget.size),
          ),
        );
      case "clear":
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => Transform.rotate(
            angle: 2 * 3.14159 * _controller.value,
            child: Icon(Icons.wb_sunny, color: Colors.amber, size: widget.size),
          ),
        );
      case "thunder":
        return Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.cloud, color: Colors.grey, size: widget.size),
            Positioned(
              bottom: 2,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => Opacity(
                  opacity: (_controller.value > 0.6) ? 1 : 0.2,
                  child: Icon(Icons.flash_on, color: Colors.yellowAccent, size: widget.size * 0.5),
                ),
              ),
            ),
          ],
        );
      default:
        return Icon(Icons.cloud_queue, color: Colors.blueGrey, size: widget.size);
    }
  }
}

class RainDropAnim extends StatefulWidget {
  final double delay; // delay in seconds
  const RainDropAnim({this.delay = 0.0, Key? key}) : super(key: key);

  @override
  State<RainDropAnim> createState() => _RainDropAnimState();
}

class _RainDropAnimState extends State<RainDropAnim> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rainAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 900), vsync: this);
    _rainAnim = Tween<double>(begin: -4, end: 16).animate(_controller);

    Future.delayed(Duration(milliseconds: (widget.delay * 1000).round()), () {
      if (mounted) _controller.repeat();
    });
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rainAnim,
      builder: (_, __) => Opacity(
        opacity: 0.8,
        child: Transform.translate(
          offset: Offset(0, _rainAnim.value),
          child: const Icon(Icons.grain, color: Colors.blueAccent, size: 16),
        ),
      ),
    );
  }
}