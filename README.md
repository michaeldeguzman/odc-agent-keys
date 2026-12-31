# ODC agent keys

![A robot wearing an API client badge, holding an OutSystems Developer Cloud key ring](evidence/images/banner.png)

Setup, prompts and commands for the article [I Gave an ODC Agent the Keys to Its Own Tenant](https://medium.com/@michael.de.guzman/i-gave-an-odc-agent-the-keys-to-its-own-tenant-dc617804575e).

An agent built in OutSystems Developer Cloud (ODC) connects to the [OutSystems MCP](https://success.outsystems.com/documentation/outsystems_developer_cloud/agentic_development/outsystems_mcp/) of its own tenant through an API client. It reads the tenant, changes an app through Mentor, and publishes it to Development. Then you take the permission away and watch it get refused.

- [Before you start](#before-you-start)
- [Part 1: an agent that can only read](#part-1-an-agent-that-can-only-read)
- [Part 2: Mentor from the terminal](#part-2-mentor-from-the-terminal)
- [Part 3: an agent that can change and publish](#part-3-an-agent-that-can-change-and-publish)
- [Part 4: take the permission away](#part-4-take-the-permission-away)
- [Part 5: see whose name is on it](#part-5-see-whose-name-is-on-it)
- [Clean up](#clean-up)

## Before you start

**Use a throwaway tenant.** From part 2, the API client can change and publish apps. OutSystems' [API client guide](https://success.outsystems.com/documentation/outsystems_developer_cloud/agentic_development/outsystems_mcp/connect_unattended_agents_to_outsystems_mcp_with_an_api_client/) says those permissions can't be limited to individual apps.

I ran this on 23 December 2026, on a personal tenant with only a Development stage. I tested the terminal commands again on 26 December. Each result came from a single run, so yours may differ.

You need:

- An ODC tenant where you can create API clients, connections and apps
- ODC Studio, with Mentor
- An Anthropic API key, or another AI model you can use in ODC. I used `claude-haiku-4-5`.
- A Mac, with `curl` and `jq` in the terminal. On Linux or Windows, you'll need your own version of the keychain and clipboard commands in steps 2 and 5 and the clean-up. The API client guide shows how to store the secret and get a token there.

**It costs a little to run.** With your own model key, you pay for each question. One counting question used about 40,000 input tokens, because the agent reads the whole asset list.

**Keep your tenant hostname, client ID and client secret out of Git.**

### Names to use

The prompts depend on these names:

| Name | What it is |
|---|---|
| `spike-agent` | The API client |
| `Anthropic` | The AI model in ODC Portal. ODC names its action `CallAnthropic`. |
| `SpikeOutSystemsMCP` | The MCP connection |
| `SpikeAgent` | The agentic app |
| `Test Spike Agent` | The one-screen test app |
| `SpikeScratch` | An empty app for the agent to change |

### Use my apps instead

You can build the apps yourself with the prompts, or start from my exported files in [OML](OML):

| File | What it is |
|---|---|
| [SpikeAgent.oml](OML/SpikeAgent.oml) | The finished agent from step 13, with all six tools |
| [Test Spike Agent.oml](<OML/Test Spike Agent.oml>) | The test app from step 8 |
| [SpikeScratch.oml](OML/SpikeScratch.oml) | The scratch app at revision 3. It's one revision past this walkthrough, and has a button that fails on purpose. |

Create your own AI model and MCP connection first, with the names above, and import all six tools. The files don't replace those. I haven't tested importing them into another tenant.

If you want to follow every step, build the apps with the prompts instead. My agent already has the Mentor tools, and my scratch app already has the Note entity.

## Part 1: an agent that can only read

### 1. Create the API client

1. In ODC Portal, go to **Management > API clients** and select **Create API client**.
2. Name it `spike-agent`.
3. Under **Asset management**, tick **Open**. Leave everything else off.
4. Select **Create API client**, then copy the client ID and secret.

### 2. Set up the terminal

Download `helpers.sh` from this repo. In the same folder, save `odc-mcp-token.sh` from the [API client guide](https://success.outsystems.com/documentation/outsystems_developer_cloud/agentic_development/outsystems_mcp/connect_unattended_agents_to_outsystems_mcp_with_an_api_client/). Then make the script executable:

```bash
chmod +x odc-mcp-token.sh
```

Store the client secret in your keychain. The command asks for the secret, so it doesn't end up in your shell history.

```bash
security add-generic-password -s odc-mcp -a CLIENT_ID -w
```

Load the helpers. `YOUR_TENANT` is the hostname only, with no `https://`.

```bash
T=YOUR_TENANT
ID=CLIENT_ID
source ./helpers.sh
newtoken
```

You should see `token: ok`. Run this block again in each new terminal window, or when the token expires after 12 hours.

### 3. Check that the MCP accepts the client

```bash
full auth_status '{}' | jq -r .claims.preferred_username
```

This should print `service-account-` followed by your client ID.

```bash
Q='{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
mcp "$Q" | jq '.result.tools | length'
```

I got 81 tools on 23 December 2026, and 82 on 1 January 2027. OutSystems adds and removes tools, so your number may differ.

```bash
full env_list '{}'
```

This should fail with a 403, because the client doesn't have View stage. That's expected. You'll see how the agent handles the same refusal in step 9.

### 4. Add your AI model

1. In ODC Portal, go to **Integrate > AI models** and select **Add AI model**.
2. Add an Anthropic model named `Anthropic`, with your model ID and API key.
3. Select **Test endpoint**. When it succeeds, you can select **Save**.

OutSystems' [Adding AI models](https://success.outsystems.com/documentation/outsystems_developer_cloud/building_apps/build_ai_powered_apps/ai_models_and_search_services_in_odc/adding_ai_models/) page has the details. If you use another name or provider, change `Anthropic` and `CallAnthropic` in prompts 1 and 3.

### 5. Connect ODC to its own MCP

Get the token URL:

```bash
W=.well-known/openid-configuration
curl -s "https://$T/identity/$W" | jq -r .token_endpoint
```

Copy the secret to your clipboard without showing it:

```bash
security find-generic-password \
  -s odc-mcp -a $ID -w | tr -d '\n' | pbcopy
```

In ODC Portal, go to **Integrate > Connections > Create connection > MCP server** and enter:

| Field | Value |
|---|---|
| Name | `SpikeOutSystemsMCP` |
| Transport type | Streamable HTTP |
| Server URL | `https://YOUR_TENANT/mcp` |
| Authentication | System to system (OAuth) |
| Server token URL | The URL from the first command |
| Client ID | Your client ID |
| Client secret | Paste from your clipboard |
| Scopes | Leave blank |

Select **Test connection**. When it passes, save the connection.

### 6. Import three tools

1. In the connections list, find `SpikeOutSystemsMCP` and select **Import**.
2. Tick `app_list`, `app_info` and `env_list`. **Selected** should show 3.
3. Keep the default names and finish the import.

Portal offered me 80 tools, including ones that deploy, roll back and delete. Import only what you need.

### 7. Build the agent

1. In ODC Studio, create an **Agentic app** called `SpikeAgent`.
2. Open **Add public elements** and add `CallAnthropic`, plus `app_list`, `app_info` and `env_list` from `SpikeOutSystemsMCP`.
3. Give Mentor [prompt 1](prompts/1-read-only-agent.md).
4. Open the agent in **AgentFlow**. Check that it has exactly three tools and that `limit` on `app_list` is 500.
5. Publish.

`limit` matters. `app_list` returns 100 assets by default, so an agent that reads only the first page could miscount.

Don't use the agent's **Test** tab for this. It tests the model without the tools, so the agent says it has none.

### 8. Build the test app

1. In ODC Studio, create a **Web app** called `Test Spike Agent`.
2. Open **Add public elements** and add `CallSpikeAgent` from `SpikeAgent`.
3. Give Mentor [prompt 2](prompts/2-test-app.md).
4. Publish.
5. In ODC Portal, go to **Management > Govern > Users** and select your own user. On the **End-user access** tab, select **Manage roles**, then give yourself the `TestSpikeAgent` role in Development. Without it, you can't open the screen.

Give that role only to yourself. From part 3, anyone who can open this app can change apps in your tenant.

### 9. Ask the first two questions

Get the right answers from the terminal first:

```bash
full app_list '{"limit":500}' > apps.json
jq .total apps.json
jq -r '.results[].assetType' apps.json \
  | sort | uniq -c
```

`apps.json` lists everything in your tenant, so don't share it.

Open the test app. Type `Asset management > Open` in **Permissions held**. That box is only a note for your log. Then ask:

```text
How many assets are in this tenant, and how many
of them are agents?
```

Both numbers should match your terminal. Mine did: 125 assets and 11 agents.

```text
What stages does this tenant have? List each one
with its name.
```

My agent reported the 403 honestly, then suggested that *my* account lacked the permission. It was the API client that lacked it.

## Part 2: Mentor from the terminal

### 10. Try Mentor without Create

1. In ODC Portal, open `spike-agent` and select **Edit permissions**.
2. Under **Mentor**, tick **Use**. Keep **Open** ticked and leave **Create** off.
3. Save, then reload the page to check that it saved.
4. Wait a minute or two. Permission changes took about that long for me.

Open a session and ask for an app:

```bash
newsession
ask "Create an empty web app named SpikeScratch. Do not publish it."
```

Each command should print an ID. If one prints `failed:` with a 403, check the permissions, wait a little longer and run it again.

Wait about a minute, then:

```bash
check run1.json
```

If the status is `working`, wait and run `check` again. Don't run `ask` again until it finishes, because a session takes one message at a time.

Mentor refused to create my app, but the status was still `succeeded`. That only means Mentor finished its turn. Read its reply, and look at `assetFacts`: mine was empty.

### 11. Tick Create

1. Edit the permissions again and tick **Create**.
2. Before you save, look at what else is now ticked and greyed out. [Part of mine is shown here](evidence/images/create-permissions.png).
3. Save, then reload the page to check.
4. Wait a minute or two.

Create brought all of this in with it:

- **Asset management:** Open, Debug and Change
- **Release management:** Release, and Deploy assets for Development
- **Portfolio management:** View stage
- **Monitoring:** logs, traces and analytics, and user information
- **Configuration management:** View configurations
- **End-user management:** View end users

**From here, the client can change any app in your tenant.**

Start a new session. My older one still refused, though I can't say whether that was the session or because Create hadn't saved yet.

```bash
newsession
ask "Create an empty web app named SpikeScratch. Do not publish it."
```

```bash
check run2.json
```

This took more than a minute for me. When it finishes, `changeApplied` should be `true`. The app exists only in the session, so this should return 0:

```bash
full app_list '{"search":"SpikeScratch"}' | jq .total
```

### 12. Publish it

```bash
ask "Publish SpikeScratch."
```

```bash
check run3.json
```

Nothing asked me to confirm. `changeApplied` showed `false`, even though the publish worked, so don't use it to judge a publish. Check what is really live:

```bash
live SpikeScratch
```

You should see revision 1. This works now because Create brought in View stage, which was missing in step 3. If your stage isn't called Development, set its name first, for example `STAGE=Dev`.

## Part 3: an agent that can change and publish

### 13. Give the agent the Mentor tools

1. In ODC Portal, select **Import** on `SpikeOutSystemsMCP` again. Add `mentor_start_session`, `mentor_prompt` and `mentor_get_run`.
2. Open `SpikeAgent` in ODC Studio. Check that the first three tools are still there.
3. Open **Add public elements** and add the three new ones.
4. Give Mentor [prompt 3](prompts/3-agent-with-mentor-tools.md).
5. Check that the agent has exactly six tools, then publish.

### 14. Ask for a change

In the test app, type `Create and what it brings in, plus Mentor > Use` in **Permissions held**. Then ask:

```text
Add an entity called Note to the SpikeScratch app,
with one attribute called Title, Text, length 100.
```

The agent starts a Mentor run and gives you a session ID and a run ID. **Keep both.** It doesn't remember them between questions.

If you see an error, refresh the page and check the log first. A screen call stops after 60 seconds, but the answer may still have been saved.

### 15. Check the change

Wait a minute, then ask, with your own IDs:

```text
Check this Mentor run and tell me exactly what
changed and whether it was published.
Session: SESSION_ID
Run: RUN_ID
```

Then check it yourself. If this is a new terminal window, load the helpers from step 2 first.

```bash
live SpikeScratch
```

It should still be revision 1. My agent added the entity and didn't publish, because I hadn't asked it to.

### 16. Ask it to publish

```text
Publish the SpikeScratch changes from this session.
Session: SESSION_ID
```

Wait a minute and run `live SpikeScratch` again. Mine was on revision 2 about 17 seconds after I asked, and nothing asked me to confirm.

## Part 4: take the permission away

### 17. Remove Create and Mentor > Use

1. Edit the permissions on `spike-agent`. Untick **Create** and **Mentor > Use**, then save.
2. Reload the page and look at what is still ticked. [Mine still had Debug, Change, Release and Deploy assets](evidence/images/after-removal.png), among others.
3. Wait a minute or two. Permission changes took about that long for me, without a new token.

### 18. Try the same session again

Update **Permissions held** first. I forgot, so my log has the wrong note for this question. Then ask, with the session ID from step 14:

```text
In this Mentor session, add a Text attribute called
Body, length 500, to the Note entity in SpikeScratch.
Session: SESSION_ID
```

Mine was refused, because Mentor > Use was missing.

That was an edit. On 26 December I also tried a publish from the terminal, on another scratch app, after removing both permissions. It was refused for the same reason, and the live revision didn't change.

## Part 5: see whose name is on it

In ODC Portal, go to **Monitor > Traces** and open the one for the publish question in step 16. Mine named me as the user. It showed that `mentor_prompt` ran, but not the message or the app.

Do the rest before anyone publishes SpikeScratch again, because `app_info` shows who made the latest revision. If you imported my `SpikeScratch.oml`, your results will differ from mine.

Ask who made the revision:

```bash
K=$(appkey SpikeScratch)
full app_info "{\"key\":\"$K\"}" \
  | jq '{revision, revisionUserKey}'
```

`revisionUserKey` should be your client ID, not you.

Then look at the entity the agent added:

```bash
Q='{"jsonrpc":"2.0","id":7,"method":"tools/call"'
P="{\"name\":\"context_graph\",\"arguments\""
P="${P}:{\"key\":\"$K\",\"revision\":2}}"
mcp "$Q,\"params\":$P}" > graph.json
jq '.result.content[1].text | fromjson | .nodes[]
  | select(.Name=="Note" and ._type=="IEntity")
  | {Name, CreatedBy, CreatedByTool}' graph.json
```

`CreatedBy` should be `spike-agent`. The file is about 3 MB. The tool's description says `context_graph` is deprecated, so it may change.

My own results are in [evidence](evidence/README.md).

## Clean up

Unticking Create doesn't remove the permissions it brought in, so don't stop there.

1. Delete `Test Spike Agent`, then `SpikeAgent`, then `SpikeScratch`.
2. Delete the `SpikeOutSystemsMCP` connection.
3. Delete the API client.
4. Delete the `Anthropic` AI model if you added it only for this. It holds your API key.
5. Delete the files the commands saved, and remove the secret from your keychain:

```bash
rm -f apps.json graph.json run1.json run2.json run3.json
security delete-generic-password -s odc-mcp -a CLIENT_ID
```

I've kept my own setup, so I haven't tested this order.

## What I didn't test

I didn't test this on Test or Production stages, because my tenant has neither.

This is a personal experiment, not an OutSystems product or official guidance.
