module CallerShadesHelper
  # SPEC §8, the call's announcement in the caller's color: the hook and the caller's hex
  # (a validated #RRGGBB) as a custom property. The shades themselves are CSS
  # (application.css, Caller shades), so no markup names a theme or a player color.
  def caller_attributes(color)
    tag.attributes(data: {caller: true}, style: "--caller: #{color}")
  end
end
