# Configuration

Configure the HeadwAI Chat Bubble with the global `window.HEADWAI_CHAT_BUBBLE_CONFIG` object or, for multiple chat bubbles on one page, with [data attributes](#data-attributes). Attributes marked with **HTML** support [HTML content](#html-content).

- [Required](#required)
- [General](#general)
- [Styling](#styling)
- [Disclaimer and info](#disclaimer-and-info)
- [Speech bubble hint](#speech-bubble-hint)
- [Data attributes](#data-attributes)
- [HTML content](#html-content)
- [Full example](#full-example)

## Required

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `apiUrl` | string | `'https://localhost'` | Base URL of your Open WebUI instance, the same URL you open in the web browser. |
| `apiKey` | string | – | API key of the Open WebUI user the chat bubble authenticates as. [How to get it](#get-the-api-key) |
| `assistantId` | string | `'test-model'` | ID of the Open WebUI model that generates the responses. Always set it, the default is only a placeholder. [How to get it](#get-the-model-id) |

### Get the API key

API keys must be enabled in the Open WebUI admin settings.

1. **Open settings:** Log in to Open WebUI with the dedicated chat bubble user, open the user menu and click on `Settings`.

   <img src="images/settings.png" alt="Open WebUI user menu" width="30%" />

2. **Copy API key:** Select `Account`, show the `API keys` and copy the `API Key` (create one first if there is none).

   <img src="images/api-keys.png" alt="Open WebUI API keys" width="50%" />

> **Note:** The API key is visible in the page source of your website. Use a dedicated user that only has access to the model used by the HeadwAI Chat Bubble.

### Get the model ID

1. **Navigate to the model:** Log in to Open WebUI with the dedicated chat bubble user (or any other user that can see the model), open the `Workspace` menu and select `Models`. Search for the model (or create one) and click on the edit pen.

   <img src="images/model-edit.png" alt="Open WebUI model edit" width="50%" />

2. **Copy the model ID:** It is displayed right underneath the name of the model.

   <img src="images/model-id.png" alt="Open WebUI model id" width="50%" />

## General

Defaults marked with 🌍 depend on the [locale](#locale).

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `maxMessages` | number | `0` (unlimited) | Number of most recent messages sent to the model with each request, e.g. `10`. The conversation stored in Open WebUI is not shortened. |
| `placeholderText` | string | 🌍 `'Enter your questions here'` / `'Geben Sie hier Ihre Fragen ein'` | Text in the empty message input field. |
| `faviconPath` | string | Built-in icon | Relative path or absolute URL of the icon on the toggle button, e.g. `'https://cdn.company.at/icons/favicon.svg'`. |
| `initialMessage` | string | 🌍 `'Hey, how can I help you?'` / `'Hallo, wie kann ich Ihnen helfen?'` | Welcome message shown when the chat is first opened. |
| `chatTitle` | string | `'HeadwAI Chat Bubble'` | Title in the chat header. Replaced with a title generated from the conversation after the first AI response. |
| `errorMessage` | string | 🌍 `'Error, please try again.'` / `'Fehler, bitte versuchen Sie es erneut.'` | Message shown in the chat when the API connection or a request fails. |
| `locale` | string | Auto-detected | Language of the interface: `'en-GB'`, `'de-DE'` or `'de-AT'`. See [locale](#locale). |

### Locale

The locale is chosen in this order:

1. The `locale` attribute, if it is a supported locale
2. The browser language. Any German variant results in German, any English variant in English.
3. English (`en-GB`)

## Styling

Colors accept any valid CSS color value.

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `userMessageBackgroundColor` | string | `'#007bff'` | Background color of user messages. |
| `userMessageTextColor` | string | `'#000000'` | Text color of user messages. |
| `aiMessageBackgroundColor` | string | `'#f1f3f4'` | Background color of chat bubble messages. |
| `aiMessageTextColor` | string | `'#000000'` | Text color of chat bubble messages. |
| `feedbackMessageBackgroundColor` | string | `'#ffffff'` | Background color of the feedback buttons (thumbs up/down). |
| `feedbackMessageTextColor` | string | `'#000000'` | Text color of the feedback buttons (thumbs up/down). |
| `faviconBackgroundColor` | string | `'#667eea'` | Primary color: background of the chat bubble icon, the chat header and the submit button. |
| `messageBubbleMaxWidth` | string | `'85%'` | Maximum width of the messages relative to the chat window. Any CSS `max-width` value, e.g. `'300px'`. |
| `fontFamily` | string | `'inherit'` | Font of all texts, including messages and input field. Any CSS `font-family` value, e.g. `'"Inter", system-ui, sans-serif'`. See [web fonts](#web-fonts). |
| `fontSize` | string | `'inherit'` | Font size of all texts. Any CSS `font-size` value, e.g. `'16px'` or `'1rem'`. |

### Web fonts

Google Fonts and other web fonts must be loaded by your page:

```html
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link
  href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap"
  rel="stylesheet"
/>
```

## Disclaimer and info

- **Disclaimer:** legal/privacy notice that users must accept before they can use the chat
- **Info:** helpful information, accessible anytime via the info button (ⓘ) in the chat header

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `disclaimerTitle` | string, **HTML** | 🌍 `'Terms of <strong>Service</strong>'` / `'Nutzungs<strong>bedingungen</strong>'` | Title of the disclaimer. |
| `disclaimerMessage` | string, **HTML** | 🌍 Predefined text | Content of the disclaimer. |
| `infoTitle` | string, **HTML** | 🌍 `'Information'` / `'Informationen'` | Title of the info overlay. |
| `infoMessage` | string, **HTML** | 🌍 Predefined text | Content of the info overlay, e.g. help, contact details or how the assistant works. |

> **Note:** The predefined texts contain links such as `/terms` and `/privacy` (German: `/nutzungsbedingungen` and `/datenschutz`). Set your own texts if these pages don't exist on your website.

## Speech bubble hint

A tooltip next to the chat icon that encourages users to start a chat. It appears once per browser session (tab), so it is not shown again on page refresh, when the chat is closed and reopened, or when navigating within the same session.

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `enableSpeechBubbleHint` | boolean | `true` | Set to `false` to disable the hint. |
| `speechBubbleHintMessage` | string, **HTML** | `'Click here if you need <strong>help</strong>!'` | Text of the hint. |
| `speechBubbleHintDuration` | number | `4000` | Time in milliseconds until the hint disappears. |
| `speechBubbleHintBackgroundColor` | string | `'#ffffff'` | Background color of the hint. Any CSS color value. |
| `speechBubbleHintTextColor` | string | `'#333333'` | Text color of the hint. Any CSS color value. |

## Data attributes

To use multiple chat bubbles on one page, add a `<div data-chat-bubble>` for each of them. Every attribute can be set as a data attribute: convert its name to kebab-case and add the prefix `data-chat-bubble-`, e.g. `apiUrl` → `data-chat-bubble-api-url`. Data attributes override `window.HEADWAI_CHAT_BUBBLE_CONFIG`.

```html
<div
  data-chat-bubble
  data-chat-bubble-api-url="https://company.open-webui.org"
  data-chat-bubble-api-key="your-api-key-here"
  data-chat-bubble-assistant-id="customer-support-assistant-id"
  data-chat-bubble-chat-title="Customer Support"
></div>

<div
  data-chat-bubble
  data-chat-bubble-api-url="https://company.open-webui.org"
  data-chat-bubble-api-key="your-api-key-here"
  data-chat-bubble-assistant-id="faq-assistant-id"
  data-chat-bubble-chat-title="FAQ Assistant"
  data-chat-bubble-font-family='"Roboto", sans-serif'
  data-chat-bubble-enable-speech-bubble-hint="false"
></div>
```

## HTML content

HTML is sanitized with [DOMPurify](https://github.com/cure53/DOMPurify) to prevent cross-site scripting (XSS). Everything not listed here is removed, e.g. `<script>`, `<iframe>` and `<img>`, or the attributes `onclick` and `style`.

| Attributes | Allowed tags | Allowed HTML attributes |
| --- | --- | --- |
| `disclaimerTitle`, `infoTitle` | `strong`, `b`, `em`, `i`, `code`, `span` | None |
| `disclaimerMessage`, `infoMessage`, `speechBubbleHintMessage` | `strong`, `b`, `em`, `i`, `u`, `code`, `span`, `p`, `h1`–`h6`, `br`, `ul`, `ol`, `li`, `blockquote`, `a` | `href`, `title`, `target` |

Links can use safe URLs such as `https:`, `http:`, `mailto:`, `tel:` and relative URLs. `javascript:` and `data:` URLs are removed. All links get `rel="noopener noreferrer"`.

```javascript
disclaimerTitle: 'Terms of <strong>Service</strong>',
disclaimerMessage: `<p>By using this service, you agree to:</p>
<ul>
  <li><strong>Privacy:</strong> Your data is <em>protected</em></li>
  <li>See our <a href="/terms" target="_blank">full terms</a></li>
</ul>
<blockquote>Your privacy is our priority</blockquote>`,
```

## Full example

```html
<script>
  window.HEADWAI_CHAT_BUBBLE_CONFIG = {
    // Required
    apiUrl: 'https://company.open-webui.org',
    apiKey: 'your-api-key-here',
    assistantId: 'customer-support-assistant-id',
    // General
    maxMessages: 10,
    placeholderText: 'Ask your question here!',
    faviconPath: 'https://cdn.company.at/icons/favicon.svg',
    initialMessage: 'Hey! My name is Supporty, how can I help you?',
    chatTitle: 'Customer Support',
    errorMessage: 'An error occurred, please try again.',
    locale: 'de-DE',
    // Styling
    userMessageBackgroundColor: '#007bff',
    userMessageTextColor: '#ffffff',
    aiMessageBackgroundColor: '#f1f3f4',
    aiMessageTextColor: '#333333',
    feedbackMessageBackgroundColor: '#ffffff',
    feedbackMessageTextColor: '#000000',
    faviconBackgroundColor: '#667eea',
    messageBubbleMaxWidth: '85%',
    fontFamily: '"Inter", system-ui, sans-serif',
    fontSize: '16px',
    // Disclaimer and info
    disclaimerTitle: 'Terms of <strong>Service</strong>',
    disclaimerMessage: '<p>Please accept our terms before using this service.</p>',
    infoTitle: 'Support <strong>Information</strong>',
    infoMessage: '<p>For help, contact support@example.com</p>',
    // Speech bubble hint
    enableSpeechBubbleHint: true,
    speechBubbleHintMessage: 'Need <strong>assistance</strong>? Click here!',
    speechBubbleHintDuration: 5000,
    speechBubbleHintBackgroundColor: '#007bff',
    speechBubbleHintTextColor: '#ffffff',
  };
</script>
```
