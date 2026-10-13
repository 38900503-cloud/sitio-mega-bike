# frozen_string_literal: true

# The project can be run from a Windows path containing non-ASCII characters.
if Gem.win_platform?
  # Ruby's Windows Dir.glob does not match drive-qualified paths in this
  # environment, while Rails' resolver always expands app/views absolutely.
  # Search relative to the application root and return absolute filenames.
  module MegaBikeWindowsTemplateGlob
    private

    def template_glob(glob)
      root = Pathname.new(@path)
      cwd = Pathname.new(Dir.pwd)
      relative_root = root.relative_path_from(cwd).to_s
      Dir.glob(File.join(relative_root, glob)).filter_map do |filename|
        filename = File.expand_path(filename)
        next if File.directory?(filename)
        next unless filename.start_with?(File.join(@path, ""))

        filename
      end
    end
  end

  ActionView::FileSystemResolver.prepend(MegaBikeWindowsTemplateGlob)
end

Rails.application.config.to_prepare do
  resolver = ActionView::FileSystemResolver.new("app/views")
  paths = ActionView::PathSet.new([resolver])
  ApplicationController.view_paths = paths if defined?(ApplicationController)
end
