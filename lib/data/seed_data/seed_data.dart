import '../repositories/category_repository.dart';
import '../repositories/ai_tool_repository.dart';
import '../models/ai_model_model.dart';
import '../models/pros_cons_model.dart';

Future<void> seedInitialData() async {
  final categoryRepo = CategoryRepository();
  final toolRepo = AIToolRepository();

  // Create categories
  final textGenId = await categoryRepo.createCategory(
    name: 'Text Generation',
    description: 'Tools for generating text content',
    iconName: 'text',
  );

  final imageGenId = await categoryRepo.createCategory(
    name: 'Image Generation',
    description: 'AI image creation tools',
    iconName: 'image',
  );

  final codeAssistId = await categoryRepo.createCategory(
    name: 'Code Assistance',
    description: 'AI coding assistants',
    iconName: 'code',
  );

  final videoGenId = await categoryRepo.createCategory(
    name: 'Video Generation',
    description: 'AI video creation tools',
    iconName: 'video',
  );

  final researchId = await categoryRepo.createCategory(
    name: 'Research & Analysis',
    description: 'AI research assistants',
    iconName: 'research',
  );

  final productivityId = await categoryRepo.createCategory(
    name: 'Productivity',
    description: 'AI productivity tools',
    iconName: 'productivity',
  );

  final designId = await categoryRepo.createCategory(
    name: 'Design',
    description: 'AI design tools',
    iconName: 'design',
  );

  final audioSpeechId = await categoryRepo.createCategory(
    name: 'Audio/Speech',
    description: 'Voice and audio AI tools',
    iconName: 'audio',
  );

  // Create AI Tools
  // ChatGPT
  await toolRepo.createTool(
    name: 'ChatGPT',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://chat.openai.com',
    summary: 'Advanced conversational AI by OpenAI',
    description:
        'ChatGPT is a large language model developed by OpenAI. It can engage in natural conversations, answer questions, write content, and assist with various tasks.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        modelVersion: 'Turbo',
        description: 'Fast and efficient model for general use',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        modelVersion: null,
        description: 'Most capable model with advanced reasoning',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        modelVersion: 'Turbo',
        description: 'Faster version of GPT-4',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Excellent conversational abilities',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Wide range of use cases',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Regular updates and improvements',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Requires internet connection',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Can sometimes hallucinate information',
      ),
    ],
  );

  // Claude
  await toolRepo.createTool(
    name: 'Claude',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://claude.ai',
    summary: 'AI assistant focused on helpfulness and safety',
    description:
        'Claude is an AI assistant developed by Anthropic, designed to be helpful, harmless, and honest. It excels at analysis, writing, and coding tasks.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Claude 3',
        modelVersion: 'Opus',
        description: 'Most capable model for complex tasks',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Claude 3',
        modelVersion: 'Sonnet',
        description: 'Balanced performance and speed',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Claude 3',
        modelVersion: 'Haiku',
        description: 'Fastest model for quick responses',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Strong focus on safety and ethics',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Excellent at long-form content',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Large context window',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Newer platform with less ecosystem',
      ),
    ],
  );

  // Midjourney
  await toolRepo.createTool(
    name: 'Midjourney',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://midjourney.com',
    summary: 'AI art generation through Discord',
    description:
        'Midjourney is an AI art generator that creates images from text prompts. It operates through Discord and is known for its artistic and stylized outputs.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Midjourney',
        modelVersion: 'v6',
        description: 'Latest version with improved quality',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Highly artistic and stylized outputs',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Active community on Discord',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Regular model updates',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Requires Discord account',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Subscription-based pricing',
      ),
    ],
  );

  // DALL-E
  await toolRepo.createTool(
    name: 'DALL-E',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://openai.com/dall-e-2',
    summary: 'OpenAI\'s image generation model',
    description:
        'DALL-E is an AI system that can create realistic images and art from natural language descriptions. DALL-E 3 is the latest version with improved quality.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'DALL-E',
        modelVersion: '2',
        description: 'Second generation model',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'DALL-E',
        modelVersion: '3',
        description: 'Latest version with enhanced capabilities',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'High-quality realistic images',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Integrated with ChatGPT',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Good safety features',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Limited free tier',
      ),
    ],
  );

  // GitHub Copilot
  await toolRepo.createTool(
    name: 'GitHub Copilot',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://github.com/features/copilot',
    summary: 'AI pair programmer for your editor',
    description:
        'GitHub Copilot is an AI-powered code completion tool that suggests code as you type. It helps developers write code faster and more efficiently.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Codex',
        description: 'Original model based on GPT-3',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Latest model with improved code understanding',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Real-time code suggestions',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Supports many programming languages',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Integrates with popular IDEs',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Requires subscription',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'May suggest incorrect code',
      ),
    ],
  );

  // Stable Diffusion
  await toolRepo.createTool(
    name: 'Stable Diffusion',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://stability.ai',
    summary: 'Open-source image generation model',
    description:
        'Stable Diffusion is an open-source AI model for generating images from text prompts. It can run locally on consumer hardware.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Stable Diffusion',
        modelVersion: '1.5',
        description: 'Stable and widely used version',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Stable Diffusion',
        modelVersion: 'XL',
        description: 'Higher resolution and quality',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Open-source and free',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Can run locally',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Highly customizable',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Requires technical knowledge',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'May need powerful hardware',
      ),
    ],
  );

  // Runway ML
  await toolRepo.createTool(
    name: 'Runway ML',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://runwayml.com',
    summary: 'Creative AI tools for video and image generation',
    description:
        'Runway ML provides AI-powered creative tools for video generation, image editing, and other creative tasks. Gen-2 and Gen-3 are their latest video generation models.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Gen-2',
        description: 'Second generation video model',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Gen-3',
        description: 'Latest video generation model',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'High-quality video generation',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'User-friendly interface',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Multiple creative tools',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Limited free credits',
      ),
    ],
  );

  // Perplexity
  await toolRepo.createTool(
    name: 'Perplexity',
    categoryId: researchId,
    officialWebsiteUrl: 'https://perplexity.ai',
    summary: 'AI-powered search engine and research assistant',
    description:
        'Perplexity combines AI with web search to provide accurate, cited answers to questions. It\'s designed for research and information gathering.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for advanced reasoning',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Claude',
        description: 'Used for comprehensive analysis',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Provides sources and citations',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Real-time web search integration',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Good for research tasks',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Limited free tier',
      ),
    ],
  );

  // Notion AI
  await toolRepo.createTool(
    name: 'Notion AI',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://notion.so/product/ai',
    summary: 'AI writing assistant integrated into Notion',
    description:
        'Notion AI brings AI writing capabilities directly into Notion workspace, helping users write, edit, summarize, and brainstorm content.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        description: 'Used for general writing tasks',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for advanced writing',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Integrated with Notion workspace',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Context-aware suggestions',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Multiple writing modes',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Requires Notion subscription',
      ),
    ],
  );

  // Figma AI
  await toolRepo.createTool(
    name: 'Figma AI',
    categoryId: designId,
    officialWebsiteUrl: 'https://figma.com',
    summary: 'AI features in Figma design tool',
    description:
        'Figma AI brings artificial intelligence capabilities to the Figma design platform, helping designers with various tasks and automation.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Various',
        description: 'Uses multiple AI models for different features',
      ),
    ],
    prosCons: [
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Integrated with design workflow',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.pro,
        content: 'Helps with design tasks',
      ),
      ProsConsModel(
        toolId: 0,
        type: ProsConsType.con,
        content: 'Limited AI features currently',
      ),
    ],
  );

  // Additional Text Generation Tools
  await toolRepo.createTool(
    name: 'Google Gemini',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://gemini.google.com',
    summary: 'Google\'s advanced multimodal AI model',
    description:
        'Gemini is Google\'s family of multimodal AI models that can understand and process text, images, audio, and video. It offers free and paid tiers with different capabilities.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Gemini',
        modelVersion: 'Pro',
        description: 'Most capable model for complex tasks',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Gemini',
        modelVersion: 'Ultra',
        description: 'Highest performance model',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Gemini',
        modelVersion: 'Flash',
        description: 'Fast and efficient model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multimodal capabilities'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Integrated with Google services'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Newer than ChatGPT'),
    ],
  );

  await toolRepo.createTool(
    name: 'Jasper AI',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://jasper.ai',
    summary: 'AI writing assistant for marketing and business',
    description:
        'Jasper is an AI writing tool designed for marketers and businesses. It helps create blog posts, ads, emails, and other marketing content.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        description: 'Used for content generation',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for advanced content',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Marketing-focused templates'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Brand voice customization'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'SEO optimization features'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Expensive for individuals'),
    ],
  );

  await toolRepo.createTool(
    name: 'Copy.ai',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://copy.ai',
    summary: 'AI-powered copywriting tool',
    description:
        'Copy.ai helps create marketing copy, blog posts, product descriptions, and social media content using AI.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        description: 'Primary model for content generation',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'User-friendly interface'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple content templates'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited customization'),
    ],
  );

  await toolRepo.createTool(
    name: 'Writesonic',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://writesonic.com',
    summary: 'AI writing tool for content creation',
    description:
        'Writesonic is an AI writing assistant that helps create blog posts, articles, ads, and other content. It offers various templates and customization options.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        description: 'Used for content generation',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Available in premium plans',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'SEO-focused features'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple content types'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Quality varies by template'),
    ],
  );

  await toolRepo.createTool(
    name: 'Character.AI',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://character.ai',
    summary: 'Conversational AI with character personalities',
    description:
        'Character.AI allows users to chat with AI characters, including historical figures, fictional characters, and custom-created personalities.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Neural Language Model',
        description: 'Custom model for character interactions',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Unique character interactions'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Community-created characters'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Can be inconsistent'),
    ],
  );

  // Additional Image Generation Tools
  await toolRepo.createTool(
    name: 'Leonardo.ai',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://leonardo.ai',
    summary: 'AI image generation with fine control',
    description:
        'Leonardo.ai is an AI image generation platform that offers fine-grained control over image creation, including model selection, style presets, and detailed customization.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Leonardo',
        modelVersion: 'Diffusion XL',
        description: 'High-quality image generation',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Leonardo',
        modelVersion: 'Kino XL',
        description: 'Cinematic style generation',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier with daily credits'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Advanced control options'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple model options'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Learning curve for advanced features'),
    ],
  );

  await toolRepo.createTool(
    name: 'Lexica',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://lexica.art',
    summary: 'AI art search and generation',
    description:
        'Lexica is both a search engine for AI-generated art and a platform for creating images using Stable Diffusion models.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Stable Diffusion',
        description: 'Various SD models available',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Large art database'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Fast generation'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited customization'),
    ],
  );

  await toolRepo.createTool(
    name: 'Artbreeder',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://artbreeder.com',
    summary: 'Collaborative AI art creation',
    description:
        'Artbreeder allows users to create and remix images using AI. It focuses on collaborative creation and image mixing.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GAN-based',
        description: 'Generative adversarial network models',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Unique mixing capabilities'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Community features'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free tier'),
    ],
  );

  await toolRepo.createTool(
    name: 'Craiyon',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://craiyon.com',
    summary: 'Free AI image generator',
    description:
        'Craiyon (formerly DALL-E mini) is a free AI image generator that creates images from text prompts. It generates 9 images per prompt.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Craiyon',
        description: 'Custom model based on DALL-E architecture',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Completely free'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'No account required'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple images per prompt'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Lower quality than premium tools'),
    ],
  );

  await toolRepo.createTool(
    name: 'Adobe Firefly',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://firefly.adobe.com',
    summary: 'Adobe\'s generative AI for creatives',
    description:
        'Adobe Firefly is Adobe\'s family of creative generative AI models, integrated into Adobe Creative Cloud applications.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Firefly',
        modelVersion: 'Image 2',
        description: 'Latest image generation model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Integrated with Adobe apps'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Commercial use safe'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Professional quality'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires Adobe subscription'),
    ],
  );

  // Additional Code Assistance Tools
  await toolRepo.createTool(
    name: 'Cursor',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://cursor.sh',
    summary: 'AI-powered code editor',
    description:
        'Cursor is an AI-powered code editor built for pair programming with AI. It offers advanced code completion and chat features.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Primary model for code assistance',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Claude',
        description: 'Alternative model option',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Excellent code understanding'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Context-aware suggestions'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Built-in AI chat'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires subscription'),
    ],
  );

  await toolRepo.createTool(
    name: 'Tabnine',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://tabnine.com',
    summary: 'AI code completion for teams',
    description:
        'Tabnine is an AI code completion tool that learns from your codebase to provide accurate suggestions. It supports many IDEs and languages.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Custom Model',
        description: 'Trained on code repositories',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Learns from your codebase'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Team collaboration features'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Privacy-focused'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Can be resource-intensive'),
    ],
  );

  await toolRepo.createTool(
    name: 'Codeium',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://codeium.com',
    summary: 'Free AI code completion',
    description:
        'Codeium is a free AI-powered code completion tool that works across many IDEs. It offers unlimited completions for individuals.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Custom Code Model',
        description: 'Specialized for code generation',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Completely free for individuals'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Fast completions'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Wide IDE support'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Newer than competitors'),
    ],
  );

  await toolRepo.createTool(
    name: 'Amazon CodeWhisperer',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://aws.amazon.com/codewhisperer',
    summary: 'AWS AI coding companion',
    description:
        'Amazon CodeWhisperer is an AI coding companion that provides real-time code suggestions. It\'s integrated with AWS services and offers security scanning.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'CodeWhisperer',
        description: 'AWS proprietary model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free for individual use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Security scanning included'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'AWS integration'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Less mature than competitors'),
    ],
  );

  // Additional Video Generation Tools
  await toolRepo.createTool(
    name: 'Pika',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://pika.art',
    summary: 'AI video generation platform',
    description:
        'Pika is an AI video generation tool that creates short videos from text prompts or images. It focuses on high-quality, cinematic outputs.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Pika',
        modelVersion: '1.0',
        description: 'Video generation model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'High-quality video output'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'User-friendly interface'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free credits'),
    ],
  );

  await toolRepo.createTool(
    name: 'Synthesia',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://synthesia.io',
    summary: 'AI video generation with avatars',
    description:
        'Synthesia creates AI-generated videos with realistic avatars. It\'s designed for corporate training, marketing, and educational content.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Synthesia',
        description: 'Proprietary avatar and video model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Realistic AI avatars'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple languages'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Professional quality'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Expensive pricing'),
    ],
  );

  await toolRepo.createTool(
    name: 'HeyGen',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://heygen.com',
    summary: 'AI video generation with talking avatars',
    description:
        'HeyGen creates AI-generated videos with talking avatars. It\'s useful for creating personalized video messages, presentations, and marketing content.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'HeyGen',
        description: 'Avatar and voice synthesis model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Realistic talking avatars'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Voice cloning available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Easy to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free tier'),
    ],
  );

  // Additional Research & Analysis Tools
  await toolRepo.createTool(
    name: 'Elicit',
    categoryId: researchId,
    officialWebsiteUrl: 'https://elicit.com',
    summary: 'AI research assistant for literature review',
    description:
        'Elicit helps researchers find, summarize, and extract information from research papers. It uses language models to answer questions using research papers.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for paper analysis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Focused on research papers'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Extracts key information'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited to research papers'),
    ],
  );

  await toolRepo.createTool(
    name: 'Consensus',
    categoryId: researchId,
    officialWebsiteUrl: 'https://consensus.app',
    summary: 'AI-powered evidence-based answers',
    description:
        'Consensus uses AI to find and synthesize insights from research papers. It provides evidence-based answers with citations from peer-reviewed sources.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for research synthesis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Evidence-based answers'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Peer-reviewed sources'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Clear citations'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free queries'),
    ],
  );

  await toolRepo.createTool(
    name: 'ChatPDF',
    categoryId: researchId,
    officialWebsiteUrl: 'https://chatpdf.com',
    summary: 'Chat with PDF documents using AI',
    description:
        'ChatPDF allows users to upload PDF documents and ask questions about them. It\'s useful for research papers, books, and documents.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-3.5',
        description: 'Used for document analysis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Easy PDF analysis'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Supports multiple languages'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited file size on free tier'),
    ],
  );

  // Additional Productivity Tools
  await toolRepo.createTool(
    name: 'Grammarly',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://grammarly.com',
    summary: 'AI-powered writing assistant',
    description:
        'Grammarly is an AI writing assistant that checks grammar, spelling, punctuation, clarity, and style. It works across multiple platforms and applications.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Grammarly',
        description: 'Proprietary language model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Excellent grammar checking'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Works everywhere'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Can be intrusive'),
    ],
  );

  await toolRepo.createTool(
    name: 'Otter.ai',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://otter.ai',
    summary: 'AI meeting transcription and notes',
    description:
        'Otter.ai provides AI-powered transcription for meetings, interviews, and conversations. It creates searchable, shareable notes with speaker identification.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Otter',
        description: 'Speech recognition and NLP model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Accurate transcription'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Speaker identification'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Meeting summaries'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free minutes'),
    ],
  );

  await toolRepo.createTool(
    name: 'Jasper Chat',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://jasper.ai/chat',
    summary: 'AI chat assistant for business',
    description:
        'Jasper Chat is a conversational AI assistant designed for business use. It helps with writing, research, and content creation.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for chat interactions',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Business-focused'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Brand voice aware'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires subscription'),
    ],
  );

  // Additional Design Tools
  await toolRepo.createTool(
    name: 'Canva AI',
    categoryId: designId,
    officialWebsiteUrl: 'https://canva.com',
    summary: 'AI features in Canva design platform',
    description:
        'Canva has integrated AI features including Magic Design, text-to-image generation, and AI-powered design suggestions.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Various',
        description: 'Multiple AI models for different features',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Easy to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Tons of templates'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited AI features on free tier'),
    ],
  );

  await toolRepo.createTool(
    name: 'Uizard',
    categoryId: designId,
    officialWebsiteUrl: 'https://uizard.io',
    summary: 'AI-powered UI/UX design tool',
    description:
        'Uizard uses AI to help design mobile apps and websites. It can convert sketches to digital designs and generate UI components.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Uizard',
        description: 'Proprietary design AI model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Sketch to design conversion'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Fast prototyping'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited customization'),
    ],
  );

  // Audio/Speech Tools
  await toolRepo.createTool(
    name: 'ElevenLabs',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://elevenlabs.io',
    summary: 'AI voice generation and cloning',
    description:
        'ElevenLabs provides AI voice generation with natural-sounding voices. It offers voice cloning, text-to-speech, and voice conversion capabilities.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'ElevenLabs',
        modelVersion: 'Multilingual v2',
        description: 'Latest multilingual voice model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Very natural voices'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Voice cloning available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple languages'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Expensive for high usage'),
    ],
  );

  await toolRepo.createTool(
    name: 'Murf',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://murf.ai',
    summary: 'AI voice generator for content creators',
    description:
        'Murf is an AI voice generator that creates professional voiceovers for videos, podcasts, and presentations. It offers a wide variety of voices.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Murf',
        description: 'Proprietary voice synthesis model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Professional quality voices'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Easy to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free minutes'),
    ],
  );

  await toolRepo.createTool(
    name: 'Speechify',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://speechify.com',
    summary: 'AI text-to-speech reader',
    description:
        'Speechify converts text to natural-sounding speech. It\'s useful for reading documents, articles, and books aloud.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Speechify',
        description: 'Text-to-speech model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Natural voices'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Works with many formats'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Mobile apps available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Premium features require subscription'),
    ],
  );

  await toolRepo.createTool(
    name: 'Descript',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://descript.com',
    summary: 'AI-powered audio and video editing',
    description:
        'Descript is an audio and video editing tool that uses AI for transcription, voice cloning, and editing. Edit audio by editing text.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Descript',
        description: 'Audio processing and voice synthesis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Edit audio like text'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Voice cloning'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Automatic transcription'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Steep learning curve'),
    ],
  );

  // More Text Generation Tools
  await toolRepo.createTool(
    name: 'Llama 2',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://ai.meta.com/llama',
    summary: 'Meta\'s open-source large language model',
    description:
        'Llama 2 is Meta\'s open-source large language model. It\'s available in various sizes and can be used for text generation, conversation, and coding.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Llama',
        modelVersion: '2',
        description: 'Open-source LLM from Meta',
      ),
      AIModelModel(
        toolId: 0,
        modelName: 'Llama',
        modelVersion: '2-Chat',
        description: 'Chat-optimized version',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Open-source and free'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Can run locally'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Commercial use allowed'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires technical setup'),
    ],
  );

  await toolRepo.createTool(
    name: 'Hugging Face Chat',
    categoryId: textGenId,
    officialWebsiteUrl: 'https://huggingface.co/chat',
    summary: 'Open-source AI chat platform',
    description:
        'Hugging Face Chat provides access to various open-source language models. Users can chat with different models and compare their capabilities.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Various',
        description: 'Multiple open-source models available',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple model options'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Open-source models'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Variable quality'),
    ],
  );

  // More Image Generation Tools
  await toolRepo.createTool(
    name: 'Flux',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://blackforestlabs.ai',
    summary: 'High-quality AI image generation',
    description:
        'Flux is a high-quality AI image generation model known for producing detailed, photorealistic images. It\'s available through various platforms.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Flux',
        modelVersion: '1.1',
        description: 'Latest Flux model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Very high quality'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Photorealistic outputs'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free access'),
    ],
  );

  await toolRepo.createTool(
    name: 'Ideogram',
    categoryId: imageGenId,
    officialWebsiteUrl: 'https://ideogram.ai',
    summary: 'AI image generator with text rendering',
    description:
        'Ideogram is an AI image generator that excels at rendering text within images. It\'s useful for creating images with text, logos, and designs.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Ideogram',
        description: 'Text-aware image generation',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Excellent text rendering'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'High quality images'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Newer platform'),
    ],
  );

  // More Code Assistance Tools
  await toolRepo.createTool(
    name: 'Replit AI',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://replit.com',
    summary: 'AI coding in the browser',
    description:
        'Replit provides an online IDE with AI coding assistance. It offers code completion, chat, and code generation features directly in the browser.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for code assistance',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'No setup required'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Collaborative coding'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires internet'),
    ],
  );

  await toolRepo.createTool(
    name: 'Sourcegraph Cody',
    categoryId: codeAssistId,
    officialWebsiteUrl: 'https://sourcegraph.com/cody',
    summary: 'AI coding assistant for large codebases',
    description:
        'Cody is Sourcegraph\'s AI coding assistant that understands your entire codebase. It helps with code search, generation, and explanation.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Claude',
        description: 'Used for code understanding',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Codebase-aware'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free for open source'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Great for large projects'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires Sourcegraph setup'),
    ],
  );

  // More Video Generation Tools
  await toolRepo.createTool(
    name: 'Luma AI',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://lumalabs.ai',
    summary: 'AI video generation from text',
    description:
        'Luma AI creates high-quality videos from text prompts. It focuses on realistic and cinematic video generation.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Luma',
        description: 'Video generation model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'High quality output'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Cinematic style'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited availability'),
    ],
  );

  await toolRepo.createTool(
    name: 'InVideo AI',
    categoryId: videoGenId,
    officialWebsiteUrl: 'https://invideo.io',
    summary: 'AI video creation platform',
    description:
        'InVideo AI helps create videos from text prompts. It\'s designed for marketing, social media, and content creation.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'InVideo',
        description: 'Video generation and editing AI',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Easy to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Templates available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Watermark on free tier'),
    ],
  );

  // More Research Tools
  await toolRepo.createTool(
    name: 'SciSpace',
    categoryId: researchId,
    officialWebsiteUrl: 'https://typeset.io',
    summary: 'AI research paper assistant',
    description:
        'SciSpace (formerly Typeset) helps researchers understand, summarize, and analyze research papers. It can answer questions about papers and explain complex concepts.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for paper analysis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Paper explanation'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Citation finder'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free queries'),
    ],
  );

  await toolRepo.createTool(
    name: 'Research Rabbit',
    categoryId: researchId,
    officialWebsiteUrl: 'https://researchrabbit.ai',
    summary: 'AI-powered research discovery',
    description:
        'Research Rabbit helps researchers discover and explore research papers. It creates visual maps of paper connections and suggests relevant papers.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Custom',
        description: 'Research discovery model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Visual paper maps'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Paper recommendations'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited to research papers'),
    ],
  );

  // More Productivity Tools
  await toolRepo.createTool(
    name: 'Mem',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://mem.ai',
    summary: 'AI-powered note-taking and knowledge management',
    description:
        'Mem is an AI-powered note-taking app that automatically organizes and connects your notes. It helps you remember and find information easily.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'GPT-4',
        description: 'Used for note organization',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Automatic organization'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Smart connections'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Search capabilities'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires subscription'),
    ],
  );

  await toolRepo.createTool(
    name: 'Fireflies.ai',
    categoryId: productivityId,
    officialWebsiteUrl: 'https://fireflies.ai',
    summary: 'AI meeting recorder and transcription',
    description:
        'Fireflies.ai automatically records, transcribes, and summarizes meetings. It integrates with popular video conferencing tools.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Fireflies',
        description: 'Meeting transcription and analysis',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Automatic recording'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Meeting summaries'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Action item extraction'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free storage'),
    ],
  );

  // More Design Tools
  await toolRepo.createTool(
    name: 'Khroma',
    categoryId: designId,
    officialWebsiteUrl: 'https://khroma.co',
    summary: 'AI color palette generator',
    description:
        'Khroma uses AI to generate color palettes based on your preferences. It learns from colors you like and creates personalized palettes.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Khroma',
        description: 'Color preference learning model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Learns your preferences'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free to use'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Unlimited palettes'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Requires initial training'),
    ],
  );

  await toolRepo.createTool(
    name: 'Remove.bg',
    categoryId: designId,
    officialWebsiteUrl: 'https://remove.bg',
    summary: 'AI background removal tool',
    description:
        'Remove.bg uses AI to automatically remove backgrounds from images. It\'s fast, accurate, and works with various image types.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Remove.bg',
        description: 'Background removal AI model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Very accurate'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Fast processing'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Watermark on free tier'),
    ],
  );

  // More Audio/Speech Tools
  await toolRepo.createTool(
    name: 'Play.ht',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://play.ht',
    summary: 'AI voice generator and text-to-speech',
    description:
        'Play.ht provides AI voice generation with a wide variety of voices in multiple languages. It\'s useful for creating voiceovers and audio content.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Play.ht',
        description: 'Voice synthesis model',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Many voice options'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Multiple languages'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'SSML support'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free tier'),
    ],
  );

  await toolRepo.createTool(
    name: 'Podcastle',
    categoryId: audioSpeechId,
    officialWebsiteUrl: 'https://podcastle.ai',
    summary: 'AI podcast creation and editing',
    description:
        'Podcastle is an AI-powered platform for creating and editing podcasts. It offers transcription, editing, and AI voice features.',
    models: [
      AIModelModel(
        toolId: 0,
        modelName: 'Podcastle',
        description: 'Audio processing and voice AI',
      ),
    ],
    prosCons: [
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'All-in-one podcast tool'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'AI voice features'),
      ProsConsModel(toolId: 0, type: ProsConsType.pro, content: 'Free tier available'),
      ProsConsModel(toolId: 0, type: ProsConsType.con, content: 'Limited free hours'),
    ],
  );
}

