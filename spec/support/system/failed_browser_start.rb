# Shared by spec/system/browser_start/: a Chrome that fails to start (CleanBrowserStart in
# spec/support/system/browser_start.rb), forced with spec/support/system/fake_chromedriver.
RSpec.shared_context "failed browser start" do
  let(:pids) { Tempfile.new("fake-chrome-pids") }
  let(:starts) { [] }

  before { driven_by :selenium, using: :headless_chrome }

  after { running_fakes.each { |pid| Process.kill(:KILL, pid) } }

  def fake_chromes = File.readlines(pids.path).map(&:to_i)

  def running_fakes
    fake_chromes.select do |pid|
      Process.kill(0, pid)
    rescue Errno::ESRCH
      false
    end
  end

  # A killed process is still there until the system reaps it, a moment later on
  # a busy machine. One that was not killed runs on and fails this.
  def expect_no_running_fakes
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
    sleep 0.05 while running_fakes.any? && Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
    expect(running_fakes).to be_empty
  end

  # Quits the browser and makes the next starts, up to count, time out on the
  # fake. Those after it are real. Each start's HTTP client goes in starts.
  def fail_starts(count)
    page.driver.quit
    usual_wait = NEW_SESSION_WAIT
    fake = Rails.root.join("spec/support/system/fake_chromedriver").to_s
    allow(Selenium::WebDriver).to receive(:for).and_wrap_original do |original, name, options|
      starts << options[:http_client]
      stub_const("NEW_SESSION_WAIT", (starts.size > count) ? usual_wait : 0.3)
      next original.call(name, options) if starts.size > count

      service = Selenium::WebDriver::Service.chrome(path: fake, env: {"FAKE_CHROME_PIDS" => pids.path})
      original.call(name, options.merge(service: service))
    end
  end
end
