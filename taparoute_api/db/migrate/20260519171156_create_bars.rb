class CreateBars < ActiveRecord::Migration[8.1]
  def change
    create_table :bars do |t|
      t.string :nombre
      t.string :tapa_actual
      t.decimal :latitud
      t.decimal :longitud
      t.integer :valoracion

      t.timestamps
    end
  end
end
