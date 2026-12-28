# frozen_string_literal: true

module Metanorma
  module Iala
    # HTML rendering for IALA documents: the IALA theme home and cover
    # templates are served by the IHO document renderer with the IALA
    # root class registered.
    module Html
      autoload :Renderer, "#{__dir__}/html/renderer"
    end
  end
end
