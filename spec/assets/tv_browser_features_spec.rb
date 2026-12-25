require "spec_helper"

# SPEC, TV screen > How it is built and drawn: what Chromium 69 lacks never appears in the TV screen's CSS or
# script. Finds every tv* file under app/assets and app/javascript, so a later one is covered as it lands.
module TvBrowserFeatures
  ROOT = File.expand_path("../..", __dir__)
  FILES = Dir[File.join(ROOT, "app/{assets,javascript}/**/{tv*,tv/**/*}.{css,js}")].uniq.sort.freeze

  SELECTORS = {
    ":is()" => /:is\(/, ":where()" => /:where\(/, ":has()" => /:has\(/, ":focus-visible" => /:focus-visible/
  }.freeze

  CSS = SELECTORS.merge(
    "min()" => /(?<![\w-])min\(/, "max()" => /(?<![\w-])max\(/, "clamp()" => /(?<![\w-])clamp\(/,
    "aspect-ratio" => /(?<![\w-])aspect-ratio\s*:/, "inset" => /(?<![\w-])inset(-\w+)*\s*:/,
    "@layer" => /@layer\b/, "container queries" => /@container\b|(?<![\w-])container(-\w+)?\s*:|\d(cqw|cqh|cqi|cqb|cqmin|cqmax)\b/,
    "oklch()" => /(?<![\w-])oklch\(/, "color-mix()" => /(?<![\w-])color-mix\(/, "dvh" => /\d[dsl]v[hw]\b/
  ).freeze

  # On the script with its strings blanked, but for the selectors, which a string holds.
  JS = {
    "optional chaining" => /\?\.(?!\d)/, "??" => /\?\?/, "private fields" => /(?<![\w$])#[a-zA-Z_$]/,
    "ES modules" => /^[ \t]*(import|export)\b|(?<![\w$.])import\s*\(/
  }.freeze

  STRING = /"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`/m
  CSS_COMMENT = %r{/\*.*?\*/}m
  JS_COMMENT = %r{/\*.*?\*/|//[^\n]*}m
  STRING_OR_JS_COMMENT = Regexp.union(STRING, JS_COMMENT)

  module_function

  # [line, feature] for each use.
  def in_css(source)
    css = blank(source, CSS_COMMENT)
    matches(css, CSS) + block_faults(css)
  end

  def in_js(source)
    # Strings are matched with the comments, so a URL's // starts none.
    code = source.gsub(STRING_OR_JS_COMMENT) { |part| part.start_with?("/") ? newlines(part) : part }
    matches(code, SELECTORS) + matches(blank(code, STRING), JS)
  end

  def in_file(path) = path.end_with?(".css") ? in_css(File.read(path)) : in_js(File.read(path))

  def matches(text, features)
    features.flat_map do |name, pattern|
      text.to_enum(:scan, pattern).map { [text[0...Regexp.last_match.begin(0)].count("\n") + 1, name] }
    end
  end

  # A rule inside a rule, and a gap in a rule that does not declare itself a grid: a flex gap does nothing there.
  def block_faults(css)
    faults = []
    stack = []
    start = 0
    css.each_char.with_index do |char, i|
      next unless "{};".include?(char)

      if char == "{"
        line = css[0...i].count("\n") + 1
        faults << [line, "CSS nesting"] if stack.last && !stack.last[:at_rule]
        stack << {at_rule: css[start...i].strip.start_with?("@"), from: i + 1}
      elsif char == "}"
        block = stack.pop
        faults.concat(gap_faults(css, block[:from], i)) if block && !block[:at_rule]
      end
      start = i + 1
    end
    faults
  end

  def gap_faults(css, from, to)
    body = css[from...to]
    return [] if body.match?(/(?<![\w-])display\s*:\s*(inline-)?grid\b/)

    line = css[0...from].count("\n")
    matches(body, "flex gap" => /(?<![\w-])(row-|column-)?gap\s*:/).map { |at, name| [line + at, name] }
  end

  def blank(text, pattern) = text.gsub(pattern) { |part| newlines(part) }

  def newlines(text) = "\n" * text.count("\n")
end

RSpec.describe "The TV screen's CSS and script" do
  it "finds the TV's stylesheet and script" do
    expect(TvBrowserFeatures::FILES.map { |file| File.basename(file) }).to include("tv.css", "tv.js")
  end

  it "uses nothing Chromium 69 lacks" do
    uses = TvBrowserFeatures::FILES.flat_map do |file|
      TvBrowserFeatures.in_file(file).map { |line, feature| "#{file.delete_prefix("#{TvBrowserFeatures::ROOT}/")}:#{line} #{feature}" }
    end
    expect(uses).to eq([])
  end

  describe "the check on CSS" do
    {
      "flex gap" => ".a { display: flex;\n gap: 1vh }",
      "aspect-ratio" => ".a {\n aspect-ratio: 5 / 7 }",
      "min()" => ".a {\n width: min(10vw, 10vh) }",
      "max()" => ".a {\n width: calc(1vh + max(10vw, 10vh)) }",
      "clamp()" => ".a {\n font-size: clamp(1vh, 2vw, 3vh) }",
      "inset" => ".a {\n inset: 0 }",
      ":is()" => ".b {}\n.a:is(.c) { color: red }",
      ":where()" => ".b {}\n.a:where(.c) { color: red }",
      ":has()" => ".b {}\n.a:has(.c) { color: red }",
      ":focus-visible" => ".b {}\n.a:focus-visible { color: red }",
      "@layer" => "\n@layer base { .a { color: red } }",
      "container queries" => "\n@container (min-width: 1px) { .a { color: red } }",
      "oklch()" => ".a {\n color: oklch(0.5 0.1 20) }",
      "color-mix()" => ".a {\n color: color-mix(in srgb, red, blue) }",
      "CSS nesting" => ".a { color: red;\n .b { color: blue } }",
      "dvh" => ".a {\n height: 100dvh }"
    }.each do |feature, sample|
      it "catches #{feature}, on its line" do
        expect(TvBrowserFeatures.in_css(sample)).to eq([[2, feature]])
      end
    end

    it "catches a gap in a rule that never says it is a grid" do
      expect(TvBrowserFeatures.in_css("@media (min-width: 1px) {\n.a { column-gap: 1vh }\n}")).to eq([[2, "flex gap"]])
    end

    it "passes a grid's gap, minmax(), an inset shadow and a comment" do
      sample = <<~CSS
        /* no min(), gap: or :has() here */
        .a { display: grid; gap: 1vh; grid-template-columns: minmax(0, 1fr) }
        .b { box-shadow: inset 0 0 0 1px #000; min-width: 0; max-width: 100% }
        @media (min-width: 1px) { .c:focus { color: red } }
        @keyframes fade { from { opacity: 0 } to { opacity: 1 } }
      CSS
      expect(TvBrowserFeatures.in_css(sample)).to eq([])
    end
  end

  describe "the check on scripts" do
    {
      "optional chaining" => "var a = 1;\nvar b = a?.c;",
      "??" => "var a = 1;\nvar b = a ?? 2;",
      "private fields" => "class A {\n #count = 0 }",
      "ES modules" => "\nimport { a } from 'b';",
      ":focus-visible" => "var a;\na.matches(':focus-visible');"
    }.each do |feature, sample|
      it "catches #{feature}, on its line" do
        expect(TvBrowserFeatures.in_js(sample)).to eq([[2, feature]])
      end
    end

    it "catches an exported and a dynamically imported module" do
      expect(TvBrowserFeatures.in_js("export default 1;")).to eq([[1, "ES modules"]])
      expect(TvBrowserFeatures.in_js("var a = import('b');")).to eq([[1, "ES modules"]])
    end

    it "passes Math.min, Math.max, a plain ternary, an id in a string and a comment" do
      sample = <<~JS
        // a?.b ?? c, import
        var a = Math.min(1, Math.max(2, 3));
        var b = a ?.5 : 1;
        var c = document.querySelector("#room"), d = "http://example.com?? it's";
      JS
      expect(TvBrowserFeatures.in_js(sample)).to eq([])
    end
  end
end
