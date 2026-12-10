# Chat Bubble E2E Tests

End-to-end tests for the chat bubble widget using [Playwright](https://playwright.dev/), verifying it works with **Open WebUI**.

Tests use [llmock](https://github.com/modAI-systems/llmock) as a mock LLM (echoes input back), making tests fast and deterministic.

## Project Structure

```
e2e/
├── .gitignore                         # Ignores test artifacts (playwright-report, test-results)
├── docker-compose.yml                # Services (mock-llm, backend, chat-bubble-dev)
├── Dockerfile.chat-bubble            # Builds & serves the widget for testing
├── entrypoint.sh                     # Generates test.html and starts http-server
├── package-lock.json                 # Locked test dependency versions
├── prepare-db-for-test.sh            # DB seed script (runs inside backend container)
├── playwright.openwebui.config.ts    # Playwright config for Open WebUI
├── package.json                      # Test scripts and dependencies
├── tests/
│   └── chat-bubble-open.spec.ts      # Test specs
├── utils/
│   └── setup.ts                      # Test setup (DB preparation via docker exec)
└── openwebui/
    └── docker-compose.override.yml   # Open WebUI image & env overrides
```

## Quick Start

Requires Docker. From the `e2e/` directory:

```bash
npm install
npx playwright install   # once, installs the browsers
npm run test:openwebui
```

`npm run test:openwebui` starts the Docker services (via Playwright `webServer`), runs the tests in Chromium and Firefox, then stops the services and removes their volumes.

## Commands

| Command                         | Purpose                                              |
| ------------------------------- | ---------------------------------------------------- |
| `npm run test:openwebui`        | Run all tests                                        |
| `npm run test:openwebui:ui`     | Playwright UI mode, to pick and rerun tests          |
| `npm run test:openwebui:headed` | Show the browser                                     |
| `npm run test:openwebui:debug`  | Step through the tests with the Playwright Inspector |
| `npm run docker:openwebui:up`   | Start the services without running tests            |
| `npm run docker:openwebui:logs` | Show the logs of the services                        |
| `npm run docker:openwebui:down` | Stop the services and remove the volumes             |

Pass Playwright options after `--`. They work with every `test:openwebui` command.

```bash
npm run test:openwebui -- -g "Title is generated"                # tests whose name matches
npm run test:openwebui -- tests/chat-bubble-open.spec.ts:42      # the test starting at line 42
npm run test:openwebui -- --project=chromium-openwebui           # Chromium only
```

The test runs always start their own services. Stop services started with `docker:openwebui:up` before running tests, otherwise Playwright fails because port 5174 is in use.

## Debugging a Test

Run a single test in one browser with the Playwright Inspector:

```bash
npm run test:openwebui:debug -- --project=chromium-openwebui -g "Title is generated"
```

The browser opens paused at the start of the test. You can step through it, see which elements a locator matches and resume. The test timeout is disabled while debugging.

Alternatives:

- **UI mode** (`npm run test:openwebui:ui`): pick a test from the list, view each step with its DOM snapshot and rerun it after changes.
- **Breakpoint in the test:** add `await page.pause()` and run the test with `test:openwebui:headed`.
- **VS Code:** with the Playwright extension (see `chat-bubble.code-workspace`), select the `playwright.openwebui.config.ts` config and set `E2E_CONTAINER_NAME=openwebui-backend-e2e` in its environment. The npm scripts set this variable.

### Failed Tests

Failed tests keep a screenshot, a video and a trace in `openwebui/test-results/`. The HTML report is written to `openwebui/playwright-report/`.

```bash
npx playwright show-trace openwebui/test-results/<test>/trace.zip
npx playwright show-report openwebui/playwright-report
```

## Test Specific Versions

By default the widget is built from the local source and Open WebUI uses the `:main` image. Two environment variables select other versions:

| Variable         | Effect                                                                                |
| ---------------- | ------------------------------------------------------------------------------------- |
| `BACKEND_IMAGE`  | Open WebUI image to test against                                                      |
| `WIDGET_VERSION` | Published `@headwai/chat-bubble` version from npm to test instead of the local source |

```bash
BACKEND_IMAGE=ghcr.io/open-webui/open-webui:v0.12.3 npm run test:openwebui
WIDGET_VERSION=9.0.0 BACKEND_IMAGE=ghcr.io/open-webui/open-webui:v0.12.4 npm run test:openwebui
```

The tested widget version is logged by the `chat-bubble-dev` container (`Serving chat bubble widget …`). Each run starts with an empty backend volume, so switching Open WebUI versions works without manual cleanup. Docker uses a locally cached image for a tag, so `docker pull` floating tags like `:main` before testing them.

## Docker Architecture

The base `docker-compose.yml` defines three services:

| Service           | Description                                                                | Port |
| ----------------- | -------------------------------------------------------------------------- | ---- |
| `mock-llm`        | [llmock](https://github.com/modAI-systems/llmock) — OpenAI-compatible mock | 8086 |
| `backend`         | Open WebUI                                                                 | 8085 |
| `chat-bubble-dev` | Built widget served via http-server                                        | 5174 |

`openwebui/docker-compose.override.yml` sets the Open WebUI image and the API key the widget uses.

## CI

The [Compatibility Matrix workflow](../.github/workflows/compatibility.yml) runs the tests against the last three Open WebUI releases, each release in its own job.

- **Pull requests** to `main` that touch `src/`, `e2e/`, `package.json` or `vite.config.js` test the local source and report the results in the run summary. The check fails if the newest Open WebUI release fails.
- **After each release, or when started manually** (`workflow_dispatch`), it tests the published version and opens a pull request that adds the passing combinations to the [compatibility matrix](../README.dev.md#compatibility-matrix).

## Troubleshooting

```bash
# Check service health
curl http://localhost:5174/test.html
curl http://localhost:8085/health

# View Docker logs
npm run docker:openwebui:logs

# Restart from scratch
npm run docker:openwebui:down
npm run docker:openwebui:up
```
