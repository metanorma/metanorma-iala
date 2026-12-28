# frozen_string_literal: true

require "metanorma/standoc"
require "metanorma-iho"

module Metanorma
  module Iala
    module Document
      # IALA documents follow the IHO (generic/standoc) schema. A class
      # of their own lets the flavor table tell them apart from IHO ones
      # (and from any IALA taste entry layered over the IHO root), so the
      # IALA flavor entry and theme are used.
      class Root < Lutaml::Model::Serializable
        include Metanorma::Standoc::Document::RootAttributes

        attribute :bibdata,
                  Metanorma::Iho::Document::Metadata::IhoBibliographicItem
        attribute :preface,
                  Metanorma::Standoc::Document::Sections::Preface
        attribute :sections,
                  Metanorma::Standoc::Document::Sections::Sections
        attribute :annex,
                  Metanorma::Standoc::Document::Sections::AnnexSection,
                  collection: true

        xml do
          element "metanorma"
          namespace Metanorma::Standoc::Document::Namespace

          Metanorma::Standoc::Document::RootXmlMapping.apply(self)
        end
      end
    end
  end
end
