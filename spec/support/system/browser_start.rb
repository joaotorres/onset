# A Chrome that fails to start is cleaned up and started once more (from linkpass b0d9a7d).
# It leans on internals of capybara 3.40 and selenium-webdriver 4.54: check it when either goes up.
# Covered by spec/system/browser_start/.
#
# Capybara's HTTP client keeps the port of the first chromedriver it spoke to,
# even once the browser is quit or when it never started. When a parallel
# process takes that port before the next browser starts, every later example on
# the driver is refused. So a quit and a failed start drop the client, and the
# next browser gets a new one.
#
# Chrome now and then fails to start with eight at once, so a failed start is
# cleaned up and tried once more, with a line saying so. A second failure raises
# the first error. Only the start: once there is a browser, its errors pass
# through untouched.
module CleanBrowserStart
  def browser
    return super if @browser

    begin
      clean_start { super() }
    rescue => error
      warn "Chrome did not start on #{session&.mode.inspect}, trying once more: " \
           "#{error.class}: #{error.message.lines.first&.strip}"
      begin
        clean_start { super() }
      rescue
        raise error
      end
    end
  end

  def quit
    super
  ensure
    options.delete(:http_client)
  end

  # The screenshot Rails takes of a failed example would start Chrome again
  # after a start that failed twice, for a picture of a blank page.
  def save_screenshot(...)
    super if @browser
  end

  private

  def clean_start
    ChromedriverGroup.id = nil
    yield
  rescue
    options.delete(:http_client)
    ChromedriverGroup.kill
    raise
  end
end

Capybara::Selenium::Driver.prepend CleanBrowserStart

# Selenium stops the chromedriver of a failed start, but after a timeout that
# leaves its Chrome running. Selenium starts chromedriver in a process group of
# its own, which Chrome and its helpers stay in, so killing the group ends what
# this start left and nothing else.
module ChromedriverGroup
  class << self
    attr_accessor :id

    def kill
      Process.kill(:KILL, -id) if id
    rescue Errno::ESRCH, Errno::EPERM
      # Nothing left in it (macOS says EPERM when only zombies are).
    end
  end

  def start
    super.tap { ChromedriverGroup.id = @pid }
  end
end

Selenium::WebDriver::ChildProcess.prepend ChromedriverGroup

# How long the start alone waits for Chrome, in seconds. Selenium waits 120 s
# for every answer. Good starts took up to 10 s (December 2026), and
# chromedriver gives up on Chrome itself after 60 s with an error that says why,
# so this only cuts short a chromedriver that hangs too.
NEW_SESSION_WAIT = 65

module NewSessionWait
  private

  def response_for(request)
    return super unless request.method == "POST" && request.path == "/session"

    usual = http.read_timeout
    begin
      http.read_timeout = NEW_SESSION_WAIT
      super
    ensure
      http.read_timeout = usual
    end
  end
end

Selenium::WebDriver::Remote::Http::Default.prepend NewSessionWait
