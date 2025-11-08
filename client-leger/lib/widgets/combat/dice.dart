import 'package:flutter/material.dart';

class DiceWidget extends StatefulWidget {
  final int value;
  
  const DiceWidget({Key? key, required this.value}) : super(key: key);
  
  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> with SingleTickerProviderStateMixin {
  late AnimationController _rollController;
  late Animation<double> _rotationX;
  late Animation<double> _rotationY;
  late Animation<double> _rotationZ;
  bool isRolling = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _rollController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _rotationX = Tween<double>(begin: 0, end: 6.28319).animate(_rollController);
    _rotationY = Tween<double>(begin: 0, end: 6.28319).animate(_rollController);
    _rotationZ = Tween<double>(begin: 0, end: 6.28319).animate(_rollController);
    
    _isInitialized = true;
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _rollController.dispose();
    }
    super.dispose();
  }

  void rollDice() {
    if (!_isInitialized || isRolling) return;
    setState(() {
      isRolling = true;
    });
    
    _rollController.forward(from: 0).then((_) {
      if (mounted) {
        setState(() {
          isRolling = false;
        });
      }
    });
  }

  Map<String, double> _getRotationForValue(int value) {
    switch (value) {
      case 1:
        return {'x': 0, 'y': 0, 'z': 0};
      case 2:
        return {'x': -1.5708, 'y': 0, 'z': 0}; // -90 degrees X
      case 3:
        return {'x': 0, 'y': 1.5708, 'z': 0}; // 90 degrees Y
      case 4:
        return {'x': 0, 'y': -1.5708, 'z': 0}; // -90 degrees Y
      case 5:
        return {'x': 1.5708, 'y': 0, 'z': 0}; // 90 degrees X
      case 6:
        return {'x': 3.14159, 'y': 0, 'z': 0}; // 180 degrees X
      default:
        return {'x': 0, 'y': 0, 'z': 0};
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return SizedBox(
        width: 100,
        height: 100,
        child: _buildDiceFace(widget.value),
      );
    }

    return GestureDetector(
      onTap: rollDice,
      child: SizedBox(
        width: 100,
        height: 100,
        child: AnimatedBuilder(
          animation: _rollController,
          builder: (context, child) {
            if (isRolling) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // perspective
                  ..rotateX(_rotationX.value)
                  ..rotateY(_rotationY.value)
                  ..rotateZ(_rotationZ.value),
                child: _buildDiceFace(widget.value),
              );
            } else {
              final rotation = _getRotationForValue(widget.value);
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // perspective
                  ..rotateX(rotation['x']!)
                  ..rotateY(rotation['y']!)
                  ..rotateZ(rotation['z']!),
                child: _buildDiceFace(widget.value),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildDiceFace(int value) {
    String imagePath;
    switch (value) {
      case 1:
        imagePath = 'assets/images/dice/dice1.png';
        break;
      case 2:
        imagePath = 'assets/images/dice/dice2.png';
        break;
      case 3:
        imagePath = 'assets/images/dice/dice3.png';
        break;
      case 4:
        imagePath = 'assets/images/dice/dice4.png';
        break;
      case 5:
        imagePath = 'assets/images/dice/dice5.png';
        break;
      case 6:
        imagePath = 'assets/images/dice/dice6.png';
        break;
      default:
        imagePath = 'assets/images/icones/D4.png';
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 2),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
    );
  }
}