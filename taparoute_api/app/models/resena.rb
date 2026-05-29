class Resena < ApplicationRecord
  # Relación obligatoria: cada reseña pertenece a un bar
  belongs_to :bar

  # CALLBACK: Después de guardar una reseña en la base de datos,
  # le ordenamos al sistema que recalcule la media del bar asociado.
  after_create :actualizar_valoracion_del_bar

  private

  def actualizar_valoracion_del_bar
    # 1. Recuperamos el bar asociado a esta reseña
    bar_asociado = self.bar

    # 2. Calculamos la puntuación media de todas las reseñas que tiene este bar
    puntuacion_media = bar_asociado.resenas.average(:puntuacion)

    # 3. Actualizamos la columna 'valoracion' del bar redondeando a un entero (o con decimales)
    # Usamos .round para que se guarde como entero si tu base de datos lo pide así.
    bar_asociado.update_columns(valoracion: puntuacion_media.round)
    
    puts "=========================================================="
    puts "📊 MEDIA ACTUALIZADA: El bar #{bar_asociado.nombre} ahora tiene #{puntuacion_media.round} estrellas de media."
    puts "=========================================================="
  end
end