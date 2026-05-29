# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_25_161524) do
  create_table "bars", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "latitud"
    t.decimal "longitud"
    t.string "nombre"
    t.decimal "precio_medio"
    t.string "tapa_actual"
    t.datetime "updated_at", null: false
    t.integer "valoracion"
  end

  create_table "resenas", force: :cascade do |t|
    t.integer "bar_id", null: false
    t.string "comentario"
    t.datetime "created_at", null: false
    t.integer "puntuacion"
    t.datetime "updated_at", null: false
    t.index ["bar_id"], name: "index_resenas_on_bar_id"
  end

  create_table "routes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "estrategia_ordenacion"
    t.string "nombre"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "resenas", "bars"
end
