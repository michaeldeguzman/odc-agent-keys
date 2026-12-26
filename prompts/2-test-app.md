# Prompt 2: the test app

Give this to Mentor in ODC Studio, with `Test Spike Agent` open.

```text
Build a one-screen test harness in this app for the
CallSpikeAgent service action from SpikeAgent.

1. Create an entity SpikeLog with: AskedAt (Date Time),
   PermissionsHeld (Text 200), SessionId (Text 100),
   Question (Text 2000), Response (Text, large enough
   for long answers), ErrorMessage (Text 2000),
   DurationMs (Integer).

2. Create a screen called Spike, for logged-in users
   only, and make it the default screen. Add:
   - a text input for PermissionsHeld
   - a multi-line input for Question
   - an Ask button that is disabled while running
   - the latest Response, or ErrorMessage if it failed
   - a table of all SpikeLog rows, newest first

3. When Ask is clicked, call a server action that:
   - generates a new GUID as the SessionId every time
   - calls CallSpikeAgent with that SessionId and the
     Question as UserInput
   - measures the duration
   - saves one SpikeLog row
   - if an exception happens, saves its message
     unchanged in ErrorMessage

4. Set the server request timeout for this call to
   120 seconds.

Do not change or rewrite the agent's response.
Do not add retries. Do not publish.

When finished, list what you built and anything you
could not do.
```

Mentor told me two things you should know:

- Calls from a screen are limited to 60 seconds, so the 120 seconds applies only to the inner call. That's why prompt 3 tells the agent not to wait for Mentor.
- The screen needs the app's `TestSpikeAgent` role. Give it to yourself in ODC Portal.
