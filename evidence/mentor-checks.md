# Mentor checks

Two short results that the article mentions and the other files here don't show.

## The second publish, refused

26 December 2026, from the terminal, on another scratch app.

I created the app through Mentor and published it as revision 1. Then I added an entity without publishing it, and removed **Create** and **Mentor > Use** from the API client. After about two minutes, I asked for a publish in the same Mentor session.

`ask` in [helpers.sh](../helpers.sh) printed this. The `failed:` at the start comes from the helper, and the rest is the server's reply.

```text
failed: UpstreamError: [{"type":"text","text":"You don't have the Mentor Use permission. To fix this, reach out to your OutSystems admin."}]
```

The live app was still revision 1 afterwards. I removed both permissions together, so I didn't test each one on its own. The reply names only Mentor > Use.

I have no screenshot of the permissions for this test, and I've since deleted the app.

## No tool for publishing an app

I saved the MCP server's tool list on 23 December 2026. It had 81 tools. These are the ones for Mentor, and the ones with "publish" in the name:

```text
extlib_publish
mentor_cancel_prompt
mentor_close_session
mentor_get_event
mentor_get_run
mentor_prompt
mentor_request_upload
mentor_start_session
publish_logs
publish_status
```

`extlib_publish` is for external libraries. `publish_logs` and `publish_status` only read. `mentor_publish`, which I used in an earlier build, isn't there. The description of `publish_status` mentions it as an example, but the server doesn't list it.

To check your own tenant, load the helpers as in step 2 of the [main README](../README.md), then run:

```bash
Q='{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
mcp "$Q" | jq -r '.result.tools[].name' \
  | grep -E '^mentor_|publish' | sort
```

OutSystems can change this list, so yours may differ.
