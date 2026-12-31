# frozen_string_literal: true

require "spec_helper"
require "metanorma"
require "metanorma/html"
require "tmpdir"

RSpec.describe "IALA HTML theme" do
  let(:html) { render_html }
  let(:css) { File.read(File.join(Metanorma::Iala::DATA_DIR, "custom.css")) }
  let(:dark_surface_links) { ":root[data-theme] :is(th, .sourcecode pre) a[href]" }
  let(:dark_box_links) do
    ':root[data-theme="dark"] ' \
      ":is(.note-block, .example, .admonition) a:not(.skip-nav)"
  end
  let(:box_link_color) do
    oled = ':root[data-theme="oled"] .admonition a:not(.skip-nav)'
    color("#{dark_box_links},\n#{oled}", "color")
  end
  let(:table_note_links) do
    ':root[data-theme="dark"] .table-notes .note-block a:not(.skip-nav)'
  end

  it "shortens the header name and keeps the full name on the cover" do
    expect(html[%r{<div class="header-doc-id">.*?</div>}m])
      .to include(">IALA S1040<")
    expect(html[%r{<section class="title-section iala-cover".*?</section>}m])
      .to include("International Organization for Marine Aids to Navigation")
  end

  it "keeps the cover text readable on its own background in every theme" do
    background = color(":root .title-section.iala-cover", "background")
    text = color(":root .title-section.iala-cover :not(mark)", "color")

    expect(contrast(text, background)).to be >= 4.5
  end

  it "keeps the cover white in reading mode, over the engine's !important" do
    expect(html).to match(/^\.reading-mode \.title-section \{[^}]*!important/)
    expect(html).to include(
      ":root .reading-mode .title-section.iala-cover {\n  " \
      "background: #ffffff !important;",
    )
  end

  it "keeps table note links light on the dark page" do
    link = color(table_note_links, "color")

    expect(contrast(link, "#0f1118")).to be >= 4.5
  end

  it "keeps links readable on the dark and OLED page backgrounds" do
    link = color(':root[data-theme="dark"] a:not(.skip-nav, .active),' \
                 "\n" ':root[data-theme="oled"] a:not(.skip-nav, .active)', "color")

    expect(contrast(link, "#0f1118")).to be >= 4.5
    expect(contrast(link, "#000000")).to be >= 4.5
  end

  it "recolours links on screen only, so that they print black on white" do
    on_screen = css[/^@media screen \{\n(.*?)^\}/m, 1]
    expect(on_screen).to include(" a:not(.skip-nav, .active)")
    expect(css.sub(on_screen, "")).not_to match(/^\s*:root\[data-theme[^{]* a\b/)
  end

  it "keeps links in the light boxes dark on the dark page" do
    %w[#FEDB00 #DADFF6 #FFCCCC].each do |fill|
      expect(contrast(box_link_color, fill)).to be >= 4.5
    end
  end

  it "keeps links readable in even and hovered rows inside examples and notes" do
    rows = ':root[data-theme="dark"] tr:is(:nth-child(even), :hover) td a[href]'
    link = color("#{rows},\n#{table_note_links}", "color")

    expect(css.index(rows)).to be > css.index(dark_box_links)
    expect(contrast(link, "#1a1d2a")).to be >= 4.5
    expect(contrast(link, "#1e2140")).to be >= 4.5
    %w[#DADFF6 #FEDB00].each do |fill|
      expect(contrast(box_link_color, fill)).to be >= 4.5
    end
  end

  it "keeps table header links readable inside a dark theme example" do
    link = color(dark_surface_links, "color")
    expect(css.index(dark_surface_links)).to be > css.index(dark_box_links)
    expect(contrast(link, "#1e2450")).to be >= 4.5
  end

  it "keeps column and row header links readable in light and sepia" do
    link = color(dark_surface_links, "color")

    expect(contrast(link, "#00558C")).to be >= 4.5
    expect(contrast(link, "#6b4423")).to be >= 4.5
  end

  it "keeps source code callout links readable in light and sepia" do
    link = color(dark_surface_links, "color")

    expect(contrast(link, "#151528")).to be >= 4.5
    expect(contrast(link, "#2a1e10")).to be >= 4.5
  end

  it "keeps the current search match readable" do
    selector = ":root mark.search-match.search-current"

    expect(contrast(color(selector, "color"), color(selector, "background")))
      .to be >= 4.5
  end

  def color(selector, property)
    # rules inside @media are indented
    rule = html.gsub(/^ +/, "")[/^#{Regexp.escape(selector)} \{(.*?)\}/m, 1]
    expect(css.gsub(/^ +/, "")).to include("#{selector} {")
    rule[/^\s*#{property}: (#\h{6});/, 1]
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
                         lang: "en", script: "Latn")
          .convert("test.presentation.xml", nil, false, "out.html")
        File.read(Dir["*.html"].first, encoding: "UTF-8")
      end
    end
  end
end
