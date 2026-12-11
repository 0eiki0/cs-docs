# frozen_string_literal: true

module ::DiscourseFileDrive
  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace DiscourseFileDrive
  end
end
