WAQOD IMPLEMENTATION RULES

1\. Inspect the existing project before making changes.

2\. Do not assume files, routes, packages, or API endpoints exist.

3\. Follow this Product Blueprint as the source of truth.

4\. Work only on the requested phase and scope.

5\. Do not rewrite the entire project unnecessarily.

6\. Preserve existing working behavior.

7\. Use Flutter Material 3 and Waqod design tokens.

8\. Keep Presentation, Domain, and Data layers separated.

9\. Widgets must not call APIs or database directly.

10\. Use Riverpod for state/dependency management.

11\. Use GoRouter for app navigation.

12\. Use Dio through a centralized network client.

13\. Verify MyQuran API endpoint and response schema against official docs.

14\. Never fabricate API data, endpoint, or offline capability.

15\. Online is default; offline content requires explicit user download.

16\. Handle loading, error, empty, success, and offline states.

17\. Avoid unnecessary dependencies and abstractions.

18\. Do not modify unrelated features.

19\. Do not add future-release features without explicit request.

20\. Run relevant tests, analyzer, and build checks when feasible.

21\. Report limitations honestly; never claim checks passed if not run.

22\. At completion, provide a concise final report:

    - Summary

    - Files changed

    - Features implemented

    - Tests/checks executed and results

    - Known limitations/blockers

    - Recommended next phase