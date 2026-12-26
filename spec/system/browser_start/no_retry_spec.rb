require "rails_helper"

RSpec.describe "Browser start, two failures or a running browser", type: :system do
  include_context "failed browser start"

  it "raises the first error when both starts fail, and starts cleanly after that" do
    fail_starts 2
    expect { expect { visit root_path }.to raise_error { |error| @raised = error } }
      .to output(/\AChrome did not start.*\n\z/).to_stderr
    expect(@raised).to be_a(Net::ReadTimeout)
    expect(@raised.cause).not_to be_a(Net::ReadTimeout) # the second error has the first as its cause
    expect(fake_chromes.size).to eq(2)
    expect(running_fakes).to be_empty

    # What Rails does after a failed example: it must not start a browser.
    page.driver.save_screenshot("never-taken.png")
    expect(starts.size).to eq(2)

    expect { visit root_path }.not_to output.to_stderr
    expect(page).to have_current_path(root_path)
    expect(starts.uniq.size).to eq(3)
  end

  it "does not retry a timeout once the browser runs" do
    visit root_path
    browser = page.driver.browser
    connection = browser.send(:bridge).http.send(:http)
    usual = connection.read_timeout
    expect(usual).to be > NEW_SESSION_WAIT # the start's shorter wait ended with the start
    connection.read_timeout = 0.3
    allow(Selenium::WebDriver).to receive(:for).and_call_original

    expect {
      expect { page.execute_script("const end = Date.now() + 1000; while (Date.now() < end);") }
        .to raise_error(Net::ReadTimeout)
    }.not_to output.to_stderr
    expect(page.driver.browser).to be(browser)
    expect(Selenium::WebDriver).not_to have_received(:for)
  ensure
    connection.read_timeout = usual if connection
  end
end
