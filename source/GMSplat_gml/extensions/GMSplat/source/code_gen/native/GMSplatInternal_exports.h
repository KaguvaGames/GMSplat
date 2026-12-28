// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSplat_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSplat_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__splat_get_version();
GMEXPORT double __EXT_NATIVE__splat_is_ready();
GMEXPORT double __EXT_NATIVE__splat_last_error_code();
GMEXPORT char* __EXT_NATIVE__splat_last_error();
GMEXPORT double __EXT_NATIVE__splat_get_cloud_count();
GMEXPORT double __EXT_NATIVE__splat_shutdown();
GMEXPORT double __EXT_NATIVE__splat_cloud_exists(double cloud);
GMEXPORT double __EXT_NATIVE__splat_cloud_destroy(double cloud);
GMEXPORT double __EXT_NATIVE__splat_cloud_copy(double cloud);
GMEXPORT double __EXT_NATIVE__splat_cloud_get_info(double cloud, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__splat_cloud_get_size(double cloud);
GMEXPORT double __EXT_NATIVE__splat_cloud_transform(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, double inside);
GMEXPORT double __EXT_NATIVE__splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, double inside);
GMEXPORT double __EXT_NATIVE__splat_cloud_remove_faint(double cloud, double alpha);
GMEXPORT double __EXT_NATIVE__splat_cloud_reduce(double cloud, double count);
GMEXPORT double __EXT_NATIVE__splat_cloud_append(double cloud, double second);
GMEXPORT double __EXT_NATIVE__splat_cloud_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_cloud_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_cloud_load_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_hold_file(double cloud, double format, double level);
GMEXPORT double __EXT_NATIVE____splat_held_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_texture_info(double cloud, double most, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_texture_write(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_sort_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_sort_take(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____splat_sort_free(double sorter);
GMEXPORT double __EXT_NATIVE____splat_share_textures(double context, double slots);

