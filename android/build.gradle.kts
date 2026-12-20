allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// 统一所有 Android 子项目（含插件模块）使用本机完整可用的 NDK r28，
// 避免 shared_preferences_android 依赖的 jni 模块去查找缺失的 28.2.13676358。
subprojects {
    fun applyLocalNdk(project: Project) {
        val androidExt = project.extensions.findByName("android") ?: return
        val ndkSetter = androidExt.javaClass.methods.firstOrNull {
            it.name == "setNdkVersion" && it.parameterCount == 1
        }
        ndkSetter?.invoke(androidExt, "28.0.13004108")
    }

    if (project.state.executed) {
        applyLocalNdk(project)
    } else {
        afterEvaluate { applyLocalNdk(project) }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
