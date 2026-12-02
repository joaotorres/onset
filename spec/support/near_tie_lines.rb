# The logged near_tie lines while the block runs.
module NearTieLines
  def near_tie_lines
    lines = []
    allow(Rails.logger).to receive(:info) { |msg = nil, &blk| lines << (msg || blk&.call).to_s }
    yield
    lines.grep(/near_tie/)
  end
end

%i[model request].each do |type|
  RSpec.configure { |config| config.include NearTieLines, type: type }
end
