# Small readers the model and helper specs share.
module StreamHelpers
  # The data-version number in a broadcast stream.
  def version(stream) = stream.to_html[/data-version="(\d+)"/, 1].to_i

  def micros(time) = (time.to_r * 1_000_000).to_i
end

%i[model helper].each do |type|
  RSpec.configure { |config| config.include StreamHelpers, type: type }
end
