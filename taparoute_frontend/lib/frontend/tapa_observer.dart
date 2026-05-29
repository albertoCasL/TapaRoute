import 'rutas_strategy.dart';

abstract class TapaObserver {
  void notificarNuevaTapa(String nombreBar, String nuevaTapa);
}

abstract class SujetoObservable {
  void suscribir(TapaObserver observador);
  void desuscribir(TapaObserver observador);
  void notificarSuscriptores();
}


class Usuario implements TapaObserver {
  int id;
  String nombreUsuario;
  String email;
  List<Ruta> rutasGuardadas = [];

  Usuario({
    required this.id,
    required this.nombreUsuario,
    required this.email,
  });

  @override
  void notificarNuevaTapa(String nombreBar, String nuevaTapa) {
    print('[NOTIFICACIÓN] @$nombreUsuario: ¡$nombreBar tiene la tapa "$nuevaTapa"!');
  }
}
