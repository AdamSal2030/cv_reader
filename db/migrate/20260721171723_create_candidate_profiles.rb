class CreateCandidateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :candidate_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.references :job_function, foreign_key: true # optional — may be unknown during onboarding

      # Personal details
      t.string :first_name
      t.string :last_name
      t.string :email
      t.string :phone
      t.string :city
      t.string :country

      # Job preferences
      t.integer :max_travel_time
      t.integer :search_status
      t.text :reason_for_looking

      # Employment & compensation
      t.decimal :desired_salary, precision: 10, scale: 2
      t.integer :desired_percentage
      t.decimal :average_daily_revenue, precision: 10, scale: 2
      t.integer :big_registration_status
      t.string :big_number
      t.integer :years_experience

      # Availability
      t.string :available_days, array: true, null: false, default: []
      t.date :available_from
      t.string :notice_period

      # Additional information
      t.text :motivation
      t.text :internal_notes
      t.text :professional_summary
      t.string :transport_types, array: true, null: false, default: []

      # Onboarding & consent
      t.boolean :consent, null: false, default: false
      t.integer :onboarding_status, null: false, default: 0

      # Per-field parser provenance: { "phone" => "extracted", "city" => "missing", ... }
      t.jsonb :extraction_metadata, null: false, default: {}

      t.timestamps
    end
  end
end
