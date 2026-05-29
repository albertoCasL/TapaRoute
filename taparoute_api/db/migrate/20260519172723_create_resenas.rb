class CreateResenas < ActiveRecord::Migration[8.1]
  def change
    create_table :resenas do |t|
      t.references :bar, null: false, foreign_key: true
      t.string :comentario
      t.integer :puntuacion

      t.timestamps
    end
  end
end
