import org.gradle.api.tasks.Exec
import java.io.File
import java.util.Properties

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val localProperties =
    Properties().apply {
        file("local.properties").inputStream().use { load(it) }
    }
val flutterBinPath = File(localProperties.getProperty("flutter.sdk"), "bin").absolutePath

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}
subprojects {
    if (project.name == "rive_native") {
        tasks.withType<Exec>().configureEach {
            if (name == "runRiveNativeSetup") {
                // rive_native invokes bare `dart`; IDE/Gradle shells may not inherit mise's PATH.
                environment(
                    "PATH",
                    flutterBinPath + File.pathSeparator + (System.getenv("PATH") ?: ""),
                )
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
