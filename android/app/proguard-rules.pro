# Add project specific ProGuard rules here.

## TensorFlow Lite
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }
-keep class org.tensorflow.lite.support.** { *; }

## TFLite Flutter plugin
-keep class org.tensorflow.** { *; }

## Prevent obfuscation of TFLite classes
-dontwarn org.tensorflow.lite.**
-dontwarn org.tensorflow.**

## Google ML Kit
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.**

## Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

## Keep GPU delegate classes
-keep class org.tensorflow.lite.gpu.GpuDelegate { *; }
-keep class org.tensorflow.lite.gpu.GpuDelegateFactory** { *; }
-keep class org.tensorflow.lite.gpu.CompatibilityList { *; }
