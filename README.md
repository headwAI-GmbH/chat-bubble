# HeadwAI Chat Bubble for Open WebUI

Add the HeadwAI Chat Bubble to your website and connect it to your [Open WebUI](https://openwebui.com) instance. Open WebUI is the only supported backend, and an Open WebUI API key is required.

**🎮 Try it live:** Configure and test all features at [chat-bubble.headwai.org](https://chat-bubble.headwai.org/).

## Features

- 🚀 Easy integration into any website
- 💬 Connect to any model in your Open WebUI instance
- 📋 Review conversations in your Open WebUI instance
- 👍 Give feedback on messages
- 📥 Download conversations
- ✅ Terms of use check
- 🎨 Fully brandable and customizable UI
- 📱 Responsive design
- 🌍 English and German, auto-detected from the browser

## Quick Start

Add the configuration, the container and the CDN files to your page. The chat bubble initializes itself and appears in the bottom right corner.

```html
<script>
  window.HEADWAI_CHAT_BUBBLE_CONFIG = {
    apiUrl: 'https://company.open-webui.org',
    apiKey: 'your-api-key-here',
    assistantId: 'customer-support-assistant-id',
  };
</script>

<div id="chat-bubble-container"></div>

<link
  rel="stylesheet"
  href="https://cdn.jsdelivr.net/npm/@headwai/chat-bubble@latest/dist-widget/chat-bubble.css"
/>
<script src="https://cdn.jsdelivr.net/npm/@headwai/chat-bubble@latest/dist-widget/chat-bubble.js"></script>
```

See [how to get the API key](docs/configuration.md#get-the-api-key) and [how to get the model ID](docs/configuration.md#get-the-model-id) for `assistantId`.

> **Note:** The API key is visible in the page source of your website. Use a dedicated user that only has access to the model used by the HeadwAI Chat Bubble.

To pin a version, replace `@latest` with a version number, e.g. `@11.0.0`.

## Configuration

All attributes, their defaults and examples are described in [docs/configuration.md](docs/configuration.md):

- [Required](docs/configuration.md#required): connection to Open WebUI
- [General](docs/configuration.md#general): texts, icon, language, message limit
- [Styling](docs/configuration.md#styling): colors, fonts, sizes
- [Disclaimer and info](docs/configuration.md#disclaimer-and-info): terms of use and help content
- [Speech bubble hint](docs/configuration.md#speech-bubble-hint): tooltip next to the icon
- [Data attributes](docs/configuration.md#data-attributes): multiple chat bubbles on one page
- [HTML content](docs/configuration.md#html-content): allowed tags and sanitization

## Compatibility

Open WebUI versions the HeadwAI Chat Bubble was tested against. Since chat bubble 10.0.0, only Open WebUI is supported. The HeadwAI ONE column is kept for older chat bubble versions.

<!-- compatibility:start -->
| Chat Bubble | HeadwAI ONE | Open WebUI |
| --- | --- | --- |
| 11.0.1 | – | v0.14.0 |
| 11.0.0 | – | v0.14.0 |
| 10.0.1 | – | v0.13.3 |
| 10.0.0 | – | v0.13.3, v0.13.4, v0.13.5 |
| 9.0.0 | v0.11.3-1, v0.11.4-2, v0.12.3-1, v0.12.4-2, v0.12.5-1, v0.13.4-1 | v0.12.2, v0.12.3, v0.12.4, v0.13.2, v0.13.3, v0.13.4 |
| 8.4.0 | v0.9.1-6, v0.11.3-1, v0.11.4-2 | – |
| 8.3.5 | v0.9.1-6 | – |
| 8.3.4 | v0.9.1-2, v0.9.1-3, v0.9.1-6 | v0.9.1, v0.9.2, v0.9.6 |
| 8.3.3 | v0.9.1-2, v0.9.1-3 | v0.9.1, v0.9.2 |
| 8.3.2 | v0.9.1-2, v0.9.1-3 | v0.9.1, v0.9.2 |
| 8.3.0 | v0.7.2 | v0.7.2 |
| 8.2.0 | v0.7.2 | v0.7.2 |
| 8.1.0 | v0.7.2 | v0.7.2 |
<!-- compatibility:end -->

## API

The endpoints the chat bubble calls on your Open WebUI instance, and the order they are called in, are described in [docs/api-description.md](docs/api-description.md).

## Troubleshooting

- **CORS errors:** Ensure your Open WebUI instance allows requests from your domain (`CORS_ALLOW_ORIGIN`).
- **401 Unauthorized:** Check that `apiKey` is a valid Open WebUI API key and that API keys are enabled in the Open WebUI admin settings.
- **HTML not rendered as expected:** Check the [allowed tags and attributes](docs/configuration.md#html-content).
- **New version not delivered:** `@latest` can take time to propagate on jsDelivr. Use an exact version number instead.

## Contributing

Thank you for contributing! See [README.dev.md](README.dev.md) for the development setup. By submitting a pull request, you agree to the terms of the [Contributor License Agreement (CLA)](CLA.md). Please ensure that you have the right to submit the contribution and that it is your own work.

## License

This project is licensed under the MIT License – see the [LICENSE](LICENSE) file for details. Future versions of this project may be released under a different license. See [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for the licenses of third-party dependencies.
