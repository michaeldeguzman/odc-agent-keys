# Evidence

These are redacted copies. I kept the originals private because they hold my tenant address, IDs and other app names.

## Who made revision 2

I read these from the OutSystems MCP on 25 December 2026, two days after the agent published. Times are in UTC. Melbourne was 11 hours ahead.

| File | Tool | What it shows |
|---|---|---|
| [revision-2-author.json](revision-2-author.json) | `app_info` | Revision 2 of SpikeScratch is recorded under the API client (`revisionUserKey`) |
| [revision-2-live.json](revision-2-live.json) | `env_app` | Revision 2 is the live one in Development, with its deployment time |
| [note-entity.json](note-entity.json) | `context_graph` | The Note entity, with `CreatedBy: spike-agent`. That's the name of my API client. |

**What I changed:**

- `revisionUserKey` matched my API client's ID. I replaced the ID with `API_CLIENT_ID`.
- Asset, portfolio, build, deployment and node keys, the model digest, the template key and the app URL are now `REDACTED`.
- Each file is one object taken out of the full reply. All other values are as returned.

## Mentor checks

[mentor-checks.md](mentor-checks.md) has the exact reply when a second publish was refused on 26 December 2026, and the names of the Mentor and publishing tools on the server.

## Screenshots

I took the screenshots on 23 December 2026. Session and run IDs are blurred, and most images are cropped. A torn edge marks where I joined two screenshots or cut part of a page.

| File | What it shows |
|---|---|
| [tools-offered.png](images/tools-offered.png) | Some of the 80 tools ODC Portal offered for import |
| [test-app.png](images/test-app.png) | The test app, with the agent reporting a 403 |
| [create-permissions.png](images/create-permissions.png) | What Create brings with it, before saving |
| [publish-request.png](images/publish-request.png) | The publish request and the agent's reply |
| [after-removal.png](images/after-removal.png) | Create and Mentor > Use removed, with Change still ticked |
| [open-session-refused.png](images/open-session-refused.png) | A new prompt in the open Mentor session, refused |
| [trace.png](images/trace.png) | The ODC trace of the publish request |

`banner.png` is the article's illustration, not a screenshot.
