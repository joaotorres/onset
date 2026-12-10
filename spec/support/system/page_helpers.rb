# Page checks several system specs share.
module SystemPageHelpers
  def focused_id = page.evaluate_script("document.activeElement.id")

  # Marks the status area, clears the claim flash and waits for the redraw to replace the marked node.
  def redraw!(room = game)
    page.execute_script("document.getElementById('controller_status').dataset.beforeRedraw = 'yes'")
    room.update!(flash_claim_id: nil)
    expect(page).to have_no_css("#controller_status[data-before-redraw]")
  end
end

RSpec.configure { |config| config.include SystemPageHelpers, type: :system }
