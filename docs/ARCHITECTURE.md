# Architecture

Claude Code and Pi send model requests and MCP tool calls to agentgateway on localhost:4000, each with its own virtual key. agentgateway forwards model calls to local Ollama (fast = qwen3:1.7b, smart = qwen3:4b) and MCP calls to the GitHub MCP server, adding the GitHub token that only the gateway holds.