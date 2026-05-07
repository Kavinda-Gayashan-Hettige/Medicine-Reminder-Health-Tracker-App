buildscript {
    val kotlinVersion = "2.1.0"
    extra["kotlin_version"] = kotlinVersion

    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:8.9.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
        classpath("com.google.gms:google-services:4.3.15")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val flutterBuildDir = rootProject.layout.projectDirectory.dir("../build")
rootProject.layout.buildDirectory.set(flutterBuildDir)

subprojects {
    project.layout.buildDirectory.set(flutterBuildDir.dir(project.name))
}

tasks.register("clean", Delete::class) {
    delete(rootProject.layout.buildDirectory)
}
