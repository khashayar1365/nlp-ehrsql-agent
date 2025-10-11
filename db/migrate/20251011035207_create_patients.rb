class CreatePatients < ActiveRecord::Migration[8.0]
  def change
    create_table :patients do |t|
      t.string :mrn
      t.string :first_name
      t.string :last_name
      t.date   :birth_date
      t.string :sex
      t.timestamps
    end
    add_index :patients, :mrn
  end
end
