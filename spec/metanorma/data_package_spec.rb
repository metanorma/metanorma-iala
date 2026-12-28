# frozen_string_literal: true

require "spec_helper"
require "metanorma/html"
require "yaml"

RSpec.describe "IALA data package" do
  let(:data_dir) { Metanorma::Iala::DATA_DIR }

  it "ships the IALA config, stylesheets, theme, templates and assets" do
    %w[
      config.yaml
      i18n.yaml
      metanorma.yml
      copyright.adoc
      custom.css
      html_iala_titlepage.html
      htmlstyle.css
      htmlstyle.scss
      iala-logo.svg
      iala-logo-full.svg
      assets/iala-logo.svg
      iala.xsl
      iala_label_style.lml
      iala_guideline_label_style.lml
      iala_standard_label_style.lml
      theme.yaml
      templates/cover.html.liquid
      templates/intro.html.liquid
      urn_generator.rb
    ].each do |file|
      path = File.join(data_dir, file)
      expect(File.file?(path)).to be(true), "missing #{path}"
    end
  end

  it "declares the IALA theme extending the IHO theme" do
    theme = YAML.safe_load_file(File.join(data_dir, "theme.yaml"),
                                aliases: false,)
    expect(theme["extends"]).to eq("iho")
    expect(theme["publishers"]).to eq(["IALA"])
    expect(theme["primary"]).to eq("#00558C")
    expect(theme["cover_template"]).to eq("cover.html.liquid")
    expect(theme["intro_template"]).to eq("intro.html.liquid")
  end

  it "declares the IALA doctype vocabulary in config.yaml" do
    config = Metanorma::Iala::Configuration.config
    expect(config.doctypes.map(&:taste)).to eq(
      %w[standard recommendation guideline model-course resolution
         general-assembly manual advice report letter annex],
    )
  end

  it "loads the IALA i18n dictionary" do
    i18n = YAML.safe_load_file(File.join(data_dir, "i18n.yaml"),
                               aliases: false,)
    expect(i18n["doctype_dict"]["recommendation"]).to eq("Recommendation")
    expect(i18n["table_of_contents"]).to eq("Contents")
  end

  it "ships the urn-generator shim that registers the pubid-iala generator" do
    Metanorma::Taste::UrnGenerator.load_shim(data_dir)
    urn = Metanorma::Taste::UrnGenerator.generate(
      "pubid-iala", { "series" => "G", "docnumber" => "1199",
                      "edition" => "1.0", },
    )
    expect(urn).to eq("urn:mrn:iala:pub:g1199:ed1.0")
  end
end
