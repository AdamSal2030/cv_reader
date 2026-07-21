class CreateEmploymentTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :employment_types do |t|
      t.string :name, null: false
      t.string :key, null: false

      t.timestamps
    end
    add_index :employment_types, :key, unique: true
  end
end
