import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const SnakeApp());

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SnakeGame(),
    );
  }
}

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});
  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  static const int cols = 20;
  static const int rows = 30;

  List<Point<int>> snake = [];
  Point<int> food = const Point(5, 5);
  Point<int> dir = const Point(1, 0);
  Point<int> lastDir = const Point(1, 0);
  Timer? timer;
  int score = 0;
  int best = 0;
  int speedMs = 200;
  bool gameOver = false;
  bool paused = false;
  final Random rnd = Random();

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void start() {
    snake = [const Point(10, 15), const Point(9, 15), const Point(8, 15)];
    dir = const Point(1, 0);
    lastDir = dir;
    score = 0;
    speedMs = 200;
    gameOver = false;
    paused = false;
    placeFood();
    startTimer();
    setState(() {});
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(Duration(milliseconds: speedMs), (_) => tick());
  }

  void togglePause() {
    if (gameOver) return;
    setState(() => paused = !paused);
    if (paused) {
      timer?.cancel();
    } else {
      startTimer();
    }
  }

  void placeFood() {
    do {
      food = Point(rnd.nextInt(cols), rnd.nextInt(rows));
    } while (snake.contains(food));
  }

  void tick() {
    lastDir = dir;
    final head = snake.first;
    final next = Point(head.x + dir.x, head.y + dir.y);
    if (next.x < 0 ||
        next.y < 0 ||
        next.x >= cols ||
        next.y >= rows ||
        snake.contains(next)) {
      timer?.cancel();
      if (score > best) best = score;
      setState(() => gameOver = true);
      return;
    }
    final ate = next == food;
    setState(() {
      snake.insert(0, next);
      if (ate) {
        score++;
        placeFood();
      } else {
        snake.removeLast();
      }
    });
    if (ate && score % 5 == 0 && speedMs > 80) {
      speedMs -= 15;
      startTimer();
    }
  }

  void onPan(DragUpdateDetails d) {
    if (paused || gameOver) return;
    if (d.delta.distance < 2) return;
    if (d.delta.dx.abs() > d.delta.dy.abs()) {
      if (d.delta.dx > 0 && lastDir.x != -1) dir = const Point(1, 0);
      if (d.delta.dx < 0 && lastDir.x != 1) dir = const Point(-1, 0);
    } else {
      if (d.delta.dy > 0 && lastDir.y != -1) dir = const Point(0, 1);
      if (d.delta.dy < 0 && lastDir.y != 1) dir = const Point(0, -1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanUpdate: onPan,
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Score: $score',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 22)),
                    Text('Best: $best',
                        style: const TextStyle(
                            color: Colors.amber, fontSize: 22)),
                    IconButton(
                      onPressed: togglePause,
                      icon: Icon(paused ? Icons.play_arrow : Icons.pause,
                          color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: cols / rows,
                    child: Stack(
                      children: [
                        CustomPaint(
                          size: Size.infinite,
                          painter: BoardPainter(snake, food, cols, rows),
                        ),
                        if (gameOver)
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Game Over',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 32)),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: start,
                                  child: const Text('Play again'),
                                ),
                              ],
                            ),
                          ),
                        if (paused)
                          const Center(
                            child: Text('Paused',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 32)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final List<Point<int>> snake;
  final Point<int> food;
  final int cols, rows;
  BoardPainter(this.snake, this.food, this.cols, this.rows);

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / cols;
    final ch = size.height / rows;
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF101010));
    final bodyPaint = Paint()..color = Colors.green;
    final headPaint = Paint()..color = Colors.greenAccent;
    final foodPaint = Paint()..color = Colors.redAccent;
    for (int i = 0; i < snake.length; i++) {
      final p = snake[i];
      final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(p.x * cw + 1, p.y * ch + 1, cw - 2, ch - 2),
          Radius.circular(cw * 0.3));
      canvas.drawRRect(r, i == 0 ? headPaint : bodyPaint);
    }
    canvas.drawCircle(
        Offset((food.x + 0.5) * cw, (food.y + 0.5) * ch), cw * 0.4, foodPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
