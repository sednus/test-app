import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';

class HexagonGrid extends StatelessWidget {
  const HexagonGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameState = context.watch<GameState>();
    final puzzle = gameState.currentPuzzle;

    if (puzzle == null) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        double maxAvailableWidth = min(constraints.maxWidth * 0.8, 400); 
        double hexWidth = maxAvailableWidth / 3.0;
        double hexHeight = hexWidth * (sqrt(3) / 2);

        double centerX = constraints.maxWidth / 2;
        double centerY = constraints.maxHeight / 2;

        List<Offset> outerOffsets = [
          Offset(0, -hexHeight),
          Offset(0.75 * hexWidth, -hexHeight / 2),
          Offset(0.75 * hexWidth, hexHeight / 2),
          Offset(0, hexHeight),
          Offset(-0.75 * hexWidth, hexHeight / 2),
          Offset(-0.75 * hexWidth, -hexHeight / 2),
        ];

        return Stack(
          children: [
            Positioned(
              left: centerX - (hexWidth / 2),
              top: centerY - (hexHeight / 2),
              child: HexagonWidget(
                letter: puzzle.centerLetter,
                width: hexWidth,
                height: hexHeight,
                color: const Color(0xFFFFC107), 
                onTap: () => context.read<GameState>().appendInput(puzzle.centerLetter),
              ),
            ),
            ...List.generate(6, (index) {
              return Positioned(
                left: centerX + outerOffsets[index].dx - (hexWidth / 2),
                top: centerY + outerOffsets[index].dy - (hexHeight / 2),
                child: HexagonWidget(
                  letter: puzzle.outerLetters[index],
                  width: hexWidth,
                  height: hexHeight,
                  color: const Color(0xFFE0E0E0),
                  onTap: () => context.read<GameState>().appendInput(puzzle.outerLetters[index]),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class HexagonWidget extends StatelessWidget {
  final String letter;
  final double width;
  final double height;
  final Color color;
  final VoidCallback onTap;

  const HexagonWidget({
    Key? key,
    required this.letter,
    required this.width,
    required this.height,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: FractionallySizedBox(
          widthFactor: 0.95,
          heightFactor: 0.95,
          child: ClipPath(
            clipper: FlatTopHexagonClipper(),
            child: Container(
              color: color,
              alignment: Alignment.center,
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FlatTopHexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;
    
    path.moveTo(w * 0.25, 0);
    path.lineTo(w * 0.75, 0);
    path.lineTo(w, h * 0.5);
    path.lineTo(w * 0.75, h);
    path.lineTo(w * 0.25, h);
    path.lineTo(0, h * 0.5);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}