# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec

# Site build dependencies for the IALA collection pipeline. The sources in
# metanorma.yml are compiled with the metanorma CLI libraries.
gem "metanorma-cli", "~> 1.19"
gem "metanorma-plugin-lutaml", "~> 0.7.116"
gem "metanorma-plugin-plantuml", "~> 1.0.17"
