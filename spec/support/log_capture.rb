# What the Rails logger writes during a block, at a level and above: the text a log file at that level
# would hold. Debug by default, the most a log can keep; `:info` is production's level.
module LogCapture
  def capture_log(level: :debug)
    log = StringIO.new
    sink = ActiveSupport::Logger.new(log, level: level)
    Rails.logger.broadcast_to(sink)
    yield
    log.string
  ensure
    Rails.logger.stop_broadcasting_to(sink)
  end
end

RSpec.configure { |config| config.include LogCapture, type: :request }
