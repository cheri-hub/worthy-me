# frozen_string_literal: true

class CreateDailyPills < ActiveRecord::Migration[8.0]
  def change
    create_table :daily_pills, id: :uuid do |t|
      t.text :content, null: false
      t.string :author, null: false

      t.timestamps
    end
  end
end
