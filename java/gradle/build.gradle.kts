plugins {
    `java-library`
    `maven-publish`
    id("com.diffplug.spotless") version "6.25.0"
}

group = "com.example"
version = "0.1.0"

java {
    // Builds on any installed JDK >= 17. For stricter pinning swap in a toolchain:
    //   toolchain { languageVersion = JavaLanguageVersion.of(17) }
    // (toolchain auto-provisioning needs the foojay-resolver plugin in settings.gradle.kts)
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}

repositories {
    mavenCentral()
}

dependencies {
    testImplementation("org.junit.jupiter:junit-jupiter:5.11.3")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.test {
    useJUnitPlatform()
}

// lint = spotlessCheck, format = spotlessApply (google-java-format).
spotless {
    java {
        googleJavaFormat("1.24.0")
    }
}

publishing {
    publications {
        create<MavenPublication>("maven") {
            from(components["java"])
        }
    }
    repositories {
        // Defaults to GitHub Packages — in CI the ephemeral GITHUB_TOKEN authenticates.
        // Replace OWNER/REPO with your slug.
        maven {
            name = "GitHubPackages"
            url = uri("https://maven.pkg.github.com/OWNER/REPO")
            credentials {
                username = System.getenv("GITHUB_ACTOR")
                password = System.getenv("GITHUB_TOKEN")
            }
        }
    }
}
