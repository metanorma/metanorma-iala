# frozen_string_literal: true

require "spec_helper"
require "kaleidl"
require "metanorma/html"

RSpec.describe "the IALA LADL label profile" do
  let(:data_dir) { File.expand_path("../../data/iala", __dir__) }
  let(:path) { File.join(data_dir, "iala_label_style.lml") }
  let(:gem_path) do
    File.expand_path("../../lib/metanorma/iala/label_style.lml", __dir__)
  end

  it "loads the IALA label style" do
    profile = Kaleidl.load_profile(path).to_h
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("IALA Label Style")
    expect(style["properties"]["labellers"]).not_to be_empty
  end

  it "resolves through the flavor gem's label style path" do
    expect(Metanorma::Html::LabelProfile.path_for("iala")).to eq(gem_path)
  end

  it "keeps the flavor gem copy identical to the data copy" do
    expect(File.binread(gem_path)).to eq(File.binread(path))
  end

  it "loads the guideline and standard family profiles" do
    %w[iala_guideline_label_style iala_standard_label_style].each do |name|
      profile = Kaleidl.load_profile(File.join(data_dir, "#{name}.lml")).to_h
      style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
      expect(style["properties"]["labellers"]).not_to be_empty
    end
  end
end
