import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart'; // <-- Importación para el GPS
import 'bar.dart';
import 'rutas_strategy.dart';

class RutaTapasScreen extends StatefulWidget {
  const RutaTapasScreen({Key? key}) : super(key: key);

  @override
  State<RutaTapasScreen> createState() => _RutaTapasScreenState();
}

class _RutaTapasScreenState extends State<RutaTapasScreen> {
  Ruta? miRuta;
  String _criterioOrdenacion = "Precio";
  bool _cargando = true;

  // Variables de control para la ubicación
  LatLng? _ubicacionInicialUsuario;
  final LatLng _ubicacionEtsiit = LatLng(37.1972, -3.6239); // Si falla nos ponemos en la ETSIIT

  @override
  void initState() {
    super.initState();
    // Al abrir la app, capturamos la ubicación
    _fijarUbicacionInicialYFetch();
  }

  // Captura única de la ubicación
  Future<void> _fijarUbicacionInicialYFetch() async {
    try {
      bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
      if (!servicioHabilitado) {
        _ubicacionInicialUsuario = _ubicacionEtsiit;
      } else {
        LocationPermission permiso = await Geolocator.checkPermission();
        if (permiso == LocationPermission.denied) {
          permiso = await Geolocator.requestPermission();
        }

        if (permiso == LocationPermission.whileInUse || permiso == LocationPermission.always) {
          // Solicitamos la posición actual una sola vez al navegador/dispositivo
          Position posicion = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high
          );
          _ubicacionInicialUsuario = LatLng(posicion.latitude, posicion.longitude);
        } else {
          _ubicacionInicialUsuario = _ubicacionEtsiit;
        }
      }
    } catch (e) {
      print("Error obteniendo GPS (usando copia de respaldo): $e");
      _ubicacionInicialUsuario = _ubicacionEtsiit;
    } finally {
      // Con la ubicación ya fijada en memoria, traemos los datos de Rails
      cargarBaresDesdeBackend();
    }
  }

  // GET: Leer bares de Rails y calcular las distancias en base a tu posición
  Future<void> cargarBaresDesdeBackend() async {
    final url = Uri.parse('http://localhost:3000/api/v1/bars');
    try {
      final respuesta = await http.get(url);
      if (respuesta.statusCode == 200) {
        List<dynamic> datosJSON = json.decode(respuesta.body);

        // Herramienta de latlong2 para calcular distancias en línea recta
        const Distance herramientaDistancia = Distance();
        final puntoDeReferencia = _ubicacionInicialUsuario ?? _ubicacionEtsiit;

        List<Bar> baresDeGranada = datosJSON.map((json) {
          double latBar = double.tryParse(json['latitud'].toString()) ?? 37.1773;
          double lngBar = double.tryParse(json['longitud'].toString()) ?? -3.5985;

          // Calculamos los metros entre tú y el bar, y los pasamos a Kilómetros
          double distanciaCalculada = herramientaDistancia.as(
              LengthUnit.Meter,
              puntoDeReferencia,
              LatLng(latBar, lngBar)
          ) / 1000.0;

          return Bar(
            id: json['id'] ?? 0,
            nombre: json['nombre'] ?? 'Bar sin nombre',
            tapaActual: json['tapa_actual'] ?? "Tapa del día",
            latitud: latBar,
            longitud: lngBar,
            precioMedio: double.tryParse(json['precio_medio'].toString()) ?? 3.5,
            distancia: distanciaCalculada, // Distancia real asignada dinámicamente
            valoracion: json['valoracion'] ?? 4,
          );
        }).toList();

        setState(() {
          miRuta = Ruta(
            id: 1,
            nombre: "Ruta de Tapas Premium",
            bares: baresDeGranada,
            estrategiaOrdenacion: _obtenerEstrategiaActual(),
          );
          _cargando = false;
        });
      }
    } catch (e) {
      setState(() { _cargando = false; miRuta = null; });
    }
  }

  // Mantiene el filtro de ordenación activo al recargar los datos de la API
  RutasStrategy _obtenerEstrategiaActual() {
    if (_criterioOrdenacion == "Rating") return RutaPorValoracion();
    if (_criterioOrdenacion == "Cerca") return RutaPorDistancia();
    return RutaPorPrecio();
  }

  // STRATEGY CON PERSISTENCIA: Cambia el algoritmo local y avisa a Rails
  Future<void> _actualizarOrden(String nuevoCriterio, RutasStrategy nuevaEstrategia) async {
    if (miRuta == null) return;

    setState(() {
      _criterioOrdenacion = nuevoCriterio;
      miRuta!.setEstrategia(nuevaEstrategia);
    });

    String estrategiaNombre = "RutaPorPrecio";
    if (nuevoCriterio == "Rating") estrategiaNombre = "RutaPorValoracion";
    if (nuevoCriterio == "Cerca") estrategiaNombre = "RutaPorDistancia";

    final url = Uri.parse('http://localhost:3000/api/v1/routes');
    try {
      await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "ruta": {
            "nombre": miRuta!.nombre,
            "estrategia_ordenacion": estrategiaNombre
          }
        }),
      );
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Estrategia '$estrategiaNombre' guardada en el Servidor"), backgroundColor: Colors.green)
      );
    } catch (e) {
      print("Error al guardar la estrategia: $e");
    }
  }

  // PUT / PATCH: Modificar tapa y precio
  Future<void> _simularCambioTapa(Bar bar) async {
    final TextEditingController controladorText = TextEditingController(text: bar.tapaActual);
    final TextEditingController controladorPrecio = TextEditingController(text: bar.precioMedio.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text("Actualizar ${bar.nombre}", style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controladorText,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Nueva Tapa", labelStyle: TextStyle(color: Colors.orange)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controladorPrecio,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Precio consumición (€)", labelStyle: TextStyle(color: Colors.orange)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              double nuevoPrecio = double.tryParse(controladorPrecio.text) ?? bar.precioMedio;

              final url = Uri.parse('http://localhost:3000/api/v1/bars/${bar.id}');
              try {
                final respuesta = await http.put(
                  url,
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({
                    "bar": {
                      "tapa_actual": controladorText.text,
                      "precio_medio": nuevoPrecio
                    }
                  }),
                );
                if (respuesta.statusCode == 200 || respuesta.statusCode == 204) {
                  Navigator.pop(context);
                  cargarBaresDesdeBackend();
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("¡Tapa y precio actualizados en el servidor!"), backgroundColor: Colors.blue)
                  );
                }
              } catch (e) {
                Navigator.pop(context);
              }
            },
            child: const Text("Actualizar Todo"),
          )
        ],
      ),
    );
  }

  // POST: Guardar una reseña asociada al Bar
  Future<void> _mostrarDialogoResena(Bar bar) async {
    final TextEditingController controladorComentario = TextEditingController();
    int puntuacionSeleccionada = 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text("Añadir Reseña a ${bar.nombre}", style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controladorComentario,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(hintText: "Escribe tu opinión...", hintStyle: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                value: puntuacionSeleccionada,
                dropdownColor: const Color(0xFF1E1E1E),
                items: [5, 4, 3, 2, 1].map((p) => DropdownMenuItem(value: p, child: Text("$p Estrellas", style: const TextStyle(color: Colors.white)))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() { puntuacionSeleccionada = val; });
                  }
                },
                decoration: const InputDecoration(labelText: "Puntuación", labelStyle: TextStyle(color: Colors.orange)),
              )
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                final url = Uri.parse('http://localhost:3000/api/v1/resenas');
                try {
                  final respuesta = await http.post(
                    url,
                    headers: {"Content-Type": "application/json"},
                    body: json.encode({
                      "resena": {
                        "bar_id": bar.id,
                        "comentario": controladorComentario.text,
                        "puntuacion": puntuacionSeleccionada
                      }
                    }),
                  );
                  if (respuesta.statusCode == 200 || respuesta.statusCode == 201) {
                    Navigator.pop(context);
                    cargarBaresDesdeBackend();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reseña guardada. ¡Media recalculada!"), backgroundColor: Colors.amber));
                  }
                } catch (e) {
                  Navigator.pop(context);
                }
              },
              child: const Text("Guardar Reseña"),
            )
          ],
        ),
      ),
    );
  }

  // POST: Crear un nuevo Bar
  Future<void> _mostrarDialogoCrearBar() async {
    final puntoReferencia = _ubicacionInicialUsuario ?? _ubicacionEtsiit;
    final nombreCtrl = TextEditingController();
    final tapaCtrl = TextEditingController();
    final precioCtrl = TextEditingController(text: "3.50");
    final latCtrl = TextEditingController(text: puntoReferencia.latitude.toStringAsFixed(4));
    final lngCtrl = TextEditingController(text: puntoReferencia.longitude.toStringAsFixed(4));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Añadir Nuevo Bar ", style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nombreCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Nombre del Bar", labelStyle: TextStyle(color: Colors.orange))),
              TextField(controller: tapaCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Tapa Estrella", labelStyle: TextStyle(color: Colors.orange))),
              TextField(controller: precioCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Precio Medio (€)", labelStyle: TextStyle(color: Colors.orange))),
              const SizedBox(height: 10),
              TextField(controller: latCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Colors.white70), decoration: const InputDecoration(labelText: "Latitud Geográfica", labelStyle: TextStyle(color: Colors.blue))),
              TextField(controller: lngCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Colors.white70), decoration: const InputDecoration(labelText: "Longitud Geográfica", labelStyle: TextStyle(color: Colors.blue))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              if (nombreCtrl.text.isEmpty || tapaCtrl.text.isEmpty) return;

              double precio = double.tryParse(precioCtrl.text) ?? 3.50;
              double latitud = double.tryParse(latCtrl.text) ?? puntoReferencia.latitude;
              double longitud = double.tryParse(lngCtrl.text) ?? puntoReferencia.longitude;

              final url = Uri.parse('http://localhost:3000/api/v1/bars');
              try {
                final respuesta = await http.post(
                  url,
                  headers: {"Content-Type": "application/json"},
                  body: json.encode({
                    "bar": {
                      "nombre": nombreCtrl.text,
                      "tapa_actual": tapaCtrl.text,
                      "latitud": latitud,
                      "longitud": longitud,
                      "precio_medio": precio,
                      "valoracion": 5
                    }
                  }),
                );

                if (respuesta.statusCode == 200 || respuesta.statusCode == 201) {
                  Navigator.pop(context);
                  cargarBaresDesdeBackend();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("¡${nombreCtrl.text} guardado!"), backgroundColor: Colors.green));
                }
              } catch (e) {
                Navigator.pop(context);
              }
            },
            child: const Text("Guardar Bar"),
          )
        ],
      ),
    );
  }

  // DELETE: Eliminar un bar
  Future<void> _borrarBar(Bar bar) async {
    final url = Uri.parse('http://localhost:3000/api/v1/bars/${bar.id}');
    try {
      final respuesta = await http.delete(url);
      if (respuesta.statusCode == 200 || respuesta.statusCode == 204) {
        cargarBaresDesdeBackend();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("🗑️ ${bar.nombre} eliminado"), backgroundColor: Colors.redAccent));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al conectar con el servidor"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const Scaffold(backgroundColor: Color(0xFF121212), body: Center(child: CircularProgressIndicator(color: Colors.orange)));
    if (miRuta == null) return const Scaffold(body: Center(child: Text("Error de conexión con la API de Rails")));

    List<Bar> baresOrdenados = miRuta!.obtenerRutaOptimizada();
    final puntoMapeo = _ubicacionInicialUsuario ?? _ubicacionEtsiit;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text("Ruta Gastronómica ", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          // Botón manual superior para recalcular la posición base
          IconButton(
            icon: const Icon(Icons.gps_fixed, color: Colors.orange),
            tooltip: "Recalcular desde mi posición actual",
            onPressed: () {
              setState(() { _cargando = true; });
              _fijarUbicacionInicialYFetch();
            },
          )
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.30,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: puntoMapeo,
                initialZoom: 14.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.taparoute.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: puntoMapeo,
                      width: 40,
                      height: 40,
                      child: Tooltip(
                        message: "Tu ubicación",
                        preferBelow: false,
                        child: const Icon(Icons.my_location, color: Colors.red, size: 28),
                      ),
                    ),
                    ...baresOrdenados.map((bar) => Marker(
                      point: LatLng(bar.latitud, bar.longitud),
                      width: 40,
                      height: 40,
                      child: Tooltip(
                        message: bar.nombre,
                        preferBelow: false,
                        child: const Icon(Icons.location_on, color: Colors.orange, size: 36),
                      ),
                    )).toList(),
                  ],
                ),
              ],
            ),
          ),

          // Filtros (Strategy)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFilterChip("Precio", Icons.euro, RutaPorPrecio()),
                _buildFilterChip("Rating", Icons.star, RutaPorValoracion()),
                _buildFilterChip("Cerca", Icons.near_me, RutaPorDistancia()),
              ],
            ),
          ),

          // Tarjetas de restaurantes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: baresOrdenados.length,
              itemBuilder: (context, index) {
                final bar = baresOrdenados[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.restaurant, color: Colors.orange),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bar.nombre, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            Text(bar.tapaActual, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            const SizedBox(height: 4),
                            Text("Precio medio: ${bar.precioMedio.toStringAsFixed(2)}€", style: const TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.w500)),

                            // Mostrar la distancia calculada en kilómetros
                            const SizedBox(height: 2),
                            Text("📍 A ${bar.distancia.toStringAsFixed(2)} km de tu inicio", style: const TextStyle(color: Colors.blueGrey, fontSize: 12, fontWeight: FontWeight.w500)),

                            const SizedBox(height: 8),
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => _simularCambioTapa(bar),
                                  child: const Text("Cambiar Tapa", style: TextStyle(color: Colors.blue, fontSize: 12, decoration: TextDecoration.underline)),
                                ),
                                const SizedBox(width: 15),
                                InkWell(
                                  onTap: () => _mostrarDialogoResena(bar),
                                  child: const Text("Opinar", style: TextStyle(color: Colors.amber, fontSize: 12, decoration: TextDecoration.underline)),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 14),
                              Text(" ${bar.valoracion}", style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF1E1E1E),
                                  title: const Text("¿Borrar establecimiento?", style: TextStyle(color: Colors.white)),
                                  content: Text("Se eliminará '${bar.nombre}' de forma permanente.", style: const TextStyle(color: Colors.grey)),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.grey))),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _borrarBar(bar);
                                      },
                                      child: const Text("Borrar"),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: _mostrarDialogoCrearBar,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, RutasStrategy estrategia) {
    bool selected = _criterioOrdenacion == label;
    return GestureDetector(
      onTap: () => _actualizarOrden(label, estrategia),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? Colors.orange : Colors.white24),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: selected ? Colors.black : Colors.orange),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: selected ? Colors.black : Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}