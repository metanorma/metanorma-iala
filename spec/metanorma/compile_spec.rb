# frozen_string_literal: true

require "spec_helper"
require "fileutils"
require "metanorma"
require "tmpdir"

RSpec.describe "IALA compilation" do
  let(:fixture) do
    File.expand_path("../fixtures/iala-document.adoc", __dir__)
  end

  it "compiles an iala document through the standalone package" do
    Dir.mktmpdir("iala-compile") do |dir|
      source = File.join(dir, "document.adoc")
      FileUtils.cp(fixture, source)
      compile = Metanorma::Compile.new
      compile.compile(
        source,
        type: "iala",
        extension_keys: %i[presentation html],
        agree_to_terms: true,
        install_fonts: false,
        continue_without_fonts: true,
        output_dir: dir,
      )

      expect(compile.errors).to be_empty

      output = Dir.glob(File.join(dir, "*.presentation.xml")).first
      expect(output).not_to be_nil
      expect(File.size(output)).to be > 0
      xml = File.read(output)
      expect(xml).to include(
        "International Organization for Marine Aids to Navigation",
      )
      expect(xml).to include("IALA")

      html_output = Dir.glob(File.join(dir, "*.html")).first
      expect(html_output).not_to be_nil
      html = File.read(html_output)
      expect(html).to include(
        "International Organization for Marine Aids to Navigation",
      )
      expect(html).to include("iala-cover")
      expect(html).to include("00558C")
    end
  end
end
