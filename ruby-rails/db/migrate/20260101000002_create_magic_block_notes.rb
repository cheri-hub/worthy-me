# frozen_string_literal: true

class CreateMagicBlockNotes < ActiveRecord::Migration[8.0]
  def change
    create_table :magic_block_notes, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.text :text, null: false
      t.datetime :promoted_at

      t.timestamps
    end

    add_index :magic_block_notes, %i[user_id created_at]
  end
end
