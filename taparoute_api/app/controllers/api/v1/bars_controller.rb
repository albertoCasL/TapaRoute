class Api::V1::BarsController < ApplicationController
  # GET /api/v1/bars
  def index
    @bars = Bar.all
    
    # LOG DE LECTURA (READ)
    Rails.logger.info "\n\e[44m[CRUD: READ]\e[0m Enviando planta completa de #{@bars.count} bares geolocalizados a Flutter para el patrón Strategy.\n"
    
    render json: @bars 
  end

  # Crea un nuevo bar desde la app de Flutter
  def create
    @bar = Bar.new(bar_params)

    if @bar.save
      # LOG DE CREACIÓN (CREATE)
      Rails.logger.info "\n\e[42m[CRUD: CREATE]\e[0m ¡NUEVO BAR REGISTRADO! '#{@bar.nombre}' insertado en SQLite con coordenadas (#{@bar.latitud}, #{@bar.longitud}).\n"
      
      render json: @bar, status: :created
    else
      render json: @bar.errors, status: :unprocessable_entity
    end
  end

  # Este método recibe la petición PUT de Flutter para cambiar la tapa
  def update
    @bar = Bar.find(params[:id])
    
    # Capturamos los valores antiguos antes de que cambien en la base de datos para el log
    tapa_anterior = @bar.tapa_actual
    precio_anterior = @bar.precio_medio
    
    if @bar.update(bar_params)
      # LOG DE ACTUALIZACIÓN (UPDATE) Y ACENTUACIÓN DEL PATRÓN OBSERVER
      Rails.logger.info "\n\e[43m[CRUD: UPDATE]\e[0m Se han modificado los atributos del establecimiento: '#{@bar.nombre}'"
      
      if tapa_anterior != @bar.tapa_actual
        Rails.logger.info "\e[1;35m [PATRÓN OBSERVER ACTIVO]\e[0m 📢 Evento interceptado: La tapa cambió de '#tapa_anterior' a '#{@bar.tapa_actual}'."
        Rails.logger.info "\e[1;35m [NOTIFICACIÓN PUSH SIMULADA]\e[0m Alertas automáticas enviadas a los usuarios suscritos a este bar.\n"
      end
      
      if precio_anterior != @bar.precio_medio
        Rails.logger.info "\e[33m Cambio de tarifa en barra:\e[0m El precio medio se actualizó de #{precio_anterior}€ a #{@bar.precio_medio}€.\n"
      end

      render json: @bar, status: :ok
    else
      render json: @bar.errors, status: :unprocessable_entity
    end
  end

  # Borra un bar de la base de datos por su ID
  def destroy
    @bar = Bar.find(params[:id])
    nombre_bar = @bar.nombre
    
    @bar.destroy
    
    # LOG DE BORRADO (DELETE)
    Rails.logger.info "\n\e[41m[CRUD: DELETE]\e[0m El establecimiento '#{nombre_bar}' ha sido eliminado físicamente de SQLite."
    Rails.logger.info "\e[31m INTEGRIDAD REFERENCIAL:\e[0m Se han purgado automáticamente todas sus reseñas asociadas en cascada.\n"
    
    render json: { mensaje: "Bar eliminado correctamente" }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "El bar no existe" }, status: :not_found
  end

  private
  
  def bar_params
    params.require(:bar).permit(:nombre, :tapa_actual, :latitud, :longitud, :precio_medio, :valoracion)
  end
end