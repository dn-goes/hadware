// Classe para visualizar mapa
// Usar as bibliotecas flutter_map e latlong2

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sa_geolocator_maps/controllers/point_controller.dart';
import 'package:sa_geolocator_maps/models/point_location.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  // Atributos
  List<PointLocation> listaPontos = [];
  final _pointController = PointController();
  final _flutterMapController = MapController();

  bool _isLoading = false;
  String? _erro;

  // Método para adicionar pontos no mapa
  void _adicionarPonto() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      // Pegar a localização atual
      PointLocation novaMarcacao =
          await _pointController.pegarPontoLocalizacao();

      setState(() {
        listaPontos.add(novaMarcacao);
      });

      // Centraliza o mapa no novo ponto
      _flutterMapController.move(
        LatLng(novaMarcacao.latitude, novaMarcacao.longitude),
        15,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Ponto adicionado com sucesso!"),
          backgroundColor: Colors.green[700],
        ),
      );
    } catch (e) {
      _erro = e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro: $_erro")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Método para remover todas as marcações
  void _removerTodosPontos() {
    if (listaPontos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nenhum ponto para remover.")),
      );
      return;
    }

    setState(() {
      listaPontos.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Todas as marcações foram removidas!"),
        backgroundColor: Colors.red[700],
      ),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mapa de Localização"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            tooltip: "Adicionar localização atual",
            onPressed: _isLoading ? null : _adicionarPonto,
            icon: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : const Icon(Icons.add_location_alt, size: 28),
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _flutterMapController,
        options: const MapOptions(
          initialCenter: LatLng(-22.3353, -47.2417),
          initialZoom: 12,
        ),
        children: [
          // Camada do mapa
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.example.sa_gelocator_maps",
          ),
          // Camada das marcações
          MarkerLayer(
            markers: listaPontos.map((ponto) {
              return Marker(
                point: LatLng(ponto.latitude, ponto.longitude),
                width: 60,
                height: 60,
                child: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40,
                ),
              );
            }).toList(),
          ),
        ],
      ),

      // Botão flutuante para remover todas as marcações
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _removerTodosPontos,
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.delete_forever),
        label: const Text("Remover tudo"),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
