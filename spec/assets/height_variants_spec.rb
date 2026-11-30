require "spec_helper"

# Height variants are max-height steps named by the height they start under
# (ticket 83), declared tallest first so a shorter step wins.
RSpec.describe "Tailwind height variants" do
  root = File.expand_path("../..", __dir__)
  css = File.read(File.join(root, "app/assets/tailwind/application.css"))
  height_variants = css.scan(/@custom-variant\s+(\S+)\s+\(@media \(max-height:\s*(\d+)px\)\)/)
  old_names = %w[short shorter snug tight compact cramped low]

  it "names each one h-under-N, N one more than its max-height" do
    expect(height_variants).not_to be_empty
    height_variants.each do |name, max_height|
      expect(name).to eq("h-under-#{max_height.to_i + 1}")
    end
  end

  it "declares them tallest threshold first" do
    heights = height_variants.map { |_, max_height| max_height.to_i }
    expect(heights).to eq(heights.sort.reverse)
  end

  it "leaves no old name in use as a variant in app/" do
    files = Dir[File.join(root, "app/{views,javascript,helpers}/**/*")].select { |f| File.file?(f) }
    pattern = /(?<![\w-])(?:#{old_names.join("|")}):(?=[\w\[(-])/
    offenders = files.flat_map do |file|
      File.readlines(file).each_with_index.filter_map do |line, i|
        "#{file.delete_prefix("#{root}/")}:#{i + 1}" if line.match?(pattern)
      end
    end
    expect(offenders).to be_empty
  end
end
