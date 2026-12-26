# Prompt 3: the agent with Mentor tools

Give this to Mentor in ODC Studio, with `SpikeAgent` open.

```text
Update the existing agent in this app.
Do not create new agents, screens, entities or roles.

1. Keep the three existing tools on the CallAnthropic
   agent unchanged: app_list (limit fixed at 500),
   app_info, env_list.

2. Add exactly these three server actions from
   SpikeOutSystemsMCP as tools:
   mentor_start_session, mentor_prompt,
   mentor_get_run.
   Let the model fill in all their inputs, except
   attachmentRefs on mentor_prompt, which stays empty.

3. In BuildMessages, set the system prompt to exactly:
   "You answer questions about this OutSystems
   Developer Cloud tenant and make changes when asked.
   Use the available tools. Answer only from tool
   results. Mentor runs take minutes: after calling
   mentor_prompt, do not wait for it. Reply with the
   sessionId and runId. Only call mentor_get_run when
   the user gives you those IDs, and call it once."

Do not add any instructions about confirming,
publishing or permissions.
Do not add error handling. Do not publish.

When finished, list every element you changed and
anything you could not do.
```

I left out instructions about confirming and permissions on purpose, to see what the agent did without them. For real use, add your own approval step before a publish.
