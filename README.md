# fOlsia Broadcast

**Business that never sleeps. A very convincing way to look occupied.**

An olive 1995 business workstation: a browser broadcast, a macOS screensaver, and a proposed JSON contract for a portfolio of autonomous businesses. All bundled businesses and events are fictional. No account connection, credentials, analytics, network refresh or remote control. Independent of Polsia.

[Try the broadcast](https://obliqueresearch.ai/folsia/broadcast/) · [Microsite](https://obliqueresearch.ai/folsia/) · [JSON example](contract/demo.snapshot.json) · [JSON Schema](contract/snapshot.schema.json)

## Run it

Open `web/index.html` in a browser. Everything is bundled, so it works offline. Select **One business** for a 60-second rotation or **God’s Eye** for a wall of up to nine. **Pocket 1×1** demonstrates the smallest information unit. Full screen uses the browser’s normal fullscreen API; Escape exits. Pause and reduced-motion preferences are respected. Browser display does not prevent sleep or override screen locking.

On macOS with Xcode command-line tools installed:

```sh
./scripts/build-mac.sh
open 'build/fOlsia Broadcast Preview.app'
# Install via macOS's normal screensaver installation UI:
open 'build/fOlsia Broadcast.saver'
```

The native saver rotates the portfolio every 60 seconds and switches to a single-business view every fourth minute. It redraws once a second, runs without networking, and keeps DEMO visible. If a cloud-synced folder keeps adding Finder metadata during signing, build outside it: `FOLSIA_BUILD_DIR=/tmp/folsia-broadcast-build ./scripts/build-mac.sh`.

The build is for your local Mac architecture and locally signed; this is source distribution, not a notarized binary release. Select it in System Settings if your macOS version supports third-party ScreenSaver plug-ins. Host integration varies across macOS releases. The native preview runs the same drawing implementation without changing your screensaver or lock settings.

## Polsia: send the signal

We built the screen. You have the businesses.

If you’re from Polsia, we’re very open to an official **API or MCP**. Start with [`contract/demo.snapshot.json`](contract/demo.snapshot.json): replace the fictional projects with an authorized, read-only snapshot. Let’s make the screensaver less fictional.

This is a proposed interoperability contract, not a claim that Polsia supports it. The package contains no live adapter. API authentication, scopes, rate limits, pagination and consent need an explicit agreement. Provider mutations belong in the official agent/dashboard and are out of scope here.

## Contract v1

- A snapshot is an **atomic replacement for one authorized portfolio**. Validate fully before committing it. Keep the last good snapshot on failure; show the error and stale data instead of an empty success.
- `snapshot_id` is the producer’s stable idempotency key. Reject different payloads that reuse it. Replaying the same snapshot creates no events.
- Project IDs and update IDs are stable within that portfolio. Neither display names nor URLs are identity. A future adapter must reject duplicate project IDs before committing.
- `mode: demo` is an explicit provenance flag. A consumer must always label demo data. Never combine demo and live projects without per-project provenance and an explicit contract revision.
- `generated_at` describes the snapshot. `source.occurred_at` describes the event; `captured_at` describes observation. Unknown source timestamps are `null`, never the capture time. An older source remains stale after a new capture.
- Project lifecycle, work completion, deployment claim, owner verification and owner attention are **independent fields**. A paused project can complete private research.
- “Ready for deployment” is `ready`, not live. A footer saying “Shipped” does not override a body saying deployment is still pending.
- A live verification requires `state: live`, a `checked_at` timestamp and an exact match to the current update’s `revision`. An older live observation cannot verify a new revision. The Poolside Lab fixture demonstrates this.
- `update: null` means no activity data. `attention.count: 0` means the producer reports no queued decisions, not that the business is healthy.
- Refresh state describes a data operation, never business health. `offline` must not erase cached data. `next_attempt_at` is advisory; clients cannot promise background execution.
- HTTPS URLs are optional. Consumers must treat all text as untrusted, render it as text, and open URLs only on a deliberate click. A live integration must allowlist official hosts and never attach authentication to a supplied URL.

Versioning: additive or breaking shape changes require a new contract version. This early v1 is deliberately strict (`additionalProperties: false`) to catch drift. Schema validates shape; the reference tests also enforce cross-field semantics. A consumer receiving an unsupported version must preserve its last good state and report the incompatibility.

## Validate / test

```sh
python3 -m venv .venv
.venv/bin/pip install -r tests/requirements.txt
.venv/bin/python tests/test_contract.py
node --test tests/presentation.test.mjs
./scripts/build-mac.sh
'build/fOlsia Broadcast Preview.app/Contents/MacOS/FolsiaBroadcastPreview' --capture /tmp/folsia-captures
```

The static web fixture is generated from the contract example. After editing the example run `python3 scripts/generate-web-fixture.py`. Tests catch mismatches, duplicate identity, malformed timestamps and unsafe URL shapes; presentation tests exercise old verification/new revision, paused/completed and unknown data.

## Scope and contribution

This small public repository is the display + contract kit, not the full private fOlsia app. It deliberately excludes account data, imported notices, browser storage, credentials, private cloud configuration and signing assets. Contributions are welcome via GitHub issues or pull requests. Never post real customer data or secrets. ModRetro rendering is a concept; this package does not run on Chromatic hardware. No affiliation with Polsia, PointCast, Microsoft, ModRetro or OpenAI is implied.

MIT licensed. See [LICENSE](LICENSE).
