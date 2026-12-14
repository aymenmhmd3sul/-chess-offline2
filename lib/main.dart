import 'package:flutter/material.dart';
import 'package:chess_on_dart/chess_on_dart.dart';

void main() => runApp(const ChessOfflineApp());

class ChessOfflineApp extends StatelessWidget {
  const ChessOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chess Offline',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF171A20),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB58863),
          brightness: Brightness.dark,
        ),
      ),
      home: const ChessHome(),
    );
  }
}

class ChessHome extends StatefulWidget {
  const ChessHome({super.key});

  @override
  State<ChessHome> createState() => _ChessHomeState();
}

class _ChessHomeState extends State<ChessHome> {
  Game game = Game();
  String? selected;
  bool flipped = false;

  static const pieces = {
    'K': '♔', 'Q': '♕', 'R': '♖', 'B': '♗', 'N': '♘', 'P': '♙',
    'k': '♚', 'q': '♛', 'r': '♜', 'b': '♝', 'n': '♞', 'p': '♟',
  };

  List<List<String>> get board {
    final rows = game.toFEN().split(' ')[0].split('/');
    return rows.map((row) {
      final result = <String>[];
      for (final c in row.split('')) {
        final n = int.tryParse(c);
        if (n != null) {
          result.addAll(List.filled(n, ''));
        } else {
          result.add(c);
        }
      }
      return result;
    }).toList();
  }

  String squareName(int row, int col) {
    return '${'abcdefgh'[col]}${8 - row}';
  }

  bool isLegalTarget(String square) {
    if (selected == null) return false;
    return game.legalMoves.any(
      (m) => m.from().coords() == selected && m.to().coords() == square,
    );
  }

  void tapSquare(int row, int col) {
    final square = squareName(row, col);
    setState(() {
      if (selected == null) {
        final piece = board[row][col];
        if (piece.isNotEmpty &&
            ((game.toFEN().split(' ')[1] == 'w' &&
                    piece == piece.toUpperCase()) ||
                (game.toFEN().split(' ')[1] == 'b' &&
                    piece == piece.toLowerCase()))) {
          selected = square;
        }
        return;
      }

      final move = game.legalMoves.where(
        (m) => m.from().coords() == selected && m.to().coords() == square,
      );

      if (move.isNotEmpty) {
        game.tryMove(move.first);
        selected = null;
      } else {
        final piece = board[row][col];
        final whiteTurn = game.toFEN().split(' ')[1] == 'w';
        if (piece.isNotEmpty &&
            (whiteTurn
                ? piece == piece.toUpperCase()
                : piece == piece.toLowerCase())) {
          selected = square;
        } else {
          selected = null;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final position = board;
    final files = List.generate(8, (i) => flipped ? 7 - i : i);
    final ranks = List.generate(8, (i) => flipped ? 7 - i : i);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHESS OFFLINE',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Rotate board',
            onPressed: () => setState(() => flipped = !flipped),
            icon: const Icon(Icons.screen_rotation_alt),
          ),
          IconButton(
            tooltip: 'New game',
            onPressed: () => setState(() {
              game = Game();
              selected = null;
              flipped = false;
            }),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              game.isFinished ? 'GAME FINISHED' : 'LOCAL TWO PLAYER GAME',
              style: const TextStyle(
                color: Color(0xFFD6B58C),
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 64,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                  ),
                  itemBuilder: (context, index) {
                    final row = ranks[index ~/ 8];
                    final col = files[index % 8];
                    final square = squareName(row, col);
                    final piece = position[row][col];
                    final light = (row + col).isEven;
                    final chosen = selected == square;
                    final target = isLegalTarget(square);

                    return GestureDetector(
                      onTap: () => tapSquare(row, col),
                      child: Container(
                        decoration: BoxDecoration(
                          color: chosen
                              ? const Color(0xFFE6D36A)
                              : light
                                  ? const Color(0xFFF0D9B5)
                                  : const Color(0xFF956B4D),
                          border: target
                              ? Border.all(
                                  color: const Color(0xFF5B9B65),
                                  width: 3,
                                )
                              : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (target && piece.isEmpty)
                              Container(
                                width: 13,
                                height: 13,
                                decoration: const BoxDecoration(
                                  color: Color(0xAA245B35),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (piece.isNotEmpty)
                              FittedBox(
                                child: Text(
                                  pieces[piece] ?? '',
                                  style: TextStyle(
                                    fontSize: 48,
                                    color: piece == piece.toUpperCase()
                                        ? const Color(0xFFFFF8E9)
                                        : const Color(0xFF171717),
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 3,
                                        offset: Offset(2, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      game.isFinished ? 'انتهت المباراة' : 'اللعب دون إنترنت',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  Text('${game.legalMoves.length} نقلات قانونية'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
