# Where a login goes back to (SPEC, Accounts, Screens, The return address): a path on Onset, handed to
# /login as ?return_to= and stored with the code. Anything else, another host, `//host`, a full URL, a
# backslash a browser would read as a slash, is ignored, and the return address is then `/`.
module ReturnAddress
  HOME = "/".freeze
  MAX_LENGTH = 2000
  # One leading slash, then no second slash or backslash; no backslash, whitespace or control character after.
  PATH = %r{\A/(?![/\\])[^\\\s[:cntrl:]]*\z}

  def self.safe(value)
    path = value.to_s
    (path.length <= MAX_LENGTH && path.match?(PATH)) ? path : HOME
  end
end
