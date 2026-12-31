# frozen_string_literal: true

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "metanorma/iala/version"

Gem::Specification.new do |spec|
  spec.name          = "metanorma-iala"
  spec.version       = Metanorma::Iala::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email         = ["open.source@ribose.com"]

  spec.summary       = "Metanorma flavor for IALA documents"
  spec.description   = <<~DESCRIPTION
    metanorma-iala provides the International Organization for Marine
    Aids to Navigation (IALA) document class for Metanorma: a direct
    Metanorma flavor converting through the IHO base flavor, with the
    IALA stylesheet, theme, templates, i18n, label styles and brand
    assets.
  DESCRIPTION

  spec.homepage      = "https://github.com/metanorma/metanorma-iala"
  spec.license       = "BSD-2-Clause"

  spec.files         = Dir.chdir(File.expand_path(__dir__)) do
    Dir["data/**/*", "lib/**/*", "README*", "LICENSE*"]
  end
  spec.require_paths = ["lib"]
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.0")

  spec.add_dependency "metanorma", "~> 3.6.0"
  spec.add_dependency "metanorma-iho", "~> 1.4.24"
  spec.add_dependency "metanorma-taste", "~> 1.1.43"
  spec.add_dependency "pubid", "~> 2.0", ">= 2.0.26"

  spec.add_development_dependency "kaleidl", "~> 0.1"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.6"
  spec.add_development_dependency "rubocop", "~> 1.0"
end
