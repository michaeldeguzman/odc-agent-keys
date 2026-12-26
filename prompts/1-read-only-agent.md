# Prompt 1: the read-only agent

Give this to Mentor in ODC Studio, with `SpikeAgent` open.

```text
Configure the existing agent in this app.
Do not create new agents, screens, entities or roles.

1. In the agent flow used by CallSpikeAgent, set the
   Call Agent element to use the Anthropic AI model
   already in this app (AIModels > Anthropic >
   CallAnthropic).

2. Add exactly these three server actions from
   SpikeOutSystemsMCP as tools on Call Agent:
   app_list, app_info, env_list.
   Do not add any other tools.

3. For app_list, set the limit input to a fixed value
   of 500. Let the model fill in the other inputs on
   all three tools.

4. In BuildMessages, set the system prompt to exactly:
   "You answer questions about this OutSystems
   Developer Cloud tenant. Use the available tools to
   get facts. Answer only from tool results."

5. Pass the user's message from CallSpikeAgent to the
   agent, and return the agent's text response.

Do not add error handling, retries, or any
instructions about permissions or errors.
Do not publish.

When finished, list every element you changed and
anything you could not do.
```
