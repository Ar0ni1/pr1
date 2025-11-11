import 'dart:io';
import 'dart:math';

void main() {
  stdout.writeln('нКрестики-нолики');

  while (true) {
    final mode = _askGameMode();
    final size = _askBoardSize(min: 3, max: 9);

    final game = _Game(size: size, mode: mode);
    game.start();

    if (!_askYesNo('Сыграть ещё раз? (y/n): ')) {
      stdout.writeln('До встречи!');
      return;
    }
  }
}

enum GameMode { pvp, pvc }

GameMode _askGameMode() {
  while (true) {
    stdout.writeln('Выберите режим:\n  1) Игрок vs Игрок\n  2) Игрок vs Бот');
    stdout.write('Ваш выбор (1/2): ');
    final line = stdin.readLineSync()?.trim();
    if (line == '1') return GameMode.pvp;
    if (line == '2') return GameMode.pvc;
    stdout.writeln('Неверный ввод. Введите 1 или 2.');
  }
}

int _askBoardSize({required int min, required int max}) {
  while (true) {
    stdout.write('выбирите размер доски (3-9) ($min-$max): ');
    final line = stdin.readLineSync();
    final value = int.tryParse(line ?? '');
    if (value != null && value >= min && value <= max) return value;
    stdout.writeln('Неправильный выбор, выбирите еще раз');
  }
}

bool _askYesNo(String prompt) {
  while (true) {
    stdout.write(prompt);
    final a = (stdin.readLineSync() ?? '').trim().toLowerCase();
    if (a == 'y' || a == 'yes' || a == 'д' || a == 'да') return true;
    if (a == 'n' || a == 'no' || a == 'н' || a == 'нет') return false;
    stdout.writeln('Введите y/n.');
  }
}

class _Game {
  final int size;
  final GameMode mode;
  final _rnd = Random();

  late List<String> _board;
  String _turn = 'X';
  bool _gameOver = false;
  String _winner = ' ';

  _Game({required this.size, required this.mode}) {
    _board = List.filled(size * size, ' ');
    _turn = _rnd.nextBool() ? 'X' : 'O';
  }

  void start() {
    _printBoard();

    while (!_gameOver) {
      if (mode == GameMode.pvc && _turn == 'O') {
        _botMove();
      } else {
        _humanMove();
      }
      _printBoard();
      _checkAndAdvance();
    }

    if (_winner == ' ') {
      stdout.writeln('Ничья!');
    } else {
      stdout.writeln('$_winner wins!');
    }
  }

  void _humanMove() {
    while (true) {
      stdout.write(
        "Ход игрока $_turn. Введите строку и столбец (например: 1 2):  ",
      );
      final parts = (stdin.readLineSync() ?? '').trim().split(RegExp(r'\s+'));
      if (parts.length != 2) {
        stdout.writeln('Введите два числа: строку и столбец.');
        continue;
      }
      final r = int.tryParse(parts[0]);
      final c = int.tryParse(parts[1]);
      if (r == null || c == null || r < 1 || r > size || c < 1 || c > size) {
        stdout.writeln('Координаты вне диапазона 1..$size.');
        continue;
      }
      final idx = _idx(r - 1, c - 1);
      if (_board[idx] != ' ') {
        stdout.writeln('Клетка уже занята.');
        continue;
      }
      _board[idx] = _turn;
      break;
    }
  }

  void _botMove() {
    final me = 'O';
    final opp = 'X';

    final win = _findFinishingMove(me);
    if (win != null) {
      _board[win] = me;
      return;
    }

    final block = _findFinishingMove(opp);
    if (block != null) {
      _board[block] = me;
      return;
    }

    final center = _idx(size ~/ 2, size ~/ 2);
    if (size.isOdd && _board[center] == ' ') {
      _board[center] = me;
      return;
    }

    final corners = <int>[
      _idx(0, 0),
      _idx(0, size - 1),
      _idx(size - 1, 0),
      _idx(size - 1, size - 1),
    ].where((i) => _board[i] == ' ').toList();
    if (corners.isNotEmpty) {
      _board[corners[_rnd.nextInt(corners.length)]] = me;
      return;
    }

    final free = <int>[];
    for (var i = 0; i < _board.length; i++) {
      if (_board[i] == ' ') free.add(i);
    }
    if (free.isNotEmpty) {
      _board[free[_rnd.nextInt(free.length)]] = me;
    }
  }

  int? _findFinishingMove(String who) {
    for (var i = 0; i < _board.length; i++) {
      if (_board[i] != ' ') continue;
      _board[i] = who;
      final win = _isWin(who);
      _board[i] = ' ';
      if (win) return i;
    }
    return null;
  }

  void _checkAndAdvance() {
    if (_isWin(_turn)) {
      _gameOver = true;
      _winner = _turn;
      return;
    }
    if (_board.every((e) => e != ' ')) {
      _gameOver = true;
      _winner = ' ';
      return;
    }
    _turn = _turn == 'X' ? 'O' : 'X';
  }

  bool _isWin(String p) {
    for (var i = 0; i < size; i++) {
      var rowWin = true, colWin = true;
      for (var j = 0; j < size; j++) {
        if (_board[_idx(i, j)] != p) rowWin = false;
        if (_board[_idx(j, i)] != p) colWin = false;
      }
      if (rowWin || colWin) return true;
    }

    var d1 = true, d2 = true;
    for (var i = 0; i < size; i++) {
      if (_board[_idx(i, i)] != p) d1 = false;
      if (_board[_idx(i, size - 1 - i)] != p) d2 = false;
    }
    return d1 || d2;
  }

  void _printBoard() {
    final header = List.generate(size, (i) => '${i + 1}').join(' ');
    stdout.writeln('  $header');
    for (var r = 0; r < size; r++) {
      final row = List.generate(
        size,
        (c) => _board[_idx(r, c)] == ' ' ? '.' : _board[_idx(r, c)],
      ).join(' ');
      stdout.writeln('${r + 1} $row');
    }
  }

  int _idx(int r, int c) => r * size + c;
}
