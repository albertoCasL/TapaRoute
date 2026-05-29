require "test_helper"

class ResenaTest < ActiveSupport::TestCase

  setup do
    # Creamos un bar de pruebas previo ya que las reseñas dependen (pertenecen a) un Bar
    @bar = Bar.create!(
      nombre: "Bar de Prueba para Reseñas",
      tapa_actual: "Tapa Test",
      latitud: 37.17,
      longitud: -3.59,
      valoracion: 4
    )
  end

  # 1. CREATE
  test "operacion CREATE: deberia guardar una resena asociada a un bar correctamente" do
    resena = Resena.new(
      bar: @bar,
      comentario: "Excelente servicio y tapas gigantes",
      puntuacion: 5
    )
    assert resena.save, "FALLO en CREATE: No se pudo registrar la reseña"
  end

  # 2. READ
  test "operacion READ: deberia recuperar las resenas de un bar" do
    Resena.create!(bar: @bar, comentario: "No me gustó la limpieza", puntuacion: 2)
    
    resena_recuperada = Resena.find_by(comentario: "No me gustó la limpieza")
    assert_not_nil resena_recuperada, "FALLO en READ: No se encontró la reseña"
    assert_equal @bar.id, resena_recuperada.bar_id
  end

end