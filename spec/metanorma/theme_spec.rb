# frozen_string_literal: true

require "spec_helper"
require "metanorma"
require "metanorma/html"
require "tmpdir"

RSpec.describe "IALA HTML theme" do
  let(:html) { render_html }
  let(:css) { File.read(File.join(Metanorma::Iala::DATA_DIR, "custom.css")) }
  let(:dark_themes) { ':root:is([data-theme="dark"], [data-theme="oled"])' }
  let(:page_link) { declaration(dark_themes, "--iala-page-link") }
  let(:box_link) { declaration(".note-block, .example, .admonition", "--iala-link") }
  let(:header_link) { declaration("th, .sourcecode pre", "--iala-link") }

  it "embeds the IALA stylesheet in the rendered document" do
    expect(html).to include(css.strip)
  end

  it "shortens the header name and keeps the full name on the cover" do
    expect(html[%r{<div class="header-doc-id">.*?</div>}m])
      .to include(">IALA S1040<")
    cover = html[%r{<section class="title-section iala-cover".*?</section>}m]
    expect(cover).to include("International Organization for Marine Aids to Navigation")
    expect(cover).to match(/class="cover-logo [^"]+"[^>]*>\s*<svg/)
    ids = html.scan(/\sid="([^"]+)"/).flatten
    expect(ids).to eq(ids.uniq)
  end

  it "keeps the compact header on screen when scrolling down on mobile" do
    mobile = css[/^@media screen and \(max-width: 767px\) \{(.*?)^\}/m, 1]
    expect(mobile).to include(".doc-header.header-hidden")
    expect(declaration(".doc-header.header-hidden", "transform")).to eq("none")
    expect(declaration(":root:has(.doc-header.header-hidden)", "--header-height"))
      .to eq("40px !important")
  end

  it "keeps the cover text readable on its own background in every theme" do
    background = declaration(":root .title-section.iala-cover", "background")
    text = declaration(":root .title-section.iala-cover :not(mark)", "color")

    expect(contrast(text, background)).to be >= 4.5
  end

  it "keeps the cover white in reading mode, over the engine's !important" do
    expect(html).to match(/^\.reading-mode \.title-section \{[^}]*!important/)
    expect(html).to include(
      ":root .reading-mode .title-section.iala-cover {\n  " \
      "background: #ffffff !important;",
    )
  end

  it "lets transparent table notes use the enclosing page, example or hovered cell" do
    expect(declaration(".table-notes .note-block", "--iala-link")).to eq("inherit")
    expect(contrast(page_link, "#0f1118")).to be >= 4.5
    expect(contrast(box_link, "#DADFF6")).to be >= 4.5
  end

  it "keeps links readable on the dark and OLED page backgrounds" do
    expect(contrast(page_link, "#0f1118")).to be >= 4.5
    expect(contrast(page_link, "#000000")).to be >= 4.5
  end

  it "keeps the IALA primary colour for links on light and sepia pages" do
    expect(declaration(":root", "--iala-page-link")).to eq("var(--mn-primary)")
    primary = Metanorma::Html::Theme.load("iala").primary
    expect(contrast(primary, "#ffffff")).to be >= 4.5
    expect(contrast(primary, "#f4edd8")).to be >= 4.5
  end

  it "uses the nearest background for screen links and leaves print links alone" do
    links = ":root .doc-content a[href]:not(.active),\n" \
            "#{dark_themes} a:not(.skip-nav, .active)"
    expect(declaration(links, "color")).to eq("var(--iala-link, var(--iala-page-link))")
    on_screen = css[/^@media screen \{\n(.*?)^\}/m, 1]
    expect(on_screen).to include(" a:not(.skip-nav, .active)")
    # A second descendant rule on anchors would override nested backgrounds.
    expect(on_screen.scan(/^ *color: (.+);$/).flatten).to eq(["var(--iala-link, var(--iala-page-link))"])
    expect(css.sub(on_screen, "")).not_to match(/--iala-(?:page-)?link|^\s*:root[^{]* a\b/)
  end

  it "keeps links in the light boxes dark on the dark page" do
    %w[#FEDB00 #DADFF6 #FFCCCC].each do |fill|
      expect(contrast(box_link, fill)).to be >= 4.5
    end
  end

  it "sets the link colour on filled cells, captions and quotes so nested boxes can override it" do
    surfaces = ".table-caption, caption, .quote, tr:is(:nth-child(even), :hover) td,\n" \
               '[data-theme="oled"] :is(.note-block, .example)'
    expect(declaration(surfaces, "--iala-link")).to eq("var(--iala-page-link)")
    expect(contrast(page_link, "#1a1d2a")).to be >= 4.5
    expect(contrast(page_link, "#1e2140")).to be >= 4.5
    expect(contrast(box_link, "#DADFF6")).to be >= 4.5
    expect(contrast(box_link, "#FEDB00")).to be >= 4.5
  end

  it "keeps table header links readable inside a dark theme example" do
    expect(contrast(header_link, "#1e2450")).to be >= 4.5
  end

  it "keeps column and row header links readable in light and sepia" do
    expect(contrast(header_link, "#00558C")).to be >= 4.5
    expect(contrast(header_link, "#6b4423")).to be >= 4.5
  end

  it "keeps source code callout links readable in light and sepia" do
    expect(contrast(header_link, "#151528")).to be >= 4.5
    expect(contrast(header_link, "#2a1e10")).to be >= 4.5
  end

  it "keeps the current search match readable" do
    selector = ":root mark.search-match.search-current"

    text = declaration(selector, "color")
    background = declaration(selector, "background")
    expect(contrast(text, background)).to be >= 4.5
  end

  def declaration(selector, property)
    rule = css.gsub(/^ +/, "")[/^#{Regexp.escape(selector)} \{([^}]+)\}/, 1]
    expect(rule).to include("#{property}:")
    rule[/^#{Regexp.escape(property)}: ([^;]+);/, 1]
  end

  def contrast(first, second)
    low, high = [first, second].map { |hex| luminance(hex) }.sort
    (high + 0.05) / (low + 0.05)
  end

  def luminance(hex)
    red, green, blue = hex.scan(/\h\h/).map do |pair|
      value = pair.to_i(16) / 255.0
      value <= 0.03928 ? value / 12.92 : ((value + 0.055) / 1.055)**2.4
    end
    (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
  end

  def render_html
    Dir.mktmpdir("iala-theme") do |dir|
      Dir.chdir(dir) do
        File.write("test.presentation.xml", <<~XML)
          <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="iala">
            <bibdata type="standard">
              <title language="en" type="main">Vessel Traffic Services</title>
              <docidentifier primary="true" type="IALA">S1040</docidentifier>
              <language current="true">en</language>
            </bibdata>
            <sections><clause id="scope"><fmt-title>Scope</fmt-title><p id="p1">Text</p></clause></sections>
          </metanorma>
        XML
        Metanorma::Core::Isodoc
          .create(:iala, presxml: false, html_engine: :document,
                         lang: "en", script: "Latn",)
          .convert("test.presentation.xml", nil, false, "out.html")
        File.read(Dir["*.html"].first, encoding: "UTF-8")
      end
    end
  end
end
