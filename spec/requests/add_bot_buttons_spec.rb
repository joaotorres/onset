require "rails_helper"

# SPEC.md, AI opponent > Adding a bot. The add-bot buttons render from one partial on the big screen
# and the host's player screen; this pins their markup so the two places cannot drift.
RSpec.describe "The add-bot buttons on both screens" do
  let!(:game) { host_room }

  def buttons(path)
    get path
    Nokogiri::HTML(response.body).css("[role=group][aria-label='Add a bot'] button").map do |b|
      {
        id: b["id"], label: b["aria-label"], describedby: b["aria-describedby"], disabled: b["disabled"],
        action: b["data-action"], level: b["data-add-bot-level-param"],
        form_class: b.parent["class"], classes: b["class"].split.sort
      }
    end
  end

  def join_host
    post game_players_path(game.code), params: {player: {name: "Alice", color: presets.first}}
  end

  let(:box_big) { %w[flex h-14 w-full items-center justify-center gap-1.5 rounded-[14px] border text-[22px]] }
  let(:box_player) { %w[flex h-8 items-center justify-center gap-1 rounded-lg border px-2.5 text-[13px] landscape:max-lg:px-1.5 lg:h-9 lg:gap-[5px] lg:rounded-[10px] lg:px-3 lg:text-[15px]] }
  let(:base) { %w[font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-500] }
  let(:on) { %w[cursor-pointer border-gray-700 bg-gray-800 text-gray-50 light:border-gray-300 light:bg-gray-100 light:text-gray-900 pressed:border-gray-500 pressed:bg-gray-600 light:pressed:border-gray-400 light:pressed:bg-gray-300] }
  let(:off) { %w[cursor-not-allowed border-gray-800 bg-gray-800 text-gray-500 light:border-gray-200 light:bg-gray-200 light:text-gray-600] }

  def expected(box, look, full, form_class)
    %w[easy medium hard].map do |level|
      {
        id: "add_bot_#{level}", label: "Add #{level.capitalize} bot",
        describedby: (full ? "add_bot_full" : nil), disabled: (full ? "disabled" : nil),
        action: "click->add-bot#track", level: level, form_class: form_class,
        classes: (box + base + look).sort
      }
    end
  end

  [["big screen", :game_path], ["host's player screen", :game_controller_path]].each do |name, route|
    [false, true].each do |full|
      it "renders the three #{full ? "disabled" : "enabled"} buttons on the #{name}" do
        join_host
        7.times { game.add_bot!("easy") } if full
        box, form_class = (route == :game_path) ? [box_big, "min-w-0 flex-1"] : [box_player, "flex-none"]
        expect(buttons(send(route, game.code))).to eq(expected(box, full ? off : on, full, form_class))
      end
    end
  end
end
