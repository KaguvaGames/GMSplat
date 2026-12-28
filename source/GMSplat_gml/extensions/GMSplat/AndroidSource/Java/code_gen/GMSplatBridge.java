package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMSplatBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMSplat");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMSplat_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMSplat_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__splat_get_version();
    public static native double __EXT_JNI__splat_is_ready();
    public static native double __EXT_JNI__splat_last_error_code();
    public static native String __EXT_JNI__splat_last_error();
    public static native double __EXT_JNI__splat_get_cloud_count();
    public static native double __EXT_JNI__splat_shutdown();
    public static native double __EXT_JNI__splat_cloud_exists(double cloud);
    public static native double __EXT_JNI__splat_cloud_destroy(double cloud);
    public static native double __EXT_JNI__splat_cloud_copy(double cloud);
    public static native double __EXT_JNI__splat_cloud_get_info(double cloud, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__splat_cloud_get_size(double cloud);
    public static native double __EXT_JNI__splat_cloud_transform(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, double inside);
    public static native double __EXT_JNI__splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, double inside);
    public static native double __EXT_JNI__splat_cloud_remove_faint(double cloud, double alpha);
    public static native double __EXT_JNI__splat_cloud_reduce(double cloud, double count);
    public static native double __EXT_JNI__splat_cloud_append(double cloud, double second);
    public static native double __EXT_JNI__splat_cloud_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____splat_cloud_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_cloud_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_hold_file(double cloud, double format, double level);
    public static native double __EXT_JNI____splat_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_texture_info(double cloud, double most, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____splat_texture_write(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_sort_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_sort_take(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____splat_sort_free(double sorter);
    public static native double __EXT_JNI____splat_share_textures(double context, double slots);
}