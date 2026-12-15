# API Description

The HeadwAI Chat Bubble talks to an Open WebUI instance through its REST API. This page lists the endpoints the chat bubble calls, in the order it calls them, and the request bodies it sends (chat bubble 11.0.0, Open WebUI v0.14.0).

## Prerequisites

- The Open WebUI instance allows the domain of your website in its CORS configuration: set `CORS_ALLOW_ORIGIN` in Open WebUI to include it.
- Every request sends the API key as a Bearer token: `Authorization: Bearer <apiKey>`.

In the examples below, `<assistantId>` is the model ID configured as `assistantId`.

## Workflow

### Chat

1. Create a chat with the [Chat Creation API](#1-chat-creation-api). Use the returned chat `id` for all following calls.
2. Generate the answer with the [Chat Completions API](#2-chat-completions-api).
3. Store the conversation with the [Chat Storage API](#3-chat-storage-api).

### Feedback

1. Send the rating with the [Feedback API](#4-feedback-api). `1` is positive, `-1` is negative.
2. Store the conversation including the feedback with the [Chat Storage API](#3-chat-storage-api).

### Tags

1. Generate tags with the [Tag Generation API](#5-tag-generation-api).
2. Store each tag with the [Tag Storage API](#6-tag-storage-api).

### Title

1. Generate a title with the [Title Generation API](#7-title-generation-api).
2. Store the conversation with the new title using the [Chat Storage API](#3-chat-storage-api).

## Endpoints

| # | Endpoint | Method | Purpose |
| --- | --- | --- | --- |
| 1 | `/api/v1/chats/new` | POST | Create a chat |
| 2 | `/api/v1/chat/completions` | POST | Send messages and receive the answer (streamed) |
| 3 | `/api/v1/chats/{chatId}` | POST | Store the conversation |
| 4 | `/api/v1/evaluations/feedback` | POST | Send message feedback |
| 5 | `/api/v1/system_model/tags/completions` | POST | Generate tags |
| 6 | `/api/v1/chats/{chatId}/tags` | POST | Store a tag |
| 7 | `/api/v1/system_model/title/completions` | POST | Generate a title |

## 1. Chat Creation API

`POST {apiUrl}/api/v1/chats/new`

Creates a chat with the initial assistant message and the title `New Chatbubble Chat`.

```json
{
  "chat": {
    "id": "",
    "title": "New Chatbubble Chat",
    "models": ["<assistantId>"],
    "params": {},
    "history": {
      "messages": {
        "<assistantMessageId>": {
          "id": "<assistantMessageId>",
          "parentId": null,
          "childrenIds": [],
          "role": "assistant",
          "content": "Hello, how can I help you?",
          "model": "<assistantId>",
          "modelId": "<assistantId>",
          "modelIdx": 0,
          "timestamp": 1765790000
        }
      },
      "currentId": "<assistantMessageId>"
    },
    "messages": [
      {
        "id": "<assistantMessageId>",
        "parentId": null,
        "childrenIds": [],
        "role": "assistant",
        "content": "Hello, how can I help you?",
        "model": "<assistantId>",
        "modelId": "<assistantId>",
        "modelIdx": 0,
        "timestamp": 1765790000
      }
    ],
    "tags": [],
    "timestamp": 1765790000000
  },
  "folder_id": null
}
```

The response contains the created chat, including its `id`.

## 2. Chat Completions API

`POST {apiUrl}/api/v1/chat/completions`

Streams the answer as server-sent events.

```json
{
  "features": {
    "image_generation": false,
    "code_interpreter": false,
    "web_search": false,
    "memory": false
  },
  "model": "<assistantId>",
  "stream": true,
  "variables": {
    "{{USER_NAME}}": "Unknown",
    "{{USER_LOCATION}}": "Unknown",
    "{{CURRENT_DATETIME}}": "2026-12-15 10:30:00",
    "{{CURRENT_DATE}}": "2026-12-15",
    "{{CURRENT_TIME}}": "10:30:00",
    "{{CURRENT_WEEKDAY}}": "Tuesday",
    "{{CURRENT_TIMEZONE}}": "Europe/Vienna",
    "{{USER_LANGUAGE}}": "de-AT"
  },
  "messages": [
    { "role": "assistant", "content": "Hello, how can I help you?" },
    { "role": "user", "content": "What are your opening hours?" }
  ]
}
```

- `messages` contains the whole conversation (`role` and `content` only), ending with the new user message.
- The chat ID is not sent in this request.

## 3. Chat Storage API

`POST {apiUrl}/api/v1/chats/{chatId}`

Stores the conversation after each exchange. The `title` is only present after title generation.

```json
{
  "title": "Opening hours",
  "chat": {
    "files": [],
    "models": ["<assistantId>"],
    "history": {
      "messages": {
        "<userMessageId>": {
          "id": "<userMessageId>",
          "parentId": null,
          "childrenIds": ["<assistantMessageId>"],
          "role": "user",
          "content": "What are your opening hours?",
          "timestamp": 1765790100,
          "models": ["<assistantId>"]
        },
        "<assistantMessageId>": {
          "id": "<assistantMessageId>",
          "parentId": "<userMessageId>",
          "childrenIds": [],
          "role": "assistant",
          "content": "We are open Monday to Friday, 9:00 to 17:00.",
          "model": "<assistantId>",
          "modelId": "<assistantId>",
          "modelIdx": 0,
          "timestamp": 1765790100,
          "sources": []
        }
      },
      "currentId": "<assistantMessageId>"
    },
    "messages": [
      { "...": "same message objects as in history.messages, as an array" }
    ],
    "params": {},
    "title": "Opening hours"
  }
}
```

- `history.messages` is keyed by message ID. `messages` is the same list as an array.
- Each user message references its answer through `childrenIds`, and each answer references its question through `parentId`.

## 4. Feedback API

`POST {apiUrl}/api/v1/evaluations/feedback`

```json
{
  "type": "rating",
  "data": {
    "rating": 1,
    "model_id": "<assistantId>"
  },
  "meta": {
    "model_id": "<assistantId>",
    "message_id": "<assistantMessageId>",
    "message_index": 1,
    "chat_id": "<chatId>",
    "base_models": {
      "<assistantId>": "<assistantId>"
    }
  },
  "snapshot": {
    "chat": {
      "id": "<chatId>",
      "user_id": null,
      "title": "New Chatbubble Chat",
      "chat": {
        "id": "",
        "title": "New Chatbubble Chat",
        "models": ["<assistantId>"],
        "params": {},
        "history": {
          "messages": { "<assistantMessageId>": { "...": "message objects of the chat" } },
          "currentId": "<assistantMessageId>"
        },
        "messages": [ { "...": "message objects of the chat" } ]
      },
      "updated_at": 1765790200000,
      "created_at": 1765790000000,
      "share_id": null,
      "archived": false,
      "pinned": false,
      "meta": {},
      "folder_id": null
    }
  }
}
```

- `rating` is `1` (positive) or `-1` (negative).
- `snapshot` is the chat as it is at the time of the rating.

## 5. Tag Generation API

`POST {apiUrl}/api/v1/system_model/tags/completions`

```json
{
  "model": "<assistantId>",
  "messages": [
    { "role": "user", "content": "What are your opening hours?" },
    { "role": "assistant", "content": "We are open Monday to Friday, 9:00 to 17:00." }
  ],
  "chat_id": "<chatId>"
}
```

The response is a chat completion. The message content is JSON, optionally wrapped in a Markdown code fence:

```json
{ "tags": ["opening hours", "support"] }
```

## 6. Tag Storage API

`POST {apiUrl}/api/v1/chats/{chatId}/tags`

One request per tag:

```json
{ "name": "opening hours" }
```

## 7. Title Generation API

`POST {apiUrl}/api/v1/system_model/title/completions`

```json
{
  "model": "<assistantId>",
  "messages": [
    { "role": "user", "content": "What are your opening hours?" },
    { "role": "assistant", "content": "We are open Monday to Friday, 9:00 to 17:00." }
  ],
  "chat_id": "<chatId>"
}
```

The response is a chat completion. The message content is either JSON `{ "title": "..." }` or plain text; the chat bubble accepts both. The `chat_id` is optional.
