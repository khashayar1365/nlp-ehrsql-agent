class AddUniqueIndexOnPatientsMrn < ActiveRecord::Migration[7.1]
  def change
    if index_exists?(:patients, :mrn) && !index_exists?(:patients, :mrn, unique: true)
      remove_index :patients, :mrn
    end
    add_index :patients, :mrn, unique: true, if_not_exists: true
  end
end