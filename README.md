# tele33776-lab17-agentgateway

## Security controls

| Control              | Where                          | Threat it addresses              | 
|-----------------------|----------------------------------|-----------------------------------| 
| virtual keys stored as sha256 hashes (config.yaml apiKey) | config.yaml (apiKey)               | PII exposure                   | 
| per-key budgets (budgets, 429)                      | budgets                            | Resource overuse               | 
| PII masking (regex guardrails)                       | regex patterns                      | Data leakage                   | 
| MCP tool allowlist (mcpAuthorization)                | mcpAuthorization                    | Unauthorized access           | 
| GitHub token held only by the gateway (backendAuth)   | backendAuth                         | Credential exposure           |