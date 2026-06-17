ThisBuild / scalaVersion := "3.3.4"
ThisBuild / organization := "com.example"
ThisBuild / version := "0.1.0"

lazy val root = (project in file("."))
  .settings(
    name := "demo-sbt",
    libraryDependencies += "org.scalameta" %% "munit" % "1.0.2" % Test
  )

// Publishing: GitHub Packages by default (CI uses the ephemeral GITHUB_TOKEN).
// Replace OWNER/REPO with your slug; for Maven Central use a Sonatype repo + signing.
ThisBuild / publishTo := Some(
  "GitHubPackages".at("https://maven.pkg.github.com/OWNER/REPO")
)
ThisBuild / credentials += Credentials(
  "GitHub Package Registry",
  "maven.pkg.github.com",
  sys.env.getOrElse("GITHUB_ACTOR", ""),
  sys.env.getOrElse("GITHUB_TOKEN", "")
)
