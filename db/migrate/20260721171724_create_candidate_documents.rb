class CreateCandidateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_documents do |t|
      t.references :candidate_profile, null: false, foreign_key: true
      t.string :document_type, null: false, default: "cv"
      t.string :original_filename
      t.string :content_type
      t.bigint :file_size
      t.integer :parsing_status, null: false, default: 0
      t.datetime :parsed_at
      t.text :parse_error

      # Raw parser output (Claude response) — for audit/re-mapping, never shown to candidates
      t.jsonb :raw_extraction, null: false, default: {}

      t.timestamps
    end
  end
end
