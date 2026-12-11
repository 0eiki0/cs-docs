# frozen_string_literal: true

module ::DiscourseFileDrive
  class DriveController < ::ApplicationController
    requires_plugin PLUGIN_NAME

    before_action :ensure_can_view
    before_action :ensure_can_manage, except: %i[index show]

    def index
      # Normale Seitenaufrufe (HTML) laden automatisch die Forum-App.
      render_folder(nil)
    end

    def show
      folder = params[:id] == "root" ? nil : Folder.find(params[:id])
      render_folder(folder)
    end

    def create_folder
      folder =
        Folder.new(
          name: params.require(:name).to_s.strip,
          parent: find_folder(params[:parent_id]),
          user: current_user,
        )
      if folder.save
        render json: { id: folder.id }
      else
        render_json_error(folder)
      end
    end

    def destroy_folder
      folder = Folder.find(params[:id])
      if folder.children.exists? || folder.files.exists?
        return render_json_error(I18n.t("file_drive.errors.folder_not_empty"), status: 422)
      end
      folder.destroy!
      render json: success_json
    end

    def create_file
      file = params.require(:file)
      unless file.respond_to?(:tempfile)
        return render_json_error(I18n.t("file_drive.errors.no_file"), status: 422)
      end
      folder = find_folder(params[:folder_id])

      upload =
        UploadCreator.new(file.tempfile, file.original_filename, type: "file_drive").create_for(
          current_user.id,
        )
      return render_json_error(upload.errors.full_messages.join(", "), status: 422) if upload.errors.any?

      drive_file =
        DriveFile.create!(
          name: file.original_filename,
          folder: folder,
          upload: upload,
          user: current_user,
        )
      render json: { id: drive_file.id }
    end

    def destroy_file
      DriveFile.find(params[:id]).destroy!
      render json: success_json
    end

    private

    def ensure_can_view
      raise Discourse::InvalidAccess unless DiscourseFileDrive.can_view?(current_user)
    end

    def ensure_can_manage
      raise Discourse::InvalidAccess unless DiscourseFileDrive.can_manage?(current_user)
    end

    def find_folder(id)
      id.present? ? Folder.find(id) : nil
    end

    def render_folder(folder)
      folder_id = folder&.id
      folders = Folder.where(parent_id: folder_id).order("LOWER(name)")
      files =
        DriveFile.includes(:upload, :user).where(folder_id: folder_id).order("LOWER(file_drive_files.name)")

      render json: {
               folder: folder && { id: folder.id, name: folder.name },
               breadcrumbs: folder ? folder.path.map { |f| { id: f.id, name: f.name } } : [],
               can_manage: DiscourseFileDrive.can_manage?(current_user),
               folders:
                 folders.map { |f| { id: f.id, name: f.name, created_at: f.created_at } },
               files:
                 files.filter_map do |f|
                   next if f.upload.nil?
                   {
                     id: f.id,
                     name: f.name,
                     url: f.upload.short_path,
                     size: f.upload.filesize,
                     extension: f.upload.extension,
                     created_at: f.created_at,
                     username: f.user&.username,
                   }
                 end,
             }
    end
  end
end
