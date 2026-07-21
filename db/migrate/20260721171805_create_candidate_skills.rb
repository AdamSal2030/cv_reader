class CreateCandidateSkills < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_skills do |t|
      t.references :candidate_profile, null: false, foreign_key: true
      t.references :skill, foreign_key: true # null for unknown/custom skills (stored in custom_name)
      t.string :custom_name
      t.integer :source, null: false, default: 0

      t.timestamps
    end
    # One row per skill per candidate. Postgres treats NULLs as distinct,
    # so custom-name rows (skill_id NULL) aren't blocked by this.
    add_index :candidate_skills, [ :candidate_profile_id, :skill_id ], unique: true
  end
end
