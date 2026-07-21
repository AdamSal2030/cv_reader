class CreateSkills < ActiveRecord::Migration[8.1]
  def change
    create_table :skills do |t|
      t.string :name, null: false
      t.references :skill_group, null: false, foreign_key: true

      t.timestamps
    end
    add_index :skills, [ :skill_group_id, :name ], unique: true
  end
end
