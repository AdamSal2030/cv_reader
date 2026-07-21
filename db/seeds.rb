# DentLink reference data (the platform's fixed vocabulary).
# Idempotent — safe to run repeatedly (find_or_create / update on natural keys).

# --- Skill groups and their skills (shown by job function) ---
SKILLS_BY_GROUP = {
  "Dentist" => [ "Endodontics", "Restorative dentistry", "Pediatric dentistry", "Oral surgery", "Aligners" ],
  "Dental hygienist" => [ "Periodontology", "Prevention", "Scaling", "Patient education" ],
  "Dental assistant" => [ "Chairside assistance", "Sterilization", "Orthodontics", "Prevention" ],
  "Front-office" => [ "Planning", "Phone handling", "Invoicing", "Patient communication" ],
  "Practice manager" => [ "Team management", "Scheduling", "HR", "Practice operations" ],
  "Dental technician" => [ "Prosthetics", "CAD/CAM", "Crown and bridge work" ]
}.freeze

skill_groups = {}
SKILLS_BY_GROUP.each do |group_name, skills|
  group = SkillGroup.find_or_create_by!(name: group_name)
  skills.each { |skill_name| Skill.find_or_create_by!(skill_group: group, name: skill_name) }
  skill_groups[group_name] = group
end

# --- Job functions (fixed categories; clinical / requires_big drive the form) ---
# clinical     => show average daily revenue + clinical skills
# requires_big => show BIG registration fields
JOB_FUNCTIONS = [
  { name: "General dentist",             key: "general_dentist",           clinical: true,  requires_big: true,  group: "Dentist" },
  { name: "Specialist",                  key: "specialist",                clinical: true,  requires_big: true,  group: "Dentist" },
  { name: "Dental hygienist",            key: "dental_hygienist",          clinical: true,  requires_big: true,  group: "Dental hygienist" },
  { name: "Prevention assistant",        key: "prevention_assistant",      clinical: true,  requires_big: false, group: "Dental assistant" },
  { name: "Paro-prevention assistant",   key: "paro_prevention_assistant", clinical: true,  requires_big: false, group: "Dental assistant" },
  { name: "Orthodontic assistant",       key: "orthodontic_assistant",     clinical: false, requires_big: false, group: "Dental assistant" },
  { name: "Dental assistant",            key: "dental_assistant",          clinical: false, requires_big: false, group: "Dental assistant" },
  { name: "Front-office / receptionist", key: "front_office",              clinical: false, requires_big: false, group: "Front-office" },
  { name: "Practice manager",            key: "practice_manager",          clinical: false, requires_big: false, group: "Practice manager" },
  { name: "Dental technician",           key: "dental_technician",         clinical: false, requires_big: false, group: "Dental technician" }
].freeze

JOB_FUNCTIONS.each do |attrs|
  JobFunction.find_or_initialize_by(key: attrs[:key]).update!(
    name: attrs[:name],
    clinical: attrs[:clinical],
    requires_big: attrs[:requires_big],
    skill_group: skill_groups.fetch(attrs[:group])
  )
end

# --- Employment types (drive salary vs percentage fields) ---
EMPLOYMENT_TYPES = [
  { name: "Employed",                  key: "employed" },
  { name: "Self-employed / freelance", key: "self_employed" },
  { name: "Percentage-based",          key: "percentage_based" },
  { name: "Temporary / locum",         key: "temporary" }
].freeze

EMPLOYMENT_TYPES.each do |attrs|
  EmploymentType.find_or_initialize_by(key: attrs[:key]).update!(name: attrs[:name])
end

# --- Regions (Dutch provinces) ---
REGIONS = [
  "Drenthe", "Flevoland", "Friesland", "Gelderland", "Groningen", "Limburg",
  "Noord-Brabant", "Noord-Holland", "Overijssel", "Utrecht", "Zeeland", "Zuid-Holland"
].freeze

REGIONS.each { |name| Region.find_or_create_by!(name: name) }

# --- Languages (Dutch + English at minimum, plus common European languages) ---
LANGUAGES = [
  "Dutch", "English", "German", "French", "Spanish", "Italian",
  "Polish", "Portuguese", "Turkish", "Arabic", "Romanian"
].freeze

LANGUAGES.each { |name| Language.find_or_create_by!(name: name) }

# --- Admin / recruiter account (for the admin view) ---
admin = User.find_or_initialize_by(email_address: "admin@dentallink.com")
admin.password = "12345678" if admin.new_record?
admin.admin = true
admin.save!

# --- Sample candidates (so the admin view has data to browse) ---
SAMPLE_CANDIDATES = [
  { first_name: "Anke", last_name: "de Vries", city: "Utrecht", job: "dental_hygienist", years: 8,
    search: "active", skills: [ "Periodontology", "Scaling", "Prevention" ], regions: [ "Utrecht", "Gelderland" ],
    employment: [ "employed" ], languages: [ "Dutch", "English" ], days: %w[monday tuesday wednesday] },
  { first_name: "Jeroen", last_name: "Bakker", city: "Amsterdam", job: "general_dentist", years: 12,
    search: "passive", skills: [ "Endodontics", "Restorative dentistry", "Aligners" ], regions: [ "Noord-Holland" ],
    employment: [ "self_employed" ], languages: [ "Dutch", "English", "German" ], days: %w[monday tuesday thursday friday] },
  { first_name: "Fatima", last_name: "El Amrani", city: "Rotterdam", job: "dental_assistant", years: 4,
    search: "active", skills: [ "Chairside assistance", "Sterilization" ], regions: [ "Zuid-Holland" ],
    employment: [ "employed", "temporary" ], languages: [ "Dutch", "Arabic", "English" ], days: %w[wednesday thursday friday] },
  { first_name: "Sophie", last_name: "Jansen", city: "Eindhoven", job: "practice_manager", years: 10,
    search: "passive", skills: [ "Team management", "Scheduling", "HR" ], regions: [ "Noord-Brabant" ],
    employment: [ "employed" ], languages: [ "Dutch", "English" ], days: %w[monday tuesday wednesday thursday friday] },
  { first_name: "Lucas", last_name: "Meijer", city: "Groningen", job: "dental_technician", years: 6,
    search: "active", skills: [ "Prosthetics", "CAD/CAM" ], regions: [ "Groningen", "Drenthe" ],
    employment: [ "employed" ], languages: [ "Dutch" ], days: %w[monday tuesday wednesday thursday] },
  { first_name: "Emma", last_name: "Visser", city: "Utrecht", job: "front_office", years: 3,
    search: "active", skills: [ "Planning", "Phone handling", "Patient communication" ], regions: [ "Utrecht" ],
    employment: [ "employed" ], languages: [ "Dutch", "English" ], days: %w[monday wednesday friday] }
].freeze

SAMPLE_CANDIDATES.each_with_index do |attrs, index|
  email = "candidate#{index + 1}@example.com"
  user = User.find_or_initialize_by(email_address: email)
  user.password = "password123" if user.new_record?
  user.save!

  profile = user.candidate_profile || user.build_candidate_profile
  profile.assign_attributes(
    first_name: attrs[:first_name], last_name: attrs[:last_name], email: email,
    phone: "+31 6 1000 000#{index}", city: attrs[:city], country: "Netherlands",
    job_function: JobFunction.find_by(key: attrs[:job]), years_experience: attrs[:years],
    search_status: attrs[:search], max_travel_time: 30, available_from: Date.current,
    available_days: attrs[:days], consent: true, onboarding_status: :completed,
    professional_summary: "#{attrs[:first_name]} is a #{attrs[:job].humanize.downcase} with #{attrs[:years]} years of experience."
  )
  profile.save!(validate: false)

  profile.regions = Region.where(name: attrs[:regions])
  profile.employment_types = EmploymentType.where(key: attrs[:employment])
  profile.languages = Language.where(name: attrs[:languages])
  profile.candidate_skills.destroy_all
  Skill.where(name: attrs[:skills]).find_each do |skill|
    profile.candidate_skills.create!(skill: skill, source: :extracted)
  end
end

puts "Seeded reference data:"
puts "  Skill groups:     #{SkillGroup.count}"
puts "  Skills:           #{Skill.count}"
puts "  Job functions:    #{JobFunction.count}"
puts "  Employment types: #{EmploymentType.count}"
puts "  Regions:          #{Region.count}"
puts "  Languages:        #{Language.count}"
puts "  Admin user:       #{admin.email_address}"
puts "  Sample candidates: #{CandidateProfile.count}"
