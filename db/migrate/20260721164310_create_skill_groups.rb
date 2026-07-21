class CreateSkillGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :skill_groups do |t|
      t.string :name, null: false

      t.timestamps
    end
    add_index :skill_groups, :name, unique: true
  end
end
