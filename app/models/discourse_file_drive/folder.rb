# frozen_string_literal: true

module ::DiscourseFileDrive
  class Folder < ::ActiveRecord::Base
    self.table_name = "file_drive_folders"

    belongs_to :parent, class_name: "DiscourseFileDrive::Folder", optional: true
    belongs_to :user, optional: true
    has_many :children, class_name: "DiscourseFileDrive::Folder", foreign_key: :parent_id
    has_many :files, class_name: "DiscourseFileDrive::DriveFile", foreign_key: :folder_id

    validates :name, presence: true, length: { maximum: 100 }
    validates :name, uniqueness: { scope: :parent_id, case_sensitive: false }

    # Liste der Ordner von der obersten Ebene bis zu diesem Ordner
    def path
      chain = []
      seen = Set.new
      node = self
      while node && !seen.include?(node.id)
        chain.unshift(node)
        seen << node.id
        node = node.parent
      end
      chain
    end
  end
end
