# frozen_string_literal: true

class CreateWeekAnchors < ActiveRecord::Migration[8.0]
  def change
    create_table :week_anchors, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.text :text, null: false
      t.integer :desire_origin, null: false, default: 0
      t.datetime :promoted_at, null: false

      t.timestamps
    end

    add_index :week_anchors, %i[user_id promoted_at]
  end
end
