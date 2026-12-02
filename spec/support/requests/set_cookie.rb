# Reads the Set-Cookie lines of the last response (SPEC §5, POST
# /display_preferences, and §10 Themes and Palette, "Stored per browser").
module SetCookie
  def set_cookie_lines = Array(response.headers["Set-Cookie"]).flat_map { |h| h.split("\n") }

  def cookie_line(name) = set_cookie_lines.find { |l| l.start_with?("#{name}=") }

  def expect_year_long_cookie(name, value)
    line = cookie_line(name)
    expect(line).to be_present, "no Set-Cookie for #{name}"
    parts = line.split(/;\s*/)
    expect(parts.first).to eq("#{name}=#{value}")
    attrs = parts.drop(1).map(&:downcase)
    expect(attrs).to include("path=/", "samesite=lax")
    expect(attrs).not_to include("httponly")
    expires = parts.find { |p| p.downcase.start_with?("expires=") }
    expect(Time.httpdate(expires.split("=", 2).last)).to be_within(1.minute).of(1.year.from_now)
  end
end

RSpec.configure { |config| config.include SetCookie, type: :request }
