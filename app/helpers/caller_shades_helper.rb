module CallerShadesHelper
  # SPEC §8, the call's announcement in the caller's color: the hook and the caller's hex
  # (a validated #RRGGBB) as a custom property. The shades themselves are CSS
  # (application.css, Caller shades), so no markup names a theme or a player color.
  def caller_attributes(color)
    tag.attributes(data: {caller: true}, style: "--caller: #{color}")
  end

  # The TV screen's shades, as its browsers have no color-mix(): the design system's dark ones (DESIGN, Shared:
  # Tokens, Caller shades), mixed here. The strong one is 70% of the color with white.
  def tv_caller_shades(color)
    rgb = color.scan(/\h\h/).map(&:hex)
    strong = rgb.map { |channel| ((channel * 7 + 255 * 3) / 10.0).round }
    "--tint: rgba(#{rgb.join(", ")}, 0.1); --ring: #{color}; --strong: #{format("#%02X%02X%02X", *strong)}"
  end
end
