class AddPrecioMedioToBars < ActiveRecord::Migration[8.1]
  def change
    add_column :bars, :precio_medio, :decimal
  end
end
