# frozen_string_literal: true

require "relaton/iala"

module Metanorma
  module Iala
    module Document
      class Builder < ::Metanorma::Iho::Document::Builder
        # The IALA bibliographic record: the IHO record built as a Relaton
        # IALA item — the IALA extension (doctype, flavor, structured
        # identifier) and the IALA doctype vocabulary (the document's
        # IALA doctype mapped onto its base doctype).
        class Bibdata < ::Metanorma::Iho::Document::Builder::Bibdata
          # The IALA extension: the shared Relaton extension fields.
          class Ext < ::Relaton::Iala::Ext
          end

          private

          def publisher_logo_path
            ::Metanorma::Iala::Configuration.publisher_logo_path
          end

          # IALA documents without a stated stage are published (the IALA
          # metanorma.yml default_stage).
          def normalized_stage
            value = attr("status") || attr("docstage") || "published"
            stage, abbr = Metanorma::Iho::M3Stages.normalize(value)
            [stage, attr("docstage-abbrev") || abbr]
          end

          def item_class
            ::Relaton::Iala::ItemData
          end

          def doctype_class
            ::Relaton::Iala::Doctype
          end

          def structured_identifier_class
            ::Relaton::Bib::StructuredIdentifier
          end

          def ext_class
            Ext
          end

          # The IALA extension carries no comment period.
          def comment_period
            nil
          end

          # The document's IALA doctype (a taste doctype) maps onto its
          # base doctype: a resolution of the General Assembly is a
          # standard, a guideline a guideline.
          def doctype
            value = attr("doctype")&.gsub(/\s+/, "-")&.downcase
            return "standard" if value.nil? || value.empty?

            map = ::Metanorma::Iala::Configuration.doctype_map
            key = value.to_sym
            map.key?(key) ? map[key].to_s : value
          end
        end
      end
    end
  end
end
