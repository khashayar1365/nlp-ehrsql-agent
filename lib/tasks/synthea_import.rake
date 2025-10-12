require 'csv'

namespace :synthea do
  # Usage: bin/rails "synthea:import_patients[data/synthea/csv/patients.csv]"
  task :import_patients, [:csv_path] => :environment do |_, args|
    path = args[:csv_path] || "data/synthea/csv/patients.csv"
    unless File.exist?(path)
      abort("CSV file not found: #{path}")
    end

    created = 0
    updated = 0

    CSV.foreach(path, headers: true) do |row|
      mrn        = row["Id"]
      first_name = row["FIRST"]
      last_name  = row["LAST"]
      birth_date = row["BIRTHDATE"]
      sex        = row["GENDER"]

      patient = Patient.find_or_initialize_by(mrn: mrn)
      patient.first_name = first_name
      patient.last_name  = last_name
      patient.birth_date = birth_date
      patient.sex        = sex

      if patient.new_record?
        created += 1 if patient.save
      else
        updated += 1 if patient.changed? && patient.save
      end
    end

    puts "Import complete. Created: #{created}, Updated: #{updated}"
  end
end
