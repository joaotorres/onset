# The height steps the stylesheet declares, one reader for every spec that
# needs them: `@custom-variant h-under-N (@media (max-height: Mpx))` lines of
# app/assets/tailwind/application.css. Plain Ruby, so a spec that loads only
# spec_helper can require it.
module HeightSteps
  CSS = File.expand_path("../../app/assets/tailwind/application.css", __dir__)
  PATTERN = /@custom-variant\s+(\S+)\s+\(@media \(max-height:\s*(\d+)px\)\)/

  # [[name, max-height], ...] in declaration order.
  def self.variants = File.read(CSS).scan(PATTERN)

  # N of each h-under-N, as declared (tallest first).
  def self.steps = variants.map { |_, max_height| max_height.to_i + 1 }

  # The heights a sweep checks: each step's N - 1 and N, with 720 to 1080 in tens.
  def self.sweep = ((720..1080).step(10).to_a + steps.flat_map { |n| [n - 1, n] }).uniq.sort.freeze
end
