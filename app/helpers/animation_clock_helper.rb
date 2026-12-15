module AnimationClockHelper
  # SPEC §10, Animations keep their clock: a one-shot animation in a broadcast region restarts
  # whenever the region is redrawn, so the markup starts it from the server's stamp: the inline
  # style a negative delay of the seconds since started_at. Nil for a nil stamp (the element then
  # animates from its render); a stamp in the future counts as now.
  def animation_clock_style(started_at)
    return unless started_at

    seconds = [Time.current - started_at, 0].max
    format("animation-delay: %s%.3fs", seconds.zero? ? "" : "-", seconds)
  end
end
