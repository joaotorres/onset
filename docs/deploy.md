# Deploying

Kamal to the Hostinger VPS that already runs done (done.joaotorr.es) and
linkpass. The app and kamal-proxy share the host. There is no database
accessory: the four SQLite databases live on a Docker volume. Deploys are run
by hand from this Mac. Why this shape: ~/Projects/jt-playbook/DEPLOYMENT.md and
SPEC.md section 13.

## First deploy

1. **Point onset.joaotorr.es at the VPS.** In the Dreamhost panel for
   joaotorr.es add an `A` record `onset` with the IPv4 address that
   done.joaotorr.es resolves to (`dig +short done.joaotorr.es`). No `AAAA`
   record, done has none. Wait until `dig +short onset.joaotorr.es` returns
   the address: kamal-proxy requests the Let's Encrypt certificate during
   setup and fails if DNS does not resolve yet.

2. **Skip provisioning.** Docker and kamal-proxy are already on the host from
   the done deploy. Inbound 80 and 443 are open because done serves on them.
   This app only registers its own host with the proxy, so nothing about the
   other apps changes.

3. **Store the two secrets in the Keychain, once.** `.kamal/secrets`
   reads them at deploy time with `security find-generic-password`, so
   nothing is exported and nothing is written to disk. Each command prompts
   for the value.

   ```
   security add-generic-password -a "$USER" -s onset-registry-pat -w
   security add-generic-password -a "$USER" -s onset-sentry-dsn -w
   ```

   The registry secret is a GitHub personal access token (classic) with the
   `write:packages` scope, the same one done uses. The image goes to GitHub
   Container Registry and the package is private by default. The Sentry DSN
   is the onset project's, from Sentry (Settings > Client Keys).

   `RAILS_MASTER_KEY` needs nothing: `.kamal/secrets` reads
   `config/master.key` directly. The first deploy of a login session may
   raise a Keychain prompt. Choose "Always Allow".

4. **Log in to the registry.**

   ```
   bin/kamal registry login
   ```

5. **Set up.** Builds the image, starts the app and registers the host with
   kamal-proxy, which then obtains the certificate. The container entrypoint
   runs `db:prepare` on boot, which creates and migrates all four SQLite
   databases on the `onset_storage` volume.

   ```
   bin/kamal setup
   ```

## Checking it works

```
curl https://onset.joaotorr.es/up
bin/kamal app exec 'bin/rails runner "puts SolidQueue::Process.count"'
```

The first prints a 200 page. The second prints at least 1: the Solid Queue
supervisor running inside Puma.

Then open https://onset.joaotorr.es/, create a game on one device and join it
from a second, such as a phone. New cards appearing on the first device's
screen when the second claims a Set confirm Action Cable works through the
proxy.

## Mail, before the first deploy with login

The login email (SPEC.md, Accounts) goes out through Mailtrap over SMTP, on
the sending domain every joaotorr.es app shares
(~/Projects/jt-playbook/MAIL.md). `config/deploy.yml` sets `MAIL_FROM`, and
production does not boot without it. There is no DNS work: the domain is
already verified.

1. **Create Onset's own Mailtrap token**, admin on `mail.joaotorr.es` only,
   and add its row to the Credentials table in MAIL.md.

2. **Store the four mail settings in the Keychain, once.** `.kamal/secrets`
   reads them at deploy time, as it reads the other two. A deploy without
   them fails before it builds. Each command prompts for the value.

   ```
   security add-generic-password -a "$USER" -s onset-mailtrap-smtp-host -w
   security add-generic-password -a "$USER" -s onset-mailtrap-smtp-port -w
   security add-generic-password -a "$USER" -s onset-mailtrap-smtp-username -w
   security add-generic-password -a "$USER" -s onset-mailtrap-smtp-password -w
   ```

   The host, port and username are the ones MAIL.md's Delivery table gives.
   The password is the token from step 1.

3. **Check one email, once, after that deploy.** Log in at
   https://onset.joaotorr.es/login with a Gmail address, open the email's
   Show original and check that spf, dkim and dmarc each pass, with
   `d=mail.joaotorr.es`.

## Redeploying

```
bin/kamal deploy
```

No exports: `.kamal/secrets` fetches everything it needs. The old and new
containers overlap briefly during a deploy and share the SQLite files. That
is safe: Rails opens SQLite in WAL mode, and games are short lived anyway.

## Logs

```
bin/kamal logs          # the app, followed
bin/kamal proxy logs    # kamal-proxy, including certificate issuance
bin/kamal console       # a Rails console in the running app
bin/kamal shell         # a shell in the running app, storage/ has the databases
```

## Backups

None. The databases hold live game state only, nothing worth keeping between
games. If that changes, copy `storage/*.sqlite3` off the volume from
`bin/kamal shell` or add a nightly job.

## Not covered here

There is no staging environment and no CI deploy.
