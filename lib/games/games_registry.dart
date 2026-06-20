import 'package:flutter/material.dart';

import '../models/game_model.dart';

/// Extension point for future in-chat and standalone games.
abstract class GameModule {
  String get id;
  GameType get type;
  String get title;
  Widget buildLobby(BuildContext context, {required String friendUserId});
  Widget buildGameBoard(BuildContext context, {required String sessionId});
}

class GamesRegistry {
  GamesRegistry._();

  static final List<GameModule> modules = [];

  static List<GameModel> get availableGames => GameModel.placeholderGames;

  static void register(GameModule module) {
    modules.add(module);
  }
}
