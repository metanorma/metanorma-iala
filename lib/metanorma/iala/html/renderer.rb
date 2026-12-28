# frozen_string_literal: true

require "metanorma-iho"
require_relative "../document"

module Metanorma
  module Iala
    module Html
      # Renders IALA documents on the IHO renderer: IALA documents reuse
      # the IHO (standoc) section vocabulary; the IALA root class is
      # registered here and the theme resolves from this gem's data/iala
      # theme home.
      class Renderer < Metanorma::Iho::Html::Renderer
        register_render Metanorma::Iala::Document::Root,
                        :render_standard_document
      end
    end
  end
end
