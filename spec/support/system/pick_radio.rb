# Picks a radio by clicking the label around it, as a person does. `choose ..., allow_label_click: true`
# ends at the same click, but tries the visually hidden radio first: Chrome waits 1 s before refusing that.
module PickRadio
  def pick_radio(name)
    find(:radio_button, name, visible: :all).find(:xpath, "ancestor::label").click
  end
end

RSpec.configure { |config| config.include PickRadio, type: :system }
