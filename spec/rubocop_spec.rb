# frozen_string_literal: true

require "json"
require "open3"

RSpec.describe "Bundled RuboCop" do
  it "inspects the gemspec with the project configuration" do
    output, errors, status = Open3.capture3(
      RbConfig.ruby, Gem.bin_path("rubocop", "rubocop"),
      "--format", "json", "metanorma-iala.gemspec",
      chdir: File.expand_path("..", __dir__),
    )

    expect(status).to be_success, errors + output
    expect(JSON.parse(output).dig("summary", "inspected_file_count")).to eq(1)
  end
end
