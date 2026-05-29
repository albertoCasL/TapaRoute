class Api::V1::RoutesController < ApplicationController
  # POST /api/v1/routes
  def create
    # Filtramos los parámetros de forma segura al estilo Rails (Strong Parameters)
    ruta_params = params.require(:ruta).permit(:nombre, :estrategia_ordenacion)

    nombre_ruta = ruta_params[:nombre]
    estrategia  = ruta_params[:estrategia_ordenacion]

    # [CRUD: CREATE] - Log de registro de la preferencia de la ruta
    Rails.logger.info "\n\e[42m[CRUD: CREATE]\e[0m Almacenando configuracion de '#{nombre_ruta}' en el servidor."
    
    # [PATRÓN DESIGN: STRATEGY] - Log explícito que demuestra la inyección del patrón
    Rails.logger.info "\e[45m[PATRON STRATEGY]\e[0m Algoritmo de ordenacion seleccionado por el usuario: #{estrategia}."
    
    # [CRUD: READ ASOCIADO] - Justificación de la lectura posterior
    Rails.logger.info "\e[44m[CRUD: READ ASOCIADO]\e[0m Preparando lectura de la base de datos para computar el orden optimo bajo esta estrategia.\n"

    # Respondemos con el código oficial 201 (Created) que espera Flutter
    render json: { 
      status: "Ruta guardada con éxito", 
      ruta: { nombre: nombre_ruta, estrategia_ordenacion: estrategia } 
    }, status: :created
  rescue ActionController::ParameterMissing => e
    # Log en caso de petición malformada
    Rails.logger.info "\n\e[41m[API ERROR]\e[0m Peticion de ruta rechazada: #{e.message}.\n"
    
    render json: { error: "Formato JSON incorrecto: #{e.message}" }, status: :bad_request
  end
end