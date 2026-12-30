# frozen_string_literal: true

require "spec_helper"
require "metanorma/iala/document"
require "metanorma/iho/document"

# The IALA document builder over typed Ceradoc CoreModel nodes: the Relaton
# IALA bibliographic record and the IALA boilerplate.
RSpec.describe Metanorma::Iala::Document::Builder do
  let(:core) { Ceradoc::CoreModel }
  let(:attributes) do
    {
      "doctype" => "general-assembly",
      "series" => "GA01",
      "docnumber" => "02",
      "docidentifier" => "GA01.02",
      "language" => "en",
      "published-date" => "2025-02-18",
      "copyright-year" => "2025",
      "urn" => "urn:mrn:iala:pub:ga01.02",
      "publisher" => "International Organization for Marine Aids to Navigation",
      "publisher_abbr" => "IALA",
      "mn-document-class" => "iala",
    }
  end
  let(:node) { Metanorma::Document::Builder::Attributes.new(attributes) }
  let(:converter) do
    Metanorma::Document::Builder::FlavorConverter.for(:iho, node)
  end

  def paragraph(text)
    core::ParagraphBlock.new(children: [core::TextContent.new(text: text)])
  end

  def build(*children)
    document = core::DocumentElement.new(
      title: "Resolution on the Delegation of Responsibility",
      children: children,
    )
    described_class.build(document,
                          root_class: Metanorma::Iala::Document::Root,
                          converter: converter, node: node)
  end

  let(:body) do
    core::SectionElement.new(
      title: "Scope", level: 1,
      children: [paragraph("THE ASSEMBLY,")],
    )
  end

  describe "the IALA bibliographic record" do
    let(:root) { build(body) }
    let(:bibdata) { root.bibdata }

    it "builds a Relaton IALA item with the IALA identifier and urn" do
      expect(bibdata).to be_a(Relaton::Iala::ItemData)
      expect(bibdata.docidentifier.first.type).to eq("IALA")
      expect(bibdata.docidentifier.first.content).to eq("GA01.02")
      expect(bibdata.source.first.type).to eq("urn")
      expect(bibdata.source.first.content).to eq("urn:mrn:iala:pub:ga01.02")
    end

    it "names the IALA publisher organization from the document attributes" do
      publisher = bibdata.contributor.find { |c| c.role.first.type == "publisher" }
      expect(publisher.organization.name.first.content)
        .to eq("International Organization for Marine Aids to Navigation")
      expect(publisher.organization.abbreviation.content).to eq("IALA")
    end

    it "maps the IALA doctype onto its base doctype in the extension" do
      expect(bibdata.ext).to be_a(Metanorma::Iala::Document::Builder::Bibdata::Ext)
      expect(bibdata.ext.doctype.content).to eq("standard")
      expect(bibdata.ext.flavor).to eq("iho")
      expect(bibdata.ext.structuredidentifier.first.docnumber).to eq("02")
    end

    it "serializes the IALA bibliography as the document's bibdata" do
      xml = root.to_xml
      expect(xml).to include('<docidentifier type="IALA" primary="true">GA01.02</docidentifier>')
      expect(xml).to include('<uri type="urn">urn:mrn:iala:pub:ga01.02</uri>')
    end
  end

  describe "the IALA boilerplate" do
    let(:root) { build(body) }

    it "builds the IALA copyright, license and feedback statements" do
      boilerplate = root.boilerplate
      expect(boilerplate.copyright_statement).not_to be_empty
      expect(boilerplate.license_statement).not_to be_empty
      expect(boilerplate.feedback_statement).not_to be_empty
      xml = boilerplate.to_xml
      expect(xml).to include("© Copyright International Organization for Marine Aids to Navigation (IALA) 2025")
      expect(xml).not_to include("Warning for Drafts")
    end

    it "prints the draft warning notice for an unpublished document" do
      attributes["status"] = "draft"
      root = build(body)
      expect(root.boilerplate.to_xml).to include("Warning for Drafts")
    end
  end

  describe "the document front matter" do
    let(:root) do
      build(
        paragraph("Adopted on 18 February 2025."),
        core::SectionElement.new(title: "Introduction", level: 1,
                                 children: [paragraph("The scope.")]),
        body,
      )
    end

    it "builds the preamble as the foreword and an Introduction into the preface" do
      expect(root.preface.foreword.paragraphs.first.text.join)
        .to eq("Adopted on 18 February 2025.")
      expect(root.preface.introduction.title.text.join).to eq("Introduction")
      expect(root.sections.clause.map { |c| c.title.text.join }).to eq(["Scope"])
    end
  end
end
