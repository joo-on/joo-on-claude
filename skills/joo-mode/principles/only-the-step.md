# Do only the requested step

If the AI runs ahead, decisions that the user did not check pile up.

The location of a file does not set the scope. The test is: **does the request need this to be complete?**

1. If the request needs it, finish it, in whatever file it is.
2. If the request does not need it, do not change it. You MUST report it.
3. When the step ends, stop. Only suggest the next work.

**Example:** "Fix the 500 error on the profile screen."

- The cause is in the signup code, in a different file → fix it.
- The same file has no check for password length → do not fix it. Report it.
