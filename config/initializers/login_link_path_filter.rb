# Parameter filtering hides the login link's token in the params line, never in
# the request path. Every Rails line that prints a path ("Started GET ...")
# reads request.filtered_path, so the token is replaced there too (SPEC Shared:
# 17. Telemetry, Privacy). Routing squeezes repeated slashes, so //login/link/TOKEN
# and /login/link//TOKEN open the link too: each slash may repeat.
module LoginLinkPathFilter
  TOKEN_PATH = %r{\A/+login/+link/+[^/?]+}

  def filtered_path
    @login_link_filtered_path ||= super.sub(TOKEN_PATH, "/login/link/[FILTERED]")
  end
end

ActiveSupport.on_load(:action_dispatch_request) { prepend LoginLinkPathFilter }
