class CreateCandidateEmploymentTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_employment_types do |t|
      t.references :candidate_profile, null: false, foreign_key: true
      t.references :employment_type, null: false, foreign_key: true

      t.timestamps
    end
    add_index :candidate_employment_types, [ :candidate_profile_id, :employment_type_id ], unique: true
  end
end
