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

  # The N of one declared variant, by name ("h-under-900" => 900). KeyError when
  # the stylesheet declares none of that name, so a renamed or dropped step fails
  # loudly instead of checking a stale threshold.
  def self.step(name)
    _, max_height = variants.find { |variant, _| variant == name }
    raise KeyError, "no #{name} variant in #{CSS}" unless max_height
    max_height.to_i + 1
  end

  # The heights a sweep checks: each step's N - 1 and N, with 720 to 1080 in tens.
  def self.sweep = ((720..1080).step(10).to_a + steps.flat_map { |n| [n - 1, n] }).uniq.sort.freeze
end
