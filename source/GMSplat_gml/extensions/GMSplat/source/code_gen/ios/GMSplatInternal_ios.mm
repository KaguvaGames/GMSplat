// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMSplatInternal_ios.h"
#import "native/GMSplatInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMSplatInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMSplatInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__splat_get_version
{
    return __EXT_NATIVE__splat_get_version();
}
- (double)__EXT_NATIVE__splat_is_ready
{
    return __EXT_NATIVE__splat_is_ready();
}
- (double)__EXT_NATIVE__splat_last_error_code
{
    return __EXT_NATIVE__splat_last_error_code();
}
- (char*)__EXT_NATIVE__splat_last_error
{
    return __EXT_NATIVE__splat_last_error();
}
- (double)__EXT_NATIVE__splat_get_cloud_count
{
    return __EXT_NATIVE__splat_get_cloud_count();
}
- (double)__EXT_NATIVE__splat_shutdown
{
    return __EXT_NATIVE__splat_shutdown();
}
- (double)__EXT_NATIVE__splat_cloud_exists:(double)cloud
{
    return __EXT_NATIVE__splat_cloud_exists(cloud);
}
- (double)__EXT_NATIVE__splat_cloud_destroy:(double)cloud
{
    return __EXT_NATIVE__splat_cloud_destroy(cloud);
}
- (double)__EXT_NATIVE__splat_cloud_copy:(double)cloud
{
    return __EXT_NATIVE__splat_cloud_copy(cloud);
}
- (double)__EXT_NATIVE__splat_cloud_get_info:(double)cloud arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__splat_cloud_get_info(cloud, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__splat_cloud_get_size:(double)cloud
{
    return __EXT_NATIVE__splat_cloud_get_size(cloud);
}
- (double)__EXT_NATIVE__splat_cloud_transform:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__splat_cloud_transform(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__splat_cloud_crop_box:(double)cloud arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)inside
{
    return __EXT_NATIVE__splat_cloud_crop_box(cloud, x1, y1, z1, x2, y2, z2, inside);
}
- (double)__EXT_NATIVE__splat_cloud_crop_ball:(double)cloud arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)inside
{
    return __EXT_NATIVE__splat_cloud_crop_ball(cloud, x, y, z, radius, inside);
}
- (double)__EXT_NATIVE__splat_cloud_remove_faint:(double)cloud arg1:(double)alpha
{
    return __EXT_NATIVE__splat_cloud_remove_faint(cloud, alpha);
}
- (double)__EXT_NATIVE__splat_cloud_reduce:(double)cloud arg1:(double)count
{
    return __EXT_NATIVE__splat_cloud_reduce(cloud, count);
}
- (double)__EXT_NATIVE__splat_cloud_append:(double)cloud arg1:(double)second
{
    return __EXT_NATIVE__splat_cloud_append(cloud, second);
}
- (double)__EXT_NATIVE__splat_cloud_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__splat_cloud_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____splat_cloud_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_cloud_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_cloud_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_cloud_load_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_hold_file:(double)cloud arg1:(double)format arg2:(double)level
{
    return __EXT_NATIVE____splat_hold_file(cloud, format, level);
}
- (double)__EXT_NATIVE____splat_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_held_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_texture_info:(double)cloud arg1:(double)most arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE____splat_texture_info(cloud, most, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____splat_texture_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_texture_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_sort_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_sort_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_sort_take:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____splat_sort_take(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____splat_sort_free:(double)sorter
{
    return __EXT_NATIVE____splat_sort_free(sorter);
}
- (double)__EXT_NATIVE____splat_share_textures:(double)context arg1:(double)slots
{
    return __EXT_NATIVE____splat_share_textures(context, slots);
}
- (double)__EXT_NATIVE__GMSplat_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSplat_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMSplat_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSplat_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

