gradle.allprojects {
    afterEvaluate {
        if (plugins.hasPlugin("com.android.library") || plugins.hasPlugin("com.android.application")) {
            extensions.configure<com.android.build.api.dsl.CommonExtension> {
                compileSdk = 36
                lint {
                    checkReleaseBuilds = false
                    abortOnError = false
                }
            }
        }
    }
}
