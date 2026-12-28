# frozen_string_literal: true

require "spec_helper"
require "metanorma"
require "metanorma/html"

RSpec.describe Metanorma::Iala do
  let(:flavor) { Metanorma::Core::Flavors.find(:iala) }
  let(:processor) { Metanorma::Iala::Processor.new }
  let(:configuration) { described_class::Configuration }

  describe "registration" do
    it "registers iala as a direct flavor with its own model root and processor" do
      expect(flavor).not_to be_nil
      expect(flavor.taste?).to be(false)
      expect(flavor.gem).to eq("metanorma-iala")
      expect(flavor.model_root_class).to eq(Metanorma::Iala::Document::Root)
      expect(flavor.processor).to eq(Metanorma::Iala::Processor)
      expect(flavor.publisher_abbr).to eq("IALA")
      expect(flavor.pubid_module).to eq(:"Pubid::Iala")
      expect(flavor.html_engine).to eq(:document)
      expect(flavor.doctype_map).to eq(
        standard: :standard,
        recommendation: :standard,
        guideline: :guideline,
        "model-course": :standard,
        resolution: :standard,
        "general-assembly": :standard,
        manual: :standard,
        advice: :guideline,
        report: :report,
        letter: :report,
        annex: :standard,
      )
    end

    it "has its own processor registered" do
      expect(Metanorma::Registry.instance.find_processor(:iala))
        .to be_a(Metanorma::Iala::Processor)
    end

    it "resolves an IALA document root to the direct flavor entry" do
      resolved = Metanorma::Core::Flavors.flavor_for(
        Metanorma::Iala::Document::Root.new,
      )
      expect(resolved).to eq(flavor)
      expect(resolved.taste?).to be(false)
    end

    it "loads the flavor configuration from the gem's data directory" do
      config = configuration.config
      expect(config.flavor).to eq("iala")
      expect(config.owner)
        .to eq("International Organization for Marine Aids to Navigation")
      expect(config.base_flavor).to eq("iho")
      expect(configuration.data.directory).to eq(described_class::DATA_DIR)
      expect(config.base_override.value_attributes.publisher)
        .to eq("International Organization for Marine Aids to Navigation")
    end

    it "registers the data directory as the iala theme home" do
      theme = Metanorma::Html::Theme.load("iala")
      expect(theme.theme_dir).to eq(described_class::DATA_DIR)
      expect(theme.primary).to eq("#00558C")
    end

    it "declares the fonts manifest from the flavor config" do
      expect(configuration.fonts_manifest).to eq(
        "Carlito" => [400, 700],
        "Source Code Pro" => [400, 700],
        "STIX Two Math" => [400],
        "Century Gothic" => [400, 700],
        "Arial Narrow" => [400],
      )
      expect(processor.fonts_manifest).to include(configuration.fonts_manifest)
    end

    it "resolves every file referenced by the flavor config" do
      config = configuration.config
      attrs = config.base_override.filename_attributes
      %i[copyright_notice i18n_dictionary publisher_logo htmlcoverpage
         htmlstylesheet pdfstylesheet_override].each do |attr|
        name = attrs.public_send(attr)
        next unless name

        file = File.join(described_class::DATA_DIR, name)
        expect(File.file?(file)).to be(true), "missing #{file}"
      end
      expect(File.file?(configuration.publisher_logo_path)).to be(true)
    end

    it "keeps the Asciidoctor backend on the iho pipeline" do
      expect(Metanorma::Core::FlavorLoader.asciidoctor_backend(:iala))
        .to eq(:iho)
    end
  end

  describe "processor" do
    it "reads its flavor_data from the flavor config" do
      expect(processor.flavor_data).to be_a(Metanorma::Taste::Base)
      expect(processor.flavor_data.directory).to eq(described_class::DATA_DIR)
    end

    it "applies the flavor's input header overrides from config.yaml" do
      attrs = [":doctype: recommendation", ":title: Test"]
      options = {}
      expect(processor.process_input_adoc_overrides(attrs, options))
        .to be(true)
      expect(attrs).to include(":doctype: standard")
      expect(attrs).to include(
        ":presentation-metadata-doctype-alias: recommendation",
      )
      expect(attrs).to include(
        ":publisher: International Organization for Marine Aids to Navigation",
      )
      expect(attrs).to include(":publisher_abbr: IALA")
      expect(attrs.join("\n")).to include(":sort-biblio-IALA: 1:")
      expect(options[":boilerplate-authority:"]).to end_with("copyright.adoc")
    end

    it "generates the IALA bibdata URN through the pubid-iala generator" do
      attrs = [":doctype: guideline", ":series: G", ":docnumber: 1199",
               ":edition: 1.0",]
      options = {}
      processor.process_input_adoc_overrides(attrs, options)
      expect(attrs).to include(":urn: urn:mrn:iala:pub:g1199:ed1.0")
    end

    it "keeps an explicit document urn attribute" do
      attrs = [":doctype: guideline", ":series: G", ":docnumber: 1199",
               ":urn: urn:mrn:iala:pub:custom",]
      options = {}
      processor.process_input_adoc_overrides(attrs, options)
      expect(attrs).to include(":urn: urn:mrn:iala:pub:custom")
      expect(attrs).not_to include(":urn: urn:mrn:iala:pub:g1199:ed1.0")
    end
  end
end
