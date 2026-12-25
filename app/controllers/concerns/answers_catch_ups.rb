# A game screen's own address, asked for Turbo Streams, answers its regions in place of the page (SPEC §7, A screen
# that missed a broadcast catches up).
module AnswersCatchUps
  private

  # Only when streams are all the request takes: a form's request takes them first and the page after, and Turbo keeps
  # that Accept through the redirect to the player screen, which must answer the page.
  def catch_up? = request.accepts == [Mime[:turbo_stream]]

  # `regions` are the hook roots as the broadcasts name them: {id => {partial:, locals:}}.
  def answer_catch_up(regions)
    response.headers["Cache-Control"] = "no-store"
    response.headers["Vary"] = "Accept"
    render turbo_stream: regions.map { |id, options| turbo_stream.replace(id, **options) }
  end
end
