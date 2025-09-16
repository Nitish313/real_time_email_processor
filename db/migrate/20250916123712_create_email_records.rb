class CreateEmailRecords < ActiveRecord::Migration[7.0]
  def change
    create_table :email_records do |t|
      t.string :subject
      t.string :sender
      t.text :summary
      t.json :actions

      t.timestamps
    end
  end
end
