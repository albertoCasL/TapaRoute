require "test_helper"

class RouteTest < ActiveSupport::TestCase

  # 1. CREATE
  test "operacion CREATE: deberia guardar una ruta con su estrategia asignada" do
    ruta = Route.new(
      nombre: "Ruta Universitaria",
      estrategia_ordenacion: "RutaPorPrecio"
    )
    assert ruta.save, "FALLO en CREATE: No se pudo guardar la ruta"
  end

  # 2. READ
  test "operacion READ: deberia buscar una ruta por su estrategia de ordenacion" do
    Route.create!(nombre: "Ruta por el Albaicín", estrategia_ordenacion: "RutaPorDistancia")
    
    ruta_recuperada = Route.find_by(estrategia_ordenacion: "RutaPorDistancia")
    assert_not_nil ruta_recuperada, "FALLO en READ: No se encontró la ruta con esa estrategia"
    assert_equal "Ruta por el Albaicín", ruta_recuperada.nombre
  end

end