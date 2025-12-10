{ pkgs ? import <nixpkgs> { config = {
  allowUnfree = true;
  android_sdk.accept_license = true;
};}, ... }:

let
  ndkVersion = "27.0.12077973";
  buildToolsVersion = "34.0.0";

  config = pkgs.androidenv.composeAndroidPackages {
    includeNDK = true;

    extraLicenses = [
      "android-googletv-license"
      "android-googlexr-license"
      "android-sdk-arm-dbt-license"
      "android-sdk-license"
      "android-sdk-preview-license"
      "google-gdk-license"
      "mips-android-sysimage-license"
      "android-sdk-license"
    ];

    buildToolsVersions = [ buildToolsVersion ];
    platformVersions = [ "34" ];
    ndkVersions = [ ndkVersion ];
  };

  android = pkgs.android-studio.withSdk (config.androidsdk);
  jdk = pkgs.jdk17;

in pkgs.mkShell rec {
  buildInputs = with pkgs; [
    android
    android.sdk
    jdk
  ];

  JAVA_HOME="${jdk}/lib/openjdk";
  ANDROID_HOME="${android.sdk}/libexec/android-sdk";
  ANDROID_NDK_ROOT="${ANDROID_HOME}/libexec/android-sdk/ndk";
  NIXPKGS_ACCEPT_ANDROID_SDK_LICENSE=1;
  GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${ANDROID_HOME}/build-tools/${buildToolsVersion}/aapt2";

  shellHook = with pkgs.lib; ''
    PROJECT_ROOT="$(git rev-parse --show-toplevel)"

    export PATH="$PATH:${escapeShellArg (makeBinPath buildInputs)}"
    export PATH="$PATH:$PROJECT_ROOT"

    echo "Build with 'gradlew --no-daemon assembleRelease'"
    echo "Test on hardware with 'gradlew --no-daemon installNonRootDebug'"
  '';
}
