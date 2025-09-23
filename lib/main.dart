// Jay Patel
// jpatel194
// 002701823

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int _energyLevel = 100; //  new energy level variable

  TextEditingController _nameController = TextEditingController();

  Timer? hungerTimer;
  Timer? winTimer;
  bool gameOver = false;
  bool gameWon = false;

  @override
  void initState() {
    super.initState();

    // Hunger increases every 30s
    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (!gameOver && !gameWon) {
        setState(() {
          hungerLevel += 5;
          if (hungerLevel > 100) hungerLevel = 100;
          _checkLossCondition();
        });
      }
    });

    // Check win condition (happiness > 80 for 3 minutes)
    winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!gameOver && !gameWon) {
        if (happinessLevel > 80) {
          Future.delayed(Duration(minutes: 3), () {
            if (happinessLevel > 80 && !gameOver) {
              setState(() {
                gameWon = true;
              });
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _playWithPet() {
    if (gameOver || gameWon) return;
    if (_energyLevel <= 0) return; //  can't play if no energy

    setState(() {
      happinessLevel += 10;
      if (happinessLevel > 100) happinessLevel = 100;

      _updateHunger();

      // playing consumes energy
      _energyLevel -= 15;
      if (_energyLevel < 0) _energyLevel = 0;

      _checkLossCondition();
    });
  }

  void _feedPet() {
    if (gameOver || gameWon) return;
    setState(() {
      hungerLevel -= 10;
      if (hungerLevel < 0) hungerLevel = 0;

      _updateHappiness();

      // feeding restores energy slightly
      _energyLevel += 10;
      if (_energyLevel > 100) _energyLevel = 100;

      _checkLossCondition();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 5; // Pet gets upset when too hungry
    } else {
      happinessLevel += 5;
    }
    if (happinessLevel > 100) happinessLevel = 100;
    if (happinessLevel < 0) happinessLevel = 0;
  }

  void _updateHunger() {
    hungerLevel += 5;
    if (hungerLevel > 100) hungerLevel = 100;
  }

  void _checkLossCondition() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() {
        gameOver = true;
      });
    }
  }

  // Mood text + emoji
  String getMood() {
    if (happinessLevel > 70) return " Happy";
    if (happinessLevel >= 30) return " Neutral";
    return " Unhappy";
  }

  // Dynamic tint color
  Color getPetColor() {
    if (happinessLevel > 70) return Colors.green;
    if (happinessLevel >= 30) return Colors.yellow;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
      ),
      body: Center(
        child: gameOver
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    " Game Over!",
                    style: TextStyle(fontSize: 30, color: Colors.red),
                  ),
                  Text(
                    "$petName couldn’t survive...",
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              )
            : gameWon
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        " You Win!",
                        style: TextStyle(fontSize: 30, color: Colors.green),
                      ),
                      Text(
                        "$petName is living a happy life!",
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      // Pet Name Input
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: "Enter Pet Name",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            petName = _nameController.text.isEmpty
                                ? "Your Pet"
                                : _nameController.text;
                          });
                        },
                        child: Text("Set Pet Name"),
                      ),
                      SizedBox(height: 20),

                      // Pet Image with tint
                      ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          getPetColor().withOpacity(0.5),
                          BlendMode.srcATop,
                        ),
                        child: Image.asset(
                          "assets/cat-1858946_640.png", // put your pet image here
                          height: 250,
                          width: 250,
                          fit: BoxFit.contain,
                        ),
                      ),

                      SizedBox(height: 16.0),

                      Text(
                        'Name: $petName',
                        style: TextStyle(fontSize: 20.0),
                      ),
                      SizedBox(height: 16.0),
                      Text(
                        'Happiness Level: $happinessLevel',
                        style: TextStyle(fontSize: 20.0),
                      ),
                      SizedBox(height: 16.0),
                      Text(
                        'Mood: ${getMood()}',
                        style: TextStyle(fontSize: 20.0),
                      ),
                      SizedBox(height: 16.0),
                      Text(
                        'Hunger Level: $hungerLevel',
                        style: TextStyle(fontSize: 20.0),
                      ),

                      //  New Energy Bar
                      SizedBox(height: 16.0),
                      Text(
                        'Energy Level: $_energyLevel',
                        style: TextStyle(fontSize: 20.0),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30.0, vertical: 8.0),
                        child: LinearProgressIndicator(
                          value: _energyLevel / 100,
                          backgroundColor: Colors.grey[300],
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.blue),
                          minHeight: 15,
                        ),
                      ),

                      SizedBox(height: 32.0),

                      ElevatedButton(
                        onPressed: _playWithPet,
                        child: Text('Play with $petName'),
                      ),
                      SizedBox(height: 16.0),
                      ElevatedButton(
                        onPressed: _feedPet,
                        child: Text('Feed $petName'),
                      ),
                    ],
                  ),
      ),
    );
  }
}
