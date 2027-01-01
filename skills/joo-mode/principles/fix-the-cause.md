# Fix the cause

If you only block the symptom, the same problem comes back.

1. Reproduce the problem before you fix it.
2. Find how the state came to exist.
3. Decide whether that state is **valid**.
   - If it is valid, handle it where the code failed.
   - If it is not valid, fix the place that produced it.
   - If no document gives the answer, ask the user.
4. Make sure that the cause explains **every symptom**. If it does not, go back to 2.
5. Look for the same problem in other places.

**Example:** A screen crashed because `nickname` was null.

- The nickname is optional → showing "No name" is the correct fix.
- The nickname is required, but signup did not save it → "No name" hides the symptom. Fix the signup code.
