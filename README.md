# Tickets AI

A logbook for home fixes. Python standard library only, no packages to install.

## Run it

    python3 app.py

In PyCharm, pick **Ticket Notebook** next to the Run button. It comes from the
`.run` folder, so it survives every pull. If PyCharm asks for an interpreter,
choose any Python 3 once (no packages needed).

Then open `http://<this-machine-ip>:8080` from any device on your home network.

On the iPhone: open that address in Safari, tap Share, then **Add to Home Screen**.
It opens without the Safari bars and uses its own icon.

## Docker (VM debian13)

    docker compose up -d --build

Always on, port **8092** (8080 is BoilerMind): `http://<VM-IP>:8092`.
Same folder, same `tickets.db`, `secret.key` and `ai.env`. The in-app **Update** button
still works (it pulls into the mounted folder and restarts). Logs: `docker compose logs -f`.
If the Dockerfile itself changes, rebuild with `docker compose up -d --build`.

## Desktop icon (Linux)

    bash desktop.sh

Creates a **Tickets AI** icon. Clicking it starts the app if needed and opens it.
To stop it: `bash desktop.sh stop`. After a `git pull`, stop it and click the icon again.

## Using it

- **Board** (the first chip, shown on start) has one card per section with a status light:
  red if any ticket is open, yellow if any is partly fixed, grey if only paused ones are left, green otherwise. Problems come first.
  Tap a card to see that section's tickets.
- Each card shows its serial number, section, opening date, title and the first
  line of the problem. The serial is given on saving and never changes, so
  numbers have gaps once you delete a ticket.
- Search also matches a serial, so `#007` finds that ticket.
- The three counts at the top filter by status. Tap one, tap again to clear.
- Each ticket has an **urgency** (low, normal, high) and an optional **finish by** date.
  High comes first in its group; a red tag shows when a ticket is overdue.
- Tap a ticket to read it. Change status straight from that screen.
- **+** opens a chat with the AI. Describe the problem; it may ask a question or two, then offers
  **Create ticket**, which opens the ticket for review before saving. **Fill in by hand** skips the AI.
- Inside a ticket, **Chat** continues the conversation, saved with the ticket. Ask what to try next,
  or tell it what changed; it offers **Review and apply** with the changes listed.
  Urgency, date and the secret note are never sent to the AI or changed by it.
- **Copy for chat** puts the ticket back in template form, ready to paste into a chat.
- **paste** takes an error, a log or part of a chat. The AI writes the ticket and
  opens it for review before saving. A filled template is read directly, no AI needed.
- Wrap paths and commands in `backticks` to have them shown as code.

## Secret notes

- Every ticket has a **Secret note** field for passwords, keys and IPs. The list only
  shows a lock; tap **show** inside the ticket to read it. It is never part of
  **Copy for chat** and never sent to the AI.
- **vault** (top right) holds secret notes that belong to no ticket, sorted into
  notebooks. Tap **+ Notebook** to add one; old notes land in **General**.
- Both are stored encrypted in `tickets.db`. The key is made on first run in
  `secret.key` next to `app.py`; git ignores it.
- **Back up `secret.key` together with `tickets.db`.** Without the key the secret notes
  cannot be read. Anyone who can open the app can read them, so keep the app on your
  home network.

## AI writer (OmniRoute)

Copy `.env.example` to `ai.env` next to `app.py` and fill in your OmniRoute address,
API key and combo. `ai.env` is ignored by git, so the key stays off GitHub.
Restart the app; its start message says `AI writer: on`.

## Updates

The bar at the bottom shows the app version. The app checks GitHub on start and every
6 hours, and says when a newer version is out. Tap **Update**: it pulls the new code,
restarts itself and reloads the page. Your tickets and keys are not touched.
It needs `git`, a copy made with `git clone`, and no local code changes.
To release a new version, raise the number in `VERSION`.

## Data

Everything lives in `tickets.db` next to `app.py`. Back that file up, and `secret.key` with it.
Copy it elsewhere to move the app.

## Keep it at home

There is no login. Use it on your home network only, never expose the port to
the internet, and do not store passwords or keys in tickets.

## Start at boot (Debian or Ubuntu, files in /opt/ticket-notebook)

    cp ticket-notebook.service /etc/systemd/system/
    systemctl daemon-reload && systemctl enable --now ticket-notebook

Change the port with `TN_PORT`, the database path with `TN_DB`.
