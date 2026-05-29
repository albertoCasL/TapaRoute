class Api::V1::ResenasController < ApplicationController
  # POST /api/v1/resenas
  def create
    resena_params = params.require(:resena).permit(:bar_id, :comentario, :puntuacion)
    @resena = Resena.new(resena_params)

    if @resena.save
      # [CRUD: CREATE] - Log de inserción física en la base de datos
      Rails.logger.info "\n\e[42m[CRUD: CREATE]\e[0m Nueva resena registrada en SQLite para el Bar ID: #{@resena.bar_id} (Puntuacion: #{@resena.puntuacion})."
      
      # [CRUD: READ IMPLÍCITO] - Explicación de la lectura en segundo plano
      Rails.logger.info "\e[44m[CRUD: READ AUTOMATICO]\e[0m El modelo Resena activa el callback after_create."
      Rails.logger.info "\e[34m[CONSULTA SQL: AGREGACION]\e[0m Rails lee el historico de la tabla resenas para computar la media matematica del establecimiento.\n"
      
      render json: @resena, status: :created
    else
      # Log en caso de que los parámetros no superen las validaciones
      Rails.logger.info "\n\e[41m[API ERROR]\e[0m No se pudo guardar la resena debido a fallos de validacion: #{@resena.errors.full_messages.join(', ')}.\n"
      
      render json: { errores: @resena.errors.full_messages }, status: :unprocessable_entity
    end
  end
end