class MovementsController < ApplicationController
  COLUMNS = {
    "rfc": "rfc",
    "nombre": "name",
    "tipo_mov": "movement_type",
    "fecha_inicio": "start_date",
    "tipo_empleado": "place_type",
    "desc_puesto": "position_desc",
    "clave_presupuestal": "budget_key",
    "adscripcion": "adscription",
  }

  def data
    draw   = params[:draw].to_i
    start  = [ params[:start].to_i, 0 ].max
    length = params[:length].to_i.clamp(1, 100)

    movements = Movement.order(start_date: :desc)

    movements = apply_search(movements)
    filtered = movements.count

    movements = apply_order(movements)

    # Adaptamos el desplazamiento de DataTables a Pagy
    @pagy, movements = pagy(
      movements,
      page: (start / length) + 1,
      limit: length
    )

    render json: {
      draw: draw,
      recordsTotal: Movement.count,
      recordsFiltered: filtered,
      data: movements.map do |movement|
        {
          id: movement.id,
          rfc: movement.rfc,
          nombre: movement.name,
          tipo_mov: movement.movement_type,
          fecha_inicio: movement.start_date&.strftime("%d/%m/%Y"),
          tipo_empleado: movement.place_type,
          desc_puesto: movement.position_desc,
          clave_presupuestal: movement.budget_key,
          adscripcion: movement.adscription
        }
      end
    }
  end

  def show
    @movement = Movement.find(params[:id])
  end

  private

  def apply_search(scope)
    search_text = params[:columns].values.find do |col|
      col.dig(:columnControl, :search, :value).present?
    end&.dig(:columnControl, :search, :value)

    return scope if search_text.blank?

    column = params[:columns].values.find do |col|
      col.dig(:columnControl, :search, :value).present?
    end&.dig(:data)

    if column.to_s == "fecha_inicio"
      search_by_date(scope, search_text)
    else
      column_name = COLUMNS[column.to_s.to_sym]
      execute_query(scope, column_name, search_text)
    end
  end

  def search_by_date(scope, search_text)
    castted_column_name = "start_date::text"
    execute_query(scope, castted_column_name, search_text)
  end

  def apply_order(scope)
    columns = %w[
      rfc
      name
      movement_type
      start_date
      place_type
      adscription
      current_position_desc
    ]

    column_index = params.dig(:order, "0", :column).to_i
    column = columns[column_index]

    return scope.order(start_date: :desc) unless column

    direction = params.dig(:order, "0", :dir)
    direction = %w[asc desc].include?(direction) ? direction : "asc"

    scope.order(column => direction)
  end

  def execute_query(scope, column_name, search_text)
    scope.where(
      "#{column_name} ILIKE :search",
      search: "%#{search_text}%"
    )
  end
end
