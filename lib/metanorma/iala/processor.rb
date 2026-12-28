# frozen_string_literal: true

require "metanorma-iho"

module Metanorma
  module Iala
    # IALA compiles through the IHO document pipeline (the IHO
    # Asciidoctor converter, presentation XML and DOCX/PDF adapters; the
    # processor's Asciidoctor backend is therefore :iho). The IALA
    # processor adds the flavor's own configuration: the input-header
    # attribute overrides, the IALA fonts, and the IALA documents' HTML
    # renderer and theme.
    class Processor < Metanorma::Iho::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :iala
        @input_format = :asciidoc
        @asciidoctor_backend = :iho
      end

      def version
        "Metanorma::Iala #{Metanorma::Iala::VERSION}"
      end

      # The flavor's own configuration model (data/iala/config.yaml),
      # carrying the document-attribute overrides.
      def flavor_data
        Metanorma::Iala::Configuration.data
      end

      # Apply the IALA flavor's configuration to the input header:
      # file-based overrides, value attributes, bibliography sort, the
      # doctype map and the bibdata URN generator. The flavor owns its
      # data; no taste is consulted.
      def process_input_adoc_overrides(attrs, options) # rubocop:disable Naming/PredicateMethod
        flavor_data.process_input_adoc_overrides(attrs, options)
        true
      end

      # The flavor's declared fonts: the IHO pipeline's manifest overlaid
      # with the typefaces and weights the IALA stylesheets ask of them.
      def fonts_manifest
        (super || {}).merge(Metanorma::Iala::Configuration.fonts_manifest)
      end

      # HTML renders through the IALA flavor (its own document model root,
      # renderer and theme home); every other format rides the IHO
      # pipeline unchanged.
      def output(isodoc_node, inname, outname, format, options = {})
        return super unless format == :html

        options_preprocess(options)
        fonts = { body: options[:bodyfont], header: options[:headerfont],
                  monospace: options[:monospacefont], }.compact
        Metanorma::Core::Isodoc.create(
          :iala, presxml: false, html_engine: :document,
                 lang: options[:language] || "en",
                 script: options[:script] || "Latn",
                 fonts: fonts.empty? ? nil : fonts,
        ).convert(inname, isodoc_node, nil, outname)
      end
    end
  end
end
