import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AcelerometroScreen(),
  ));
}

class AcelerometroScreen extends StatefulWidget {
  const AcelerometroScreen({super.key});

  @override
  State<AcelerometroScreen> createState() => _AcelerometroScreenState();
}

class _AcelerometroScreenState extends State<AcelerometroScreen> {
  List<double>? _acelerometroValues;
  StreamSubscription<AccelerometerEvent>? _acelerometroSubscription;

  @override
  void initState() {
    super.initState();

    _acelerometroSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      setState(() {
        _acelerometroValues = [event.x, event.y, event.z];
      });
    });
  }

  @override
  void dispose() {
    _acelerometroSubscription?.cancel();
    super.dispose();
  }

  Color _getColorForPosition(String position) {
    // eixo X indica inclinação lateral
    double x = _acelerometroValues?[0] ?? 0;

    if (position == "esquerda") {
      return x < -3 ? Colors.red : Colors.grey; // inclinado para esquerda
    } else if (position == "centro") {
      return x > -3 && x < 3 ? Colors.green : Colors.grey; // posição central
    } else if (position == "direita") {
      return x > 3 ? Colors.blue : Colors.grey; // inclinado para direita
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Acelerômetro - Inclinação"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Esquerda
          Container(
            width: 100,
            height: 200,
            color: _getColorForPosition("esquerda"),
            child: const Center(child: Text("Esquerda", style: TextStyle(color: Colors.white))),
          ),

          // Centro
          Container(
            width: 100,
            height: 200,
            color: _getColorForPosition("centro"),
            child: const Center(child: Text("Centro", style: TextStyle(color: Colors.white))),
          ),

          // Direita
          Container(
            width: 100,
            height: 200,
            color: _getColorForPosition("direita"),
            child: const Center(child: Text("Direita", style: TextStyle(color: Colors.white))),
          ),
        ],
      ),
    );
  }
}
