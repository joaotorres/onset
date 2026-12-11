require "cgi"
require_relative "matrix"

module Screens
  # The contact sheet bin/screens writes beside its PNGs (ticket 204): one self-contained page, a row
  # per state and a column per viewport, each cell a scaled shot linking to its full-size PNG.
  module ContactSheet
    CELL_WIDTH = 240

    STYLE = <<~CSS.freeze
      body { margin: 0; font: 13px/1.4 system-ui, sans-serif; background: #111827; color: #e5e7eb; }
      h1 { font-size: 18px; margin: 16px; }
      table { border-collapse: collapse; }
      th, td { padding: 8px; vertical-align: top; text-align: left; border: 1px solid #374151; }
      thead th { position: sticky; top: 0; background: #1f2937; z-index: 1; white-space: nowrap; }
      tbody th { position: sticky; left: 0; background: #1f2937; width: 160px; min-width: 160px; }
      td { width: #{CELL_WIDTH}px; min-width: #{CELL_WIDTH}px; }
      td img { display: block; width: #{CELL_WIDTH}px; height: auto; background: #000; }
      td span { display: block; margin-top: 4px; color: #9ca3af; }
    CSS

    def self.html(shots)
      viewports = shots.map(&:viewport).uniq
      rows = shots.group_by(&:row)
      <<~HTML
        <!DOCTYPE html>
        <html lang="en">
        <head>
        <meta charset="utf-8">
        <title>Onset screens</title>
        <style>
        #{STYLE}</style>
        </head>
        <body>
        <h1>Onset screens: #{rows.size} states, #{viewports.size} viewports, #{shots.size} shots</h1>
        <table>
        <thead><tr><th>State</th>#{viewports.map { |v| "<th>#{h(v.name)} #{v.size}</th>" }.join}</tr></thead>
        <tbody>
        #{rows.map { |row, row_shots| row_html(row, row_shots, viewports) }.join("\n")}
        </tbody>
        </table>
        </body>
        </html>
      HTML
    end

    def self.row_html(row, shots, viewports)
      by_viewport = shots.to_h { |shot| [shot.viewport, shot] }
      cells = viewports.map do |viewport|
        shot = by_viewport[viewport]
        next "<td></td>" unless shot

        %(<td><a href="#{h(shot.file)}"><img src="#{h(shot.file)}" alt="#{h(shot.label)}" loading="lazy"></a><span>#{h(shot.label)}</span></td>)
      end
      "<tr><th>#{h(row.screen)}: #{h(row.state)}</th>#{cells.join}</tr>"
    end

    def self.h(text) = CGI.escapeHTML(text.to_s)
  end
end
