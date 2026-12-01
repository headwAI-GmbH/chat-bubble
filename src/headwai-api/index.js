/**
 * HeadwAI API Module
 * Centralized API client for all HeadwAI services
 */

export { HeadwAIAPIClient, createAPIClient } from './client.js';
export { ChatsAPI } from './chats.js';
export { EvaluationsAPI } from './evaluations.js';
export { TagsAPI } from './tags.js';
export { TitlesAPI } from './titles.js';

// Import the classes for use in createHeadwAIAPI
import { ChatsAPI } from './chats.js';
import { EvaluationsAPI } from './evaluations.js';
import { TagsAPI } from './tags.js';
import { TitlesAPI } from './titles.js';

/**
 * Create a complete HeadwAI API instance with all services
 * @param {string} baseUrl - Base URL for the API
 * @param {string} apiKey - Open WebUI API key
 * @returns {Object} Object containing all API service instances
 */
export function createHeadwAIAPI(baseUrl, apiKey) {
  return {
    chats: new ChatsAPI(baseUrl, apiKey),
    evaluations: new EvaluationsAPI(baseUrl, apiKey),
    tags: new TagsAPI(baseUrl, apiKey),
    titles: new TitlesAPI(baseUrl, apiKey),
  };
}
