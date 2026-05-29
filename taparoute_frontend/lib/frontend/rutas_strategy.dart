import 'bar.dart';

abstract class RutasStrategy {
  List<Bar> calcularRuta(List<Bar> baresDisponibles);
}

class Ruta {
  int id; 
  String nombre; 
  List<Bar> bares;
  RutasStrategy estrategiaOrdenacion; 

  Ruta({
    required this.id,
    required this.nombre,
    required this.bares,
    required this.estrategiaOrdenacion,
  });

  void setEstrategia(RutasStrategy nuevaEstrategia) {
    estrategiaOrdenacion = nuevaEstrategia;
  }

  List<Bar> obtenerRutaOptimizada() {
    return estrategiaOrdenacion.calcularRuta(bares);
  }
}

// Ruta por distancias
class RutaPorDistancia implements RutasStrategy {
  @override
  List<Bar> calcularRuta(List<Bar> baresDisponibles) {
    List<Bar> listaOrdenada = List.from(baresDisponibles);
    listaOrdenada.sort((a, b) => a.distancia.compareTo(b.distancia));
    return listaOrdenada;
  }
}

// Ruta según mejores valoraciones
class RutaPorValoracion implements RutasStrategy {
  @override
  List<Bar> calcularRuta(List<Bar> baresDisponibles) {
    List<Bar> listaOrdenada = List.from(baresDisponibles);
    listaOrdenada.sort((a, b) => b.valoracion.compareTo(a.valoracion));
    return listaOrdenada;
  }
}

// Ruta según los precios más baratos
class RutaPorPrecio implements RutasStrategy {
  @override
  List<Bar> calcularRuta(List<Bar> baresDisponibles) {
    List<Bar> listaOrdenada = List.from(baresDisponibles);
    listaOrdenada.sort((a, b) => a.precioMedio.compareTo(b.precioMedio));
    return listaOrdenada;
  }
}
