class CreateRoutes < ActiveRecord::Migration[8.1]
  def change
    create_table :routes do |t|
      t.string :nombre
      t.string :estrategia_ordenacion

      t.timestamps
    end
  end
end
