# frozen_string_literal: true

module Metanorma
  # The International Organization for Marine Aids to Navigation (IALA)
  # document class: a direct Metanorma flavor over the IHO base flavor,
  # owned by this gem.
  module Iala
    autoload :VERSION, "#{__dir__}/iala/version"
    autoload :Configuration, "#{__dir__}/iala/configuration"
    autoload :Processor, "#{__dir__}/iala/processor"
    autoload :Document, "#{__dir__}/iala/document"
    autoload :Html, "#{__dir__}/iala/html"

    # The data directory shipped by this gem: the flavor config, IALA
    # stylesheets, theme profile, templates, i18n, label styles and brand
    # assets.
    DATA_DIR = File.expand_path("../../data/iala", __dir__)

    class << self
      # Register the gem-owned processor and direct flavor entry (in
      # Metanorma::Iala::Document) and the data directory as the IALA
      # HTML theme home. Called at gem load; idempotent.
      def register!
        return if @registered

        # Autoloads document.rb, which registers the IALA processor and
        # direct flavor-table entry.
        Metanorma::Iala::Document.const_defined?(:Root)
        register_theme_home
        @registered = true
      end

      private

      # Register the data directory as a complete HTML theme home so
      # Metanorma::Html::Theme.load("iala") resolves here.
      def register_theme_home
        require "metanorma/html"
        return unless defined?(Metanorma::Html::Theme)
        return unless Metanorma::Html::Theme.respond_to?(:register_theme_dir)

        Metanorma::Html::Theme.register_theme_dir(DATA_DIR)
      rescue LoadError
        # metanorma-document unavailable; the theme home stays inert.
        nil
      end
    end
  end
end
