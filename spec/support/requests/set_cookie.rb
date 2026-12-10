# Reads the Set-Cookie lines of the last response (SPEC §5, POST
# /display_preferences, and §10 Themes and Palette, "Stored per browser").
module SetCookie
  def set_cookie_lines = Array(response.headers["Set-Cookie"]).flat_map { |h| h.split("\n") }

  def cookie_line(name) = set_cookie_lines.find { |l| l.start_with?("#{name}=") }

  # The parts after name=value, downcased.
  def cookie_attrs(name) = cookie_line(name).split(/;\s*/).drop(1).map(&:downcase)

  def cookie_expiry(name)
    expires = cookie_attrs(name).find { |part| part.start_with?("expires=") }
    Time.httpdate(expires.split("=", 2).last)
  end

  def expect_year_long_cookie(name, value)
    line = cookie_line(name)
    expect(line).to be_present, "no Set-Cookie for #{name}"
    expect(line.split(/;\s*/).first).to eq("#{name}=#{value}")
    expect(cookie_attrs(name)).to include("path=/", "samesite=lax")
    expect(cookie_attrs(name)).not_to include("httponly")
    expect(cookie_expiry(name)).to be_within(1.minute).of(1.year.from_now)
  end
end

RSpec.configure { |config| config.include SetCookie, type: :request }
