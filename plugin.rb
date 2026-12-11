# frozen_string_literal: true

# name: discourse-file-drive
# about: Download-Bereich mit Ordnern und Dateien (ähnlich Google Drive)
# version: 0.1.0
# authors: Forum-Team
# url: https://github.com/0eiki0/cs-docs
# required_version: 3.3.0

enabled_site_setting :file_drive_enabled

register_asset "stylesheets/file-drive.scss"

%w[
  folder
  folder-plus
  file
  file-pdf
  file-zipper
  file-image
  file-word
  file-excel
  file-audio
  file-video
  download
  upload
  trash-can
  house
].each { |name| register_svg_icon name }

module ::DiscourseFileDrive
  PLUGIN_NAME = "discourse-file-drive"

  def self.can_view?(user)
    allowed = SiteSetting.file_drive_view_groups_map
    return true if allowed.include?(Group::AUTO_GROUPS[:everyone])
    return false if user.blank?
    user.staff? || user.in_any_groups?(allowed)
  end

  def self.can_manage?(user)
    return false if user.blank?
    user.staff? || user.in_any_groups?(SiteSetting.file_drive_upload_groups_map)
  end
end

require_relative "lib/discourse_file_drive/engine"

after_initialize do
  add_to_serializer(:current_user, :can_view_file_drive) { DiscourseFileDrive.can_view?(object) }
end
