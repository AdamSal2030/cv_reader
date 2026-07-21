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

puts "Seeded reference data:"
puts "  Skill groups:     #{SkillGroup.count}"
puts "  Skills:           #{Skill.count}"
puts "  Job functions:    #{JobFunction.count}"
puts "  Employment types: #{EmploymentType.count}"
puts "  Regions:          #{Region.count}"
puts "  Languages:        #{Language.count}"
puts "  Admin user:       #{admin.email_address}"
