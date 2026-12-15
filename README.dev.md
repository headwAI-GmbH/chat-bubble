# Development

The HeadwAI Chat Bubble is a [Svelte](https://svelte.dev) widget around the [deep-chat](https://deepchat.dev) component. To add it to a website, see [README.md](README.md).

## Setup

Requires Node.js 18 or 20+ (CI uses 22) and an [Open WebUI](https://openwebui.com) instance with API keys enabled.

```bash
npm install
cp .env.example .env   # then set API URL, API key and model ID
npm run dev            # http://localhost:5174
```

Open WebUI must allow requests from `http://localhost:5174` (`CORS_ALLOW_ORIGIN`).

| Command | Purpose |
| --- | --- |
| `npm run dev` | Start the development server |
| `npm run build` | Build the widget into `dist-widget/` |
| `npm run preview` | Serve the built widget |
| `npm run compatibility:table` | Update the compatibility table in `README.md` |
| `npm run compatibility:check` | Check that the compatibility table is up to date |

Log messages of `src/logger.js` only appear in development mode. For the end-to-end tests, see [e2e/README.md](e2e/README.md).

## Configuration

All attributes are described in [docs/configuration.md](docs/configuration.md). For development, set them as environment variables in `.env`. [`.env.example`](.env.example) lists the names; `VITE_CHAT_BUBBLE_FEEDBACK_MESSAGE_BG_COLOR` and `VITE_CHAT_BUBBLE_FEEDBACK_MESSAGE_TEXT_COLOR` are also available. Restart the development server after changing `.env`.

Precedence, highest first: data attributes, `window.HEADWAI_CHAT_BUBBLE_CONFIG`, environment variables, defaults.

> **Warning:** Vite embeds the values of `.env` into the bundle, **including the API key**. Don't publish or share a `dist-widget/` that was built with a `.env` file. Releases are built in CI without one.

## Testing

> **End-to-end tests:** See **[e2e/README.md](e2e/README.md)** for running, debugging and testing other Open WebUI versions. The tests use Playwright and Docker and run from `e2e/`.

## Release

1. Bump the version with `npm version patch|minor|major --no-git-tag-version`. Pull requests to `main` fail if the version already exists on npm.
2. Add a `## [x.y.z] - YYYY-MM-DD` section to [CHANGELOG.md](CHANGELOG.md). It becomes the text of the GitHub release.
3. Merge to `main`. The [publish workflow](.github/workflows/publish.yml) publishes to npm, creates the tag and the GitHub release, and starts the compatibility tests. jsDelivr serves the new version from npm, `@latest` can be delayed.

To publish a release candidate from a branch, start the publish workflow manually. It publishes `x.y.z-rc.<branch>.<commit>` with the npm tag `rc`.

## Compatibility Matrix

The compatibility table in [README.md](README.md#compatibility) is generated from [`compatibility.json`](compatibility.json) on the `main` branch, which the [configurator](https://chat-bubble.headwai.org/) also reads. Adding a tested Open WebUI version doesn't require a new chat bubble release: edit `compatibility.json`, run `npm run compatibility:table` and merge to `main`.

After each release, the [Compatibility Matrix workflow](.github/workflows/compatibility.yml) opens a pull request that adds the passing combinations. See [e2e/README.md](e2e/README.md#ci).

## Open WebUI API

All requests are `POST` requests to `apiUrl` with the header `Authorization: Bearer <apiKey>`. The code is in [`src/headwai-api/`](src/headwai-api), except for the chat completions, which deep-chat sends ([`ChatContent.svelte`](src/components/ChatContent.svelte)).

| Endpoint | Purpose | When |
| --- | --- | --- |
| `/api/v1/chats/new` | Create a chat | Before the first message |
| `/api/v1/chat/completions` | Get the answer | Every message |
| `/api/v1/system_model/tags/completions` | Generate tags | After every answer |
| `/api/v1/chats/{chatId}/tags` | Add a tag to the chat | For every generated tag |
| `/api/v1/system_model/title/completions` | Generate the title | After the first answer |
| `/api/v1/chats/{chatId}` | Store the chat | After every answer and feedback |
| `/api/v1/evaluations/feedback` | Submit thumbs up/down | On feedback |

### Create a chat

```javascript
{
  chat: {
    id: '',
    title: 'New Chatbubble Chat',
    models: ['<assistantId>'],
    params: {},
    history: { messages: { '<messageId>': message }, currentId: '<messageId>' },
    messages: [message], // the initial message
    tags: [],
    timestamp: 1760360854542, // milliseconds
  },
  folder_id: null,
}
```

The `id` of the response is the `chatId`. See [messages](#messages) for `message`.

### Chat completions

```javascript
{
  model: '<assistantId>',
  messages: [{ role: 'user', content: 'how are you' }], // limited by maxMessages
  stream: true,
  features: { image_generation: false, code_interpreter: false, web_search: false, memory: false },
  variables: { '{{CURRENT_DATE}}': '2025-10-13' /* ... */ }, // prompt variables
}
```

> **Important:** Don't send `chat_id`, `id`, `parent_id` or `user_message`. Open WebUI 0.12 and later then answers through its WebSocket event emitter instead of the HTTP response, or rejects the request with 409.

Before sending, feedback messages and references are removed from `messages`. The response is a stream of server-sent events that ends with `[DONE]`:

```javascript
{ choices: [{ delta: { content: ' feelings' }, finish_reason: null }] } // next part of the answer
{ sources: [{ metadata: [{ name: 'document.pdf' /* ... */ }] /* ... */ }] } // citations
{ error: { /* ... */ } } // shows errorMessage
```

### Tags and title

Both endpoints receive the conversation and answer in the format of a non-streaming chat completion. `choices[0].message.content` contains JSON, e.g. `{"tags": ["support"]}` or `{"title": "Support request"}`.

```javascript
{ model: '<assistantId>', messages: [{ role: 'user', content: 'how are you' }], chat_id: '<chatId>' }
```

Each tag is then added to the chat with `{ name: 'support' }`.

### Store the chat

```javascript
{
  title: 'Support request', // once generated
  chat: {
    title: 'Support request', // once generated
    models: ['<assistantId>'],
    history: { messages: { '<messageId>': message /* ... */ }, currentId: '<last assistant messageId>' },
    messages: [message /* ... */], // whole conversation without feedback messages
    files: [],
    params: {},
  },
}
```

### Messages

```javascript
// User message
{
  id: '<uuid>',
  parentId: '<previous assistant messageId>', // null if there is none
  childrenIds: ['<assistant messageId>'],
  role: 'user',
  content: 'how are you',
  timestamp: 1760362655, // seconds
  models: ['<assistantId>'],
}

// Assistant message
{
  id: '<uuid>',
  parentId: '<user messageId>', // null for the initial message
  childrenIds: ['<next user messageId>'], // empty for the last message
  role: 'assistant',
  content: "I'm ready to assist you.",
  timestamp: 1760362655,
  model: '<assistantId>',
  modelId: '<assistantId>',
  modelIdx: 0,
  sources: [], // citations, not set for the initial message
  feedbackId: '<feedbackId>', // only after feedback
  annotation: { rating: 1 }, // only after feedback
}
```

### Feedback

```javascript
{
  type: 'rating',
  data: { rating: 1, model_id: '<assistantId>' }, // 1 = positive, -1 = negative
  meta: {
    model_id: '<assistantId>',
    message_id: '<assistant messageId>',
    message_index: 2,
    chat_id: '<chatId>',
    base_models: { '<assistantId>': '<assistantId>' },
  },
  snapshot: {
    chat: { id: '<chatId>', chat: { /* history and messages, see above */ } /* ... */ },
  },
}
```

The `id` of the response is stored as `feedbackId` in the message, together with the rating as `annotation`.

## Troubleshooting

- **Environment variables not loading:** They must be prefixed with `VITE_CHAT_BUBBLE_`. Restart the development server after changes.
- **CORS errors, 401, CDN delays:** See [README.md](README.md#troubleshooting).
- **Other problems:** Check the [deep-chat documentation](https://deepchat.dev/docs/connect) or create an [issue](https://github.com/headwAI-GmbH/chat-bubble/issues).
