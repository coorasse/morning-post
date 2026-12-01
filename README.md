# Morning Post

[![CI](https://github.com/coorasse/morning-post/actions/workflows/ci.yml/badge.svg)](https://github.com/coorasse/morning-post/actions/workflows/ci.yml)

Email subscriptions for your static blog.

Readers leave their email address on your blog. Every morning Morning Post checks your RSS or Atom feed and sends them
one email with the posts published since the last delivery. If there is nothing new, nobody gets an email.

No ads, no tracking, no newsletter platform. It is a small Rails app with a SQLite database that you host yourself.

## Why

Static blogs are great until a reader asks "can I get new posts by email?". The usual answers are a newsletter
platform, which wants to own your subscribers and adds tracking pixels to your emails, or telling people to use an RSS
reader, which most of them will not do.

Morning Post is the small piece in between. Your blog stays static, your feed stays the source of truth, and your
subscribers list stays on your server.

Each instance serves a single blog: you deploy your own copy.

## How it works

1. A plain HTML form on your blog posts the email address to `/subscriptions`.
   A honeypot field, rate limiting and, if you want, [Cloudflare Turnstile](#protect-the-form-with-turnstile) keep
   bots away.
2. The reader gets an email with a link to confirm the address (double opt-in). The link is valid for two days.
   The same address gets at most one confirmation email per day.
3. A recurring job fetches your feed every morning and stores the new posts.
4. Confirmed subscribers get one email with the title, a short summary and the link of each new post.
   With a single new post, its title is the subject of the email.
5. Every email has an unsubscribe link and supports one-click unsubscribe (RFC 8058).
   Unsubscribing deletes the email address from the database.

On the very first run the posts already in the feed are only recorded, so nobody receives your whole archive.

Addresses that are not confirmed within 30 days are deleted.

## Add the form to your blog

```html
<form action="https://morning-post.example.com/subscriptions" method="post">
  <label for="subscribe-email">Receive new posts by email</label>
  <input type="email" id="subscribe-email" name="email" placeholder="Your email address" required>
  <input type="text" name="website" tabindex="-1" autocomplete="off" aria-hidden="true" style="display:none">
  <button type="submit">Subscribe</button>
</form>
```

The `website` field is the honeypot: people don't see it, bots fill it in and get ignored. Keep it in the form.

You can also link directly to `https://morning-post.example.com`, which shows the same form.

### Protect the form with Turnstile

Anyone can type any address in the form, so without protection bots can use it to send confirmation emails to
strangers. [Cloudflare Turnstile](https://www.cloudflare.com/application-services/products/turnstile/) is a free
check that stops most of them.

1. Create a Turnstile widget in the Cloudflare dashboard. Add the hostname of your blog and the hostname of Morning
   Post to it.
2. Set `TURNSTILE_SITE_KEY` and `TURNSTILE_SECRET_KEY` on Morning Post.
3. Add the script and the widget to the form on your blog:

```html
<script src="https://challenges.cloudflare.com/turnstile/v0/api.js" async defer></script>

<form action="https://morning-post.example.com/subscriptions" method="post">
  <!-- the same fields as above -->
  <div class="cf-turnstile" data-sitekey="your-site-key"></div>
  <button type="submit">Subscribe</button>
</form>
```

Once the secret key is set, subscriptions without a valid Turnstile answer are rejected.

## Configuration

Everything is configured with environment variables:

| Variable              | Description                                        | Example                          |
|-----------------------|----------------------------------------------------|----------------------------------|
| `FEED_URL`            | Your blog's RSS or Atom feed                       | `https://example.com/feed.xml`   |
| `SITE_NAME`           | Your blog's name, used in pages and emails         | `My Blog`                        |
| `SITE_URL`            | Your blog's URL                                    | `https://example.com`            |
| `APP_HOST`            | The host where Morning Post runs, others are blocked | `morning-post.example.com`     |
| `MAIL_FROM`           | Sender address                                     | `My Blog <blog@example.com>`     |
| `SMTP_ADDRESS`        | SMTP server                                        | `smtp.resend.com`                |
| `SMTP_PORT`           | SMTP port, defaults to 587                         | `587`                            |
| `SMTP_USERNAME`       | SMTP username                                      |                                  |
| `SMTP_PASSWORD`       | SMTP password                                      |                                  |
| `DELIVERY_SCHEDULE`   | When to check the feed, defaults to 7am in Zurich  | `every day at 7am Europe/Zurich` |
| `SECRET_KEY_BASE`     | Rails secret, generate one with `bin/rails secret` |                                  |
| `SOLID_QUEUE_IN_PUMA` | Run the background jobs inside the web process     | `true`                           |
| `TURNSTILE_SITE_KEY`  | Cloudflare Turnstile site key, optional            |                                  |
| `TURNSTILE_SECRET_KEY`| Cloudflare Turnstile secret key, optional          |                                  |

Any SMTP provider works (Resend, Postmark, Amazon SES, Mailgun, ...). Make sure SPF, DKIM and DMARC are set up for the
domain of `MAIL_FROM`, otherwise your emails will end up in spam.

`DELIVERY_SCHEDULE` uses the [Solid Queue recurring tasks](https://github.com/rails/solid_queue#recurring-tasks)
syntax.

## Deploy

Morning Post ships with a `Dockerfile`, so it runs anywhere a container runs. Two things to keep in mind:

* It uses SQLite, so the `/rails/storage` directory must be persisted.
* It expects to sit behind a proxy that handles HTTPS.

### Dokku

```sh
dokku apps:create morning-post
dokku storage:ensure-directory morning-post --chown false
chown 1000:1000 /var/lib/dokku/data/storage/morning-post
dokku storage:mount morning-post /var/lib/dokku/data/storage/morning-post:/rails/storage
dokku domains:set morning-post morning-post.example.com
dokku config:set morning-post FEED_URL=... SITE_NAME=... SITE_URL=... APP_HOST=... MAIL_FROM=... \
  SMTP_ADDRESS=... SMTP_USERNAME=... SMTP_PASSWORD=... SECRET_KEY_BASE=... SOLID_QUEUE_IN_PUMA=true
git remote add dokku dokku@your-server:morning-post
git push dokku main
dokku letsencrypt:enable morning-post
```

### Plain Docker

```sh
docker build -t morning-post .
docker run -d -p 8080:80 -v morning-post-storage:/rails/storage --env-file .env morning-post
```

Put the variables from the table above in the `.env` file and point your proxy to port 8080.

## Development

You need the Ruby version written in `.ruby-version`.

```sh
bin/setup
```

Open http://morning-post.localhost:3000. Emails are captured by [letter_thief](https://github.com/coorasse/letter_thief)
and can be seen at http://morning-post.localhost:3000/letter_thief.

The recurring job only runs in production. To trigger a delivery by hand:

```sh
FEED_URL=https://example.com/feed.xml bin/rails runner "MorningDeliveryJob.perform_now"
```

Run the tests and linters with `bin/check`.

## Contributing

Bug reports and pull requests are welcome. Please keep it small: Morning Post does one thing and should stay easy to
read in one sitting.

## License

[MIT](LICENSE)
