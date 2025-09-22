import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

class CircularTimerWidget extends StatefulWidget {
  final int totalTimeInSeconds;
  final int warningTimeInSeconds;
  final VoidCallback? onTimerComplete;
  final VoidCallback? onTimerStart;
  final VoidCallback? onTimerPause;

  const CircularTimerWidget({
    Key? key,
    required this.totalTimeInSeconds,
    this.warningTimeInSeconds = 5,
    this.onTimerComplete,
    this.onTimerStart,
    this.onTimerPause,
  }) : super(key: key);

  @override
  State<CircularTimerWidget> createState() => _TimerState();
}

class _TimerState extends State<CircularTimerWidget>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  Timer? _timer;
  int _timeRemaining = 0;
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _timeRemaining = widget.totalTimeInSeconds;
    _animationController = AnimationController(
      duration: Duration(seconds: widget.totalTimeInSeconds),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    if (!_isTimerRunning && _timeRemaining > 0) {
      setState(() {
        _isTimerRunning = true;
      });

      _animationController.forward();
      widget.onTimerStart?.call();

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _timeRemaining--;
        });

        if (_timeRemaining <= 0) {
          _stopTimer();
          widget.onTimerComplete?.call();
        }
      });
    }
  }

  void pauseTimer() {
    if (_isTimerRunning) {
      setState(() {
        _isTimerRunning = false;
      });
      _animationController.stop();
      _timer?.cancel();
      widget.onTimerPause?.call();
    }
  }

  void resetTimer() {
    _timer?.cancel();
    _animationController.reset();
    setState(() {
      _isTimerRunning = false;
      _timeRemaining = widget.totalTimeInSeconds;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _timeRemaining = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isWarning = _timeRemaining < widget.warningTimeInSeconds;
    double timerSize = 120;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: timerSize,
          height: timerSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: timerSize,
                height: timerSize,
                child: AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: CircularTimerPainter(
                        progress: _animationController.value,
                        isWarning: isWarning,
                      ),
                    );
                  },
                ),
              ),
              Text(
                _isTimerRunning ? _timeRemaining.toString() : "--",
                style: TextStyle(
                  fontSize: 32,
                  fontFamily: 'verdana',
                  fontWeight: FontWeight.bold,
                  color: isWarning ? const Color(0xFFf95e4d) : Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isTimerRunning ? null : startTimer,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              ),
              child: const Text('Start'),
            ),
            const SizedBox(width: 5),
            ElevatedButton(
              onPressed: _isTimerRunning ? pauseTimer : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              ),
              child: const Text('Pause'),
            ),
            const SizedBox(width: 5),
            ElevatedButton(
              onPressed: resetTimer,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }
}

class CircularTimerPainter extends CustomPainter {
  final double progress;
  final bool isWarning;

  CircularTimerPainter({
    required this.progress,
    required this.isWarning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final backgroundPaint = Paint()
      ..color = const Color(0xFF645959)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    canvas.drawCircle(center, radius, backgroundPaint);

    final foregroundPaint = Paint()
      ..color = isWarning ? const Color(0xFFf95e4d) : const Color(0xFFfff199)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * (1 - progress);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(CircularTimerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isWarning != isWarning;
  }
}
