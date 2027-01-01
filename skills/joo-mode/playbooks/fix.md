# Fix

Correct the wrong behavior of something that exists.

1. **Reproduce**: Cause the problem yourself in the real app. Write down the method and the result. If the problem is slowness, measure the time it takes now.
2. **Cause**: Find why it happens, and whether that state is valid (`../principles/fix-the-cause.md`).
3. **Test**: Write a test that catches the problem. See it fail for the expected reason (`../principles/see-it-fail.md`).
4. **Fix**: Correct the cause with the smallest change.
5. **Check again**: Run all tests. Then repeat step 1 with the same method, and compare before and after (`../principles/run-it-for-real.md`).
6. **Wrap up**: Do `wrap-up.md`.

If you cannot reproduce the problem, you MUST NOT report it as fixed. Write down what
you tried, and report the cause as **Assumed**.
