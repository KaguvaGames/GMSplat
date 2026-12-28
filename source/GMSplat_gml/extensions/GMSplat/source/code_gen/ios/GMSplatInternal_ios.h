// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMSplatInternal : NSObject
- (char*)__EXT_NATIVE__splat_get_version;
- (double)__EXT_NATIVE__splat_is_ready;
- (double)__EXT_NATIVE__splat_last_error_code;
- (char*)__EXT_NATIVE__splat_last_error;
- (double)__EXT_NATIVE__splat_get_cloud_count;
- (double)__EXT_NATIVE__splat_shutdown;
- (double)__EXT_NATIVE__splat_cloud_exists:(double)cloud;
- (double)__EXT_NATIVE__splat_cloud_destroy:(double)cloud;
- (double)__EXT_NATIVE__splat_cloud_copy:(double)cloud;
- (double)__EXT_NATIVE__splat_cloud_get_info:(double)cloud arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__splat_cloud_get_size:(double)cloud;
- (double)__EXT_NATIVE__splat_cloud_transform:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__splat_cloud_crop_box:(double)cloud arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)inside;
- (double)__EXT_NATIVE__splat_cloud_crop_ball:(double)cloud arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)inside;
- (double)__EXT_NATIVE__splat_cloud_remove_faint:(double)cloud arg1:(double)alpha;
- (double)__EXT_NATIVE__splat_cloud_reduce:(double)cloud arg1:(double)count;
- (double)__EXT_NATIVE__splat_cloud_append:(double)cloud arg1:(double)second;
- (double)__EXT_NATIVE__splat_cloud_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____splat_cloud_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_cloud_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_hold_file:(double)cloud arg1:(double)format arg2:(double)level;
- (double)__EXT_NATIVE____splat_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_texture_info:(double)cloud arg1:(double)most arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____splat_texture_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_sort_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_sort_take:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____splat_sort_free:(double)sorter;
- (double)__EXT_NATIVE____splat_share_textures:(double)context arg1:(double)slots;
- (double)__EXT_NATIVE__GMSplat_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMSplat_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

