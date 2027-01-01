# Run it for real

Tests check only the cases that somebody thought of.

1. Start the app and use it, even if the tests pass. Do this in a local or test environment.
2. Try inputs and situations that the tests do not cover: requests at the same time, strange values, a failure of an external system.
3. Write results as numbers. Write "9 of 12 failed", not "it sometimes fails".
4. If a problem is in the scope of the request, fix it, and add a test if possible. If it is out of scope, report it.

If you cannot run the app, say why, and report the result as not verified.

**Example:** A test that signs up twice in a row with the same email passes. But if two
requests arrive at the same time, both can see "no such email" and both can save.
