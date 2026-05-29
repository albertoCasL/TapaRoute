import 'tapa_observer.dart';

class Bar implements SujetoObservable {
  int id;
  String nombre;
  String tapaActual;
  double latitud;
  double longitud;
  double precioMedio;
  double distancia;
  int valoracion;
  List<TapaObserver> suscriptores = [];

  Bar({
    required this.id,
    required this.nombre,
    required this.tapaActual,
    required this.latitud,
    required this.longitud,
    required this.precioMedio,
    required this.distancia,
    required this.valoracion,
  });

  @override
  void suscribir(TapaObserver observador) {
    suscriptores.add(observador);
  }

  @override
  void desuscribir(TapaObserver observador) {
    suscriptores.remove(observador);
  }

  @override
  void notificarSuscriptores() {
    for (var obs in suscriptores) {
      obs.notificarNuevaTapa(nombre, tapaActual);
    }
  }
	
  // Método para cambiar la tapa y avisar a los usuarios suscritos
  void cambiarTapaEspecial(String nuevaTapa) {
    tapaActual = nuevaTapa;
    notificarSuscriptores();
  }
}
