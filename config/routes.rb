# frozen_string_literal: true

DiscourseFileDrive::Engine.routes.draw do
  # HTML: lädt die Forum-App, die dann die Seite /drive anzeigt
  get "/" => "drive#index"
  # JSON-API
  get "/folders/:id" => "drive#show"
  post "/folders" => "drive#create_folder"
  delete "/folders/:id" => "drive#destroy_folder"
  post "/files" => "drive#create_file"
  delete "/files/:id" => "drive#destroy_file"
end

Discourse::Application.routes.draw { mount ::DiscourseFileDrive::Engine, at: "/drive" }
