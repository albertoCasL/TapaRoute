require "test_helper"

class BarTest < ActiveSupport::TestCase

  # 1. TEST PARA LA C (CREATE / CREACIÓN)
  test "operacion CREATE: deberia guardar un bar correctamente en la base de datos" do
    bar = Bar.new(
      nombre: "Bar Los Manueles",
      tapa_actual: "Croquetón",
      latitud: 37.1755,
      longitud: -3.5977,
      valoracion: 4,
      precio_medio: 4.20 
    )
    assert bar.save, "FALLO en CREATE: No se pudo registrar el bar"
  end

  # 2. TEST PARA LA R (READ / LECTURA)
  test "operacion READ: deberia buscar y recuperar un bar por su nombre" do
    Bar.create!(
      nombre: "Bodegas Castañeda",
      tapa_actual: "Tabla de quesos",
      latitud: 37.1764,
      longitud: -3.5966,
      valoracion: 5,
      precio_medio: 4.00 
    )
    
    bar_recuperado = Bar.find_by(nombre: "Bodegas Castañeda")
    assert_not_nil bar_recuperado, "FALLO en READ: El bar no se encuentra en la base de datos"
    assert_equal "Tabla de quesos", bar_recuperado.tapa_actual
  end

  # 3. TEST PARA LA U (UPDATE / ACTUALIZACIÓN)
  test "operacion UPDATE: deberia modificar correctamente los atributos de un bar" do
    bar = Bar.create!(
      nombre: "La Antigualla",
      tapa_actual: "Rosca de lomo",
      latitud: 37.1784,
      longitud: -3.5985,
      valoracion: 3,
      precio_medio: 3.00 
    )

    bar.update(tapa_actual: "Super Rosca Completa")
    
    bar_actualizado = Bar.find(bar.id)
    assert_equal "Super Rosca Completa", bar_actualizado.tapa_actual, "FALLO en UPDATE: La tapa no se actualizó correctamente"
  end

  # 4. TEST PARA LA D (DELETE / BORRADO)
  test "operacion DELETE: deberia eliminar un bar de la base de datos con exito" do
    bar = Bar.create!(
      nombre: "Bar Niza",
      tapa_actual: "Bravas",
      latitud: 37.1812,
      longitud: -3.6025,
      valoracion: 4,
      precio_medio: 3.20 
    )

    id_bar = bar.id
    bar.destroy

    assert_nil Bar.find_by(id: id_bar), "FALLO en DELETE: El bar sigue existiendo tras destruirlo"
  end
end
