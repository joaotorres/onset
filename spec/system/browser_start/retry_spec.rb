require "rails_helper"

RSpec.describe "Browser start, one failure", type: :system do
  include_context "failed browser start"

  def expect_one_clean_retry
    fail_starts 1
    expect { yield }.to output(/\AChrome did not start on :selenium, trying once more: Net::ReadTimeout.*\n\z/).to_stderr
    visit root_path
    expect(page).to have_current_path(root_path)
    expect(starts.uniq.size).to eq(2)
    expect(fake_chromes.size).to eq(1)
    expect(running_fakes).to be_empty
  end

  # driven_by opens the browser here (ChromeDriverDefaults), so most starts are its own.
  it "cleans up a failed start in driven_by and tries once more, with the browser set up as usual" do
    expect_one_clean_retry { driven_by :selenium, using: :headless_chrome }
    expect(page.evaluate_script("matchMedia('(prefers-color-scheme: light)').matches")).to be(true)
    expect(page.evaluate_script("getComputedStyle(document.documentElement).scrollbarWidth")).to eq("none")
  end

  it "cleans up a failed start of a second session's browser and tries once more" do
    on("failed start") do
      expect_one_clean_retry { visit root_path }
    ensure
      page.driver.quit
    end
  end
end
