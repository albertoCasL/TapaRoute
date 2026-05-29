class Bar < ApplicationRecord
  # Registramos el "Observer" usando un callback de Rails
  after_update :notificar_cambio_de_tapa, if: :saved_change_to_tapa_actual?
  #Un bar tiene muchas reseñas asociadas
  has_many :resenas, dependent: :destroy
  private

  def notificar_cambio_de_tapa
    # Aquí va la lógica del Observer en el Servidor.
    # Por ahora, simula el disparo de la alerta imprimiendo en los logs de Rails
    puts "=========================================================="
    puts "OBSERVER: El bar #{self.nombre} ha cambiado su tapa a: #{self.tapa_actual}!"
    puts "=========================================================="
    
  end
end