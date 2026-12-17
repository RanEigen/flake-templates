# Customize Java

`java/flake.nix` uses `javaVersion` and an overlay to align JDK, Maven, Gradle, and Lombok. Change the JDK selection in one place. `JAVA_TOOL_OPTIONS` injects Lombok as a Java agent into every Java process in the shell, so remove or narrow the hook if unrelated tools are affected. Add JUnit or Checkstyle only when the project uses them. Keep library versions in Maven or Gradle build files.
