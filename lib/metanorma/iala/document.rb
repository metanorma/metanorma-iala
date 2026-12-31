# frozen_string_literal: true

require "metanorma-core"
require "metanorma-iho"

module Metanorma
  module Iala
    module Document
      autoload :Builder, "#{__dir__}/document/builder"
      autoload :Root, "#{__dir__}/document/root"
    end
  end
end

Metanorma::Registry.instance.register(Metanorma::Iala::Processor)

# The :iala flavor-table entry: a direct flavor (no base_flavor) on its
# own document model (Metanorma::Iala::Document::Root) and IALA
# processor, which carries the flavor's data/iala/config.yaml data and
# fonts over the IHO pipeline. The HTML renderer is the IALA flavor's
# own; the IALA theme home is registered by Metanorma::Iala.register!.
Metanorma::Core::Flavors.register(
  Metanorma::Core::Flavor.new(
    name: :iala,
    gem: "metanorma-iala",
    model_root: Metanorma::Iala::Document::Root,
    processor: Metanorma::Iala::Processor,
    pubid_module: :"Pubid::Iala",
    publisher_abbr: Metanorma::Iala::Configuration.publisher_abbr,
    doctype_map: Metanorma::Iala::Configuration.doctype_map,
    renderers: { html: lambda do |_document, **_options|
      require "metanorma/iala/html"
      Metanorma::Iala::Html::Renderer
    end },
    html_engine: :document,
  ),
)
