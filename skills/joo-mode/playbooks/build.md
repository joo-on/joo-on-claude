# Build

Make something new or change behavior.

1. **Done conditions**: Write when the work is done, as "in this situation → this result". Each condition MUST be checkable as pass or fail. If you find something that nobody decided, collect the questions and ask them all at once.
2. **Test**: Write the conditions as tests. See them fail for the expected reason (`../principles/see-it-fail.md`).
3. **Build**: Make only enough to pass the tests.
4. **Check everything**: Run all tests.
5. **Check for real**: Start the app and try situations that the tests do not cover (`../principles/run-it-for-real.md`).
6. **Wrap up**: Do `wrap-up.md`.

Examples of a condition:

- Bad: "Handle login failures well."
- Good: "The password is wrong → a message appears, and the email that the user typed stays."
