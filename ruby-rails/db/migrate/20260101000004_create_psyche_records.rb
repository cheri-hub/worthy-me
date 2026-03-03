# frozen_string_literal: true

class CreatePsycheRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :psyche_records, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.integer :psyche_state, null: false
      t.datetime :recorded_at, null: false

      t.timestamps
    end

    add_index :psyche_records, %i[user_id recorded_at]
  end
end
