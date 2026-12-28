package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMSplatBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMSplatInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMSplat_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMSplat_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMSplat_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMSplat_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__splat_get_version()
    {
        return __EXT_JNI__splat_get_version();
    }
    public double __EXT_NATIVE__splat_is_ready()
    {
        return __EXT_JNI__splat_is_ready();
    }
    public double __EXT_NATIVE__splat_last_error_code()
    {
        return __EXT_JNI__splat_last_error_code();
    }
    public String __EXT_NATIVE__splat_last_error()
    {
        return __EXT_JNI__splat_last_error();
    }
    public double __EXT_NATIVE__splat_get_cloud_count()
    {
        return __EXT_JNI__splat_get_cloud_count();
    }
    public double __EXT_NATIVE__splat_shutdown()
    {
        return __EXT_JNI__splat_shutdown();
    }
    public double __EXT_NATIVE__splat_cloud_exists(double cloud)
    {
        return __EXT_JNI__splat_cloud_exists(cloud);
    }
    public double __EXT_NATIVE__splat_cloud_destroy(double cloud)
    {
        return __EXT_JNI__splat_cloud_destroy(cloud);
    }
    public double __EXT_NATIVE__splat_cloud_copy(double cloud)
    {
        return __EXT_JNI__splat_cloud_copy(cloud);
    }
    public double __EXT_NATIVE__splat_cloud_get_info(double cloud, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__splat_cloud_get_info(cloud, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__splat_cloud_get_size(double cloud)
    {
        return __EXT_JNI__splat_cloud_get_size(cloud);
    }
    public double __EXT_NATIVE__splat_cloud_transform(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__splat_cloud_transform(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, double inside)
    {
        return __EXT_JNI__splat_cloud_crop_box(cloud, x1, y1, z1, x2, y2, z2, inside);
    }
    public double __EXT_NATIVE__splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, double inside)
    {
        return __EXT_JNI__splat_cloud_crop_ball(cloud, x, y, z, radius, inside);
    }
    public double __EXT_NATIVE__splat_cloud_remove_faint(double cloud, double alpha)
    {
        return __EXT_JNI__splat_cloud_remove_faint(cloud, alpha);
    }
    public double __EXT_NATIVE__splat_cloud_reduce(double cloud, double count)
    {
        return __EXT_JNI__splat_cloud_reduce(cloud, count);
    }
    public double __EXT_NATIVE__splat_cloud_append(double cloud, double second)
    {
        return __EXT_JNI__splat_cloud_append(cloud, second);
    }
    public double __EXT_NATIVE__splat_cloud_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__splat_cloud_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____splat_cloud_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_cloud_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_cloud_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_cloud_load_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_hold_file(double cloud, double format, double level)
    {
        return __EXT_JNI____splat_hold_file(cloud, format, level);
    }
    public double __EXT_NATIVE____splat_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_held_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_texture_info(double cloud, double most, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____splat_texture_info(cloud, most, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____splat_texture_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_texture_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_sort_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_sort_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_sort_take(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____splat_sort_take(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____splat_sort_free(double sorter)
    {
        return __EXT_JNI____splat_sort_free(sorter);
    }
    public double __EXT_NATIVE____splat_share_textures(double context, double slots)
    {
        return __EXT_JNI____splat_share_textures(context, slots);
    }
}