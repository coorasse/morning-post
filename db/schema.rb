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

ActiveRecord::Schema[8.1].define(version: 2026_12_01_073639) do
  create_table "letter_thief_email_messages", force: :cascade do |t|
    t.text "to"
    t.text "from"
    t.text "sender"
    t.text "cc"
    t.text "bcc"
    t.string "subject"
    t.text "body_text"
    t.text "body_html"
    t.text "headers"
    t.string "content_type"
    t.datetime "intercepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["intercepted_at"], name: "index_letter_thief_email_messages_on_intercepted_at"
  end

  create_table "posts", force: :cascade do |t|
    t.string "guid", null: false
    t.string "title", null: false
    t.string "url", null: false
    t.text "summary"
    t.datetime "published_at"
    t.datetime "delivered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guid"], name: "index_posts_on_guid", unique: true
  end

  create_table "subscribers", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "confirmation_sent_at"
    t.index ["email"], name: "index_subscribers_on_email", unique: true
  end
end
