module GamesHelper
  # Drawing a QR takes about 15 ms and every waiting player's update shows it twice, so each
  # one is kept in the process's memory, the oldest dropped once they fill it.
  QR_SVGS = ActiveSupport::Cache::MemoryStore.new(size: 4.megabytes)

  def join_qr_svg(game, size_class, **attributes)
    url = join_game_players_url(game.code)
    QR_SVGS.fetch([url, size_class, attributes]) do
      RQRCode::QRCode.new(url).as_svg(
        offset: 0, color: "030712", shape_rendering: "crispEdges",
        module_size: 4, standalone: true, use_path: true,
        viewbox: true, svg_attributes: {class: "block #{size_class}", **attributes}
      )
    end.html_safe
  end

  # "onset.joaotorr.es" or "localhost:3000": the room code does the rest.
  def join_host
    uri = URI(root_url)
    (uri.port == uri.default_port) ? uri.host : "#{uri.host}:#{uri.port}"
  end
end
