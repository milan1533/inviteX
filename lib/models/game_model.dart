import 'package:flutter/material.dart';

enum GameType { ticTacToe, rockPaperScissors, quizBattle }

class GameModel {
  const GameModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    this.isAvailable = false,
  });

  final String id;
  final GameType type;
  final String title;
  final String description;
  final IconData icon;
  final bool isAvailable;

  static List<GameModel> get placeholderGames => [
        const GameModel(
          id: 'tic_tac_toe',
          type: GameType.ticTacToe,
          title: 'Tic Tac Toe',
          description: 'Classic 3x3 strategy battle with friends.',
          icon: Icons.grid_3x3_rounded,
        ),
        const GameModel(
          id: 'rock_paper_scissors',
          type: GameType.rockPaperScissors,
          title: 'Rock Paper Scissors',
          description: 'Quick rounds. Best of three wins.',
          icon: Icons.back_hand_rounded,
        ),
        const GameModel(
          id: 'quiz_battle',
          type: GameType.quizBattle,
          title: 'Quiz Battle',
          description: 'Challenge friends with trivia duels.',
          icon: Icons.quiz_rounded,
        ),
      ];
}
