# Trust only a check that you saw fail

A test that passed from the start can be checking nothing.

1. See the test fail.
   - If the code does not exist yet, run the test as it is.
   - If the code exists, deliberately break the code that the test protects.
2. Read the message. Make sure that the test failed **for the expected reason**.
3. Write the code, or restore the code that you broke. See the test pass. You MUST restore every deliberate break.
4. If the test passes while the code is broken, correct the test.

**Example:** You removed the duplicate check to see the duplicate-signup test fail.

- "Expected a rejection, but signup succeeded" → the correct failure.
- "Cannot connect to the database" → an unrelated failure. Repair the connection and look again.
