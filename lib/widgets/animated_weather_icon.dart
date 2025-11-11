import 'package:flutter/material.dart';

class AnimatedWeatherIcon extends StatefulWidget {
  final String weatherType;
  final double size;

  const AnimatedWeatherIcon({
    Key? key,
    required this.weatherType,
    required this.size,
  }) : super(key: key);

  @override
  State<AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final offset = 10 * ((_animation.value - 0.5).abs() - 0.5) * 2;
        return Transform.translate(
          offset: Offset(0, offset),
          child: Text(
            _getWeatherEmoji(widget.weatherType),
            style: TextStyle(fontSize: widget.size),
          ),
        );
      },
    );
  }

  String _getWeatherEmoji(String type) {
    switch (type) {
      case 'sunny':
      case 'clear':
        return '☀️';
      case 'cloudy':
      case 'clouds':
        return '☁️';
      case 'partly_cloudy':
        return '⛅';
      case 'rainy':
      case 'rain':
        return '🌧️';
      case 'stormy':
      case 'thunderstorm':
        return '⛈️';
      case 'snowy':
      case 'snow':
        return '❄️';
      default:
        return '🌤️';
    }
  }
}