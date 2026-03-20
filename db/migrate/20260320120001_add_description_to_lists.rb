class AddDescriptionToLists < ActiveRecord::Migration[8.1]
  def change
    add_column :lists, :description, :text
  end
end
