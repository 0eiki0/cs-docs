# frozen_string_literal: true

module ::DiscourseFileDrive
  class DriveFile < ::ActiveRecord::Base
    self.table_name = "file_drive_files"

    belongs_to :folder, class_name: "DiscourseFileDrive::Folder", optional: true
    belongs_to :upload
    belongs_to :user, optional: true

    # Verhindert, dass Discourse die Datei als "verwaist" automatisch löscht.
    # Wird der Eintrag gelöscht, räumt Discourse den Upload später selbst auf.
    has_many :upload_references, as: :target, dependent: :delete_all

    validates :name, presence: true

    after_create { UploadReference.find_or_create_by!(upload_id: upload_id, target: self) }
  end
end
