class CreateJobFunctions < ActiveRecord::Migration[8.1]
  def change
    create_table :job_functions do |t|
      t.string :name, null: false
      t.string :key, null: false
      t.boolean :clinical, null: false, default: false
      t.boolean :requires_big, null: false, default: false
      t.references :skill_group, null: false, foreign_key: true

      t.timestamps
    end
    add_index :job_functions, :key, unique: true
  end
end
