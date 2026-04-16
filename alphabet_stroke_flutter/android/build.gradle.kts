allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ─── Windows cross-drive build-dir fix ───────────────────────────────────────
// Problem: This project lives on D:\ but the Flutter pub cache is on C:\.
// When Gradle tries to compute a relative path between a subproject's build
// directory (D:\...) and its source directory (C:\...) it throws:
//   "this and base files have different roots"
// because Windows has no relative paths across drive letters.
//
// Solution: Only redirect the :app build output to D:\...\build\app.
// All plugin sub-projects (video_player_android, etc.) keep their default
// build dir inside their own source tree on C:\, so source and build always
// share the same drive and Gradle can relativize them safely.
// ─────────────────────────────────────────────────────────────────────────────
val newBuildDir: File = rootProject.projectDir.resolve("../build")
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    // ONLY redirect :app — leave every pub-cache plugin on its own drive
    if (project.name == "app") {
        project.layout.buildDirectory.set(newBuildDir.resolve("app"))
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
