// import 'package:client_leger/services/waiting/waiting_room_service.dart';
import 'package:client_leger/utils/constants/item-info/item-info.dart'
    show gameItems;
import 'package:client_leger/utils/constants/tile-info/tile-info.dart'
    show gameTiles;
import 'package:flutter/material.dart';

class GameGrid extends StatelessWidget {
  // final WaitingRoomService waitingRoomService;
  final Map<String, dynamic>? room;

  const GameGrid({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    if (room == null) {
      return Center(child: CircularProgressIndicator());
    }

    final tiles = room!["gameMap"]["tiles"] as List<dynamic>;
    final items = room!["gameMap"]["itemPlacement"] as List<dynamic>;

    if (tiles.isEmpty) {
      return const Center(child: Text("No tiles"));
    }

    if (items.isEmpty) {
      return const Center(child: Text("No items"));
    }

    final grid = tiles
        .map<List<int>>((row) => List<int>.from(row as List))
        .toList();

    final objects = items
        .map<List<int>>((row) => List<int>.from(row as List))
        .toList();

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: grid[0].length,
      ),
      itemCount: grid.length * grid[0].length,
      itemBuilder: (context, index) {
        final row = index ~/ grid[0].length;
        final col = index % grid[0].length;
        final tileNumber = grid[row][col];
        final objectNumber = objects[row][col];
        final tileImage = gameTiles.firstWhere((t) => t.id == tileNumber).image;
        String? objectImage;
        if (objectNumber != 0) {
          objectImage = gameItems.firstWhere((i) => i.id == objectNumber).image;
        }
        return Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              tileImage,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.block),
            ),
            if (objectImage != null)
              ClipOval(
                child: Image.asset(
                  objectImage,
                  fit: BoxFit.contain,
                  width: 50,
                  height: 50,
                ),
              ),
          ],
        );
      },
    );
  }
}
