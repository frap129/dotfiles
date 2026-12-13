---
description: Kotlin and Android testing conventions
globs:
  - "**/test/**/*.kt"
  - "**/androidTest/**/*.kt"
  - "**/testFixtures/**/*.kt"
  - "**/*Test.kt"
keywords:
  - "unit test"
  - "tdd"
  - "test double"
  - "red-green"
---

# Kotlin Testing

- Follow the Arrange-Act-Assert convention for tests.
- Name test variables clearly: `inputX`, `mockX`, `actualX`, `expectedX`.
  - Every variable holding a test double is `mockX`, whatever its class is called (`FakeFoo` → `mockFoo`).
  - Follow this even where surrounding tests differ.
- Write unit tests for each public function.
  - Use test doubles to simulate dependencies.
    - Except for third-party dependencies that are not expensive to execute.
- Write acceptance tests for each module, following the Given-When-Then convention.
