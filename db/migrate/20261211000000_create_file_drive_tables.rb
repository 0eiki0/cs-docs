# frozen_string_literal: true

class CreateFileDriveTables < ActiveRecord::Migration[7.0]
  def change
    create_table :file_drive_folders do |t|
      t.string :name, null: false, limit: 100
      t.integer :parent_id
      t.integer :user_id
      t.timestamps
    end
    add_index :file_drive_folders, :parent_id

    create_table :file_drive_files do |t|
      t.string :name, null: false
      t.integer :folder_id
      t.integer :upload_id, null: false
      t.integer :user_id
      t.timestamps
    end
    add_index :file_drive_files, :folder_id
    add_index :file_drive_files, :upload_id
  end
end
