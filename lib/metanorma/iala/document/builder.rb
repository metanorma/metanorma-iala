# frozen_string_literal: true

require "metanorma-iho"
require "relaton/iala"

module Metanorma
  module Iala
    module Document
      # The IALA document builder: the IHO document conventions (the
      # preamble is the foreword, foreword and introduction sections belong
      # to the preface) over the IALA bibliographic record (a Relaton IALA
      # item) and the IALA boilerplate.
      class Builder < ::Metanorma::Iho::Document::Builder
        autoload :Bibdata, "#{__dir__}/builder/bibdata"

        private

        def bibliography_data(document)
          raise ArgumentError,
                "The IALA document model needs the flavor converter" unless @converter

          Bibdata.build(@node, converter: @converter, document: document)
        end

        # ---- boilerplate -------------------------------------------------

        # The IALA boilerplate template shipped with the gem.
        def boilerplate_template_path
          path = File.join(boilerplate_dir, "copyright.adoc")
          File.file?(path) ? path : nil
        end

        def boilerplate_dir
          if ::Metanorma::Iala.const_defined?(:DATA_DIR)
            ::Metanorma::Iala::DATA_DIR
          else
            File.expand_path("../../../../data/iala", __dir__)
          end
        end

        def boilerplate_template_vars(root)
          super.merge(
            "unpublished" => boilerplate_unpublished?(root),
            "doctype" => root.bibdata&.ext&.doctype&.content.to_s,
          )
        end

        # A draft-stage IALA document prints the draft warning statement.
        def boilerplate_unpublished?(root)
          stage = root.bibdata&.status&.stage&.content.to_s.downcase
          stage.include?("draft")
        end
      end
    end
  end
end
