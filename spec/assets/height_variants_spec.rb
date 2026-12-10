require "spec_helper"
require "support/height_steps"

# Height variants are max-height steps named by the height they start under
# (ticket 83), declared tallest first so a shorter step wins.
RSpec.describe "Tailwind height variants" do
  root = File.expand_path("../..", __dir__)
  height_variants = HeightSteps.variants
  old_names = %w[short shorter snug tight compact cramped low]

  it "reads every step the stylesheet declares" do
    expect(HeightSteps.steps).to eq([1080, 1010, 1000, 900, 820, 800, 768])
  end

  it "looks a step up by its variant name, and raises on a name the stylesheet does not declare" do
    expect(HeightSteps.step("h-under-900")).to eq(900)
    expect { HeightSteps.step("h-under-901") }.to raise_error(KeyError)
  end

  it "sweeps both sides of every step, so the h-under-1000 edge is checked" do
    expect(HeightSteps.sweep).to include(999, 1000, 767, 768, 1079, 1080)
  end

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
