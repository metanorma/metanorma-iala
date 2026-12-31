# frozen_string_literal: true

require "spec_helper"
require "kaleidl"
require "metanorma/html"

RSpec.describe "the IALA LADL label profile" do
  let(:data_dir) { File.expand_path("../../data/iala", __dir__) }
  let(:lib_dir) { File.expand_path("../../lib/metanorma/iala", __dir__) }
  let(:guideline_path) { Metanorma::Iala.label_style_path(:guideline) }
  let(:standard_path) { Metanorma::Iala.label_style_path(:standard) }

  let(:labellers) do
    %w[
      id:clause_labeller
      id:subclause_labeller
      id:annex_labeller
      id:annex_clause_labeller
      id:annex_subclause_labeller
      id:figure_labeller
      id:annex_figure_labeller
      id:table_labeller
      id:annex_table_labeller
      id:note_labeller
    ]
  end

  def style_at(path)
    profile = Kaleidl.load_profile(path).to_h
    profile["instances"].find { |i| i["type"] == "LabelStyle" }
  end

  def label_tree(path)
    subclause = Kaleidl::ContentElement.new(id: "c1s1", type: "subclause")
    clause = Kaleidl::ContentElement.new(
      id: "c1", type: "clause", label_context: "ClauseContext",
      children: [subclause],
    )
    annex = Kaleidl::ContentElement.new(
      id: "a1", type: "annex", label_context: "AnnexContext",
    )
    tree = Kaleidl::ContentElement.new(
      id: "doc", type: "document", label_context: "DocumentContext",
      children: [clause, annex],
    )
    engine = Kaleidl::Engine.new(Kaleidl.load_profile(path))
    engine.label(tree).labels_by_element_id
  end

  it "loads the IALA default label style from the gem path" do
    style = style_at(Metanorma::Iala.label_style_path(:default))
    expect(style["properties"]["name"]).to eq("IALA Label Style")
    expect(style["properties"]["labellers"]).to eq(labellers)
  end

  it "resolves the default profile through the flavor gem's label style path" do
    expect(Metanorma::Html::LabelProfile.path_for("iala"))
      .to eq(Metanorma::Iala.label_style_path(:default))
  end

  it "resolves the S-doctype family profiles from the gem path" do
    expect(guideline_path).to eq(
      File.join(lib_dir, "iala_guideline_label_style.lml"),
    )
    expect(standard_path).to eq(
      File.join(lib_dir, "iala_standard_label_style.lml"),
    )
  end

  it "loads the guideline family style and its labellers from the gem path" do
    style = style_at(guideline_path)
    expect(style["properties"]["name"]).to eq("IALA Guideline Label Style")
    expect(style["properties"]["labellers"]).to eq(labellers)
  end

  it "loads the standard family style and its labellers from the gem path" do
    style = style_at(standard_path)
    expect(style["properties"]["name"]).to eq("IALA Standard Label Style")
    expect(style["properties"]["labellers"]).to eq(labellers)
  end

  it "labels a document tree with the guideline bare clause numbers" do
    labels = label_tree(guideline_path)
    expect(%w[c1 c1s1 a1].map { |id| labels[id].value })
      .to eq(["1", "1.1", "Annex A"])
  end

  it "labels a document tree with the standard dotted clause numbers" do
    labels = label_tree(standard_path)
    expect(%w[c1 c1s1 a1].map { |id| labels[id].value })
      .to eq(["1.", "1.1.", "Annex A"])
  end

  it "keeps the data copies identical to the gem profile copies" do
    {
      "label_style" => "iala_label_style",
      "iala_guideline_label_style" => "iala_guideline_label_style",
      "iala_standard_label_style" => "iala_standard_label_style",
    }.each do |lib_name, data_name|
      expect(File.binread(File.join(lib_dir, "#{lib_name}.lml")))
        .to eq(File.binread(File.join(data_dir, "#{data_name}.lml")))
    end
  end
end
